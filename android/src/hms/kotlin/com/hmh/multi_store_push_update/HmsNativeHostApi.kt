package com.hmh.multi_store_push_update

import android.Manifest
import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.huawei.agconnect.AGConnectInstance
import com.huawei.hms.aaid.HmsInstanceId
import com.huawei.hms.jos.JosApps
import com.huawei.updatesdk.service.otaupdate.CheckUpdateCallBack
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

internal class HmsNativeHostApi(
    context: Context,
    private val prefs: HmsPushPreferences = HmsPushPreferences(context),
    private val mainHandler: Handler = Handler(Looper.getMainLooper()),
    private val ioDispatcher: kotlin.coroutines.CoroutineContext = Dispatchers.IO,
) : ActivityAwareNativeHost {
    private val appContext = context.applicationContext
    private val updateInFlight = AtomicBoolean(false)
    private val startedActivities = AtomicInteger(0)
    private val permissionRequestCode = 24013
    private val updateTimeoutMs = 15_000L

    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var flutterApi: NativeFlutterApi? = null
    private var engineAttached = false
    private var scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var permissionCallback: OnceCallback<NativePermissionStatus>? = null
    private var lifecycleCallbacks: Application.ActivityLifecycleCallbacks? = null
    private var newIntentListener: PluginRegistry.NewIntentListener? = null
    private var permissionListener: PluginRegistry.RequestPermissionsResultListener? = null

    fun isEngineAttached(): Boolean = engineAttached && flutterApi != null

    fun isForeground(): Boolean = startedActivities.get() > 0

    fun emitToken(token: String) {
        if (token.isEmpty()) {
            return
        }
        prefs.saveToken(token)
        val api = flutterApi ?: return
        scope.launch { runCatching { api.onHmsToken(token) } }
    }

    fun emitForegroundMessage(message: NativePushMessage) {
        if (!isEngineAttached() || !isForeground()) {
            return
        }
        val api = flutterApi ?: return
        scope.launch { runCatching { api.onHmsForegroundMessage(message) } }
    }

    fun emitOpened(message: NativePushMessage) {
        val fingerprint = fingerprint(message)
        if (fingerprint == prefs.lastOpenFingerprint()) {
            return
        }
        prefs.saveOpenFingerprint(fingerprint)
        val api = flutterApi ?: return
        scope.launch { runCatching { api.onHmsNotificationOpened(message) } }
    }

    override fun getCompiledProvider(): NativePushProvider = NativePushProvider.HMS

    override fun checkForUpdate(callback: (Result<NativeStoreUpdateInfo?>) -> Unit) {
        val currentActivity = activity
        if (currentActivity == null) {
            callback(
                Result.failure(
                    FlutterError("noActivity", "No Activity is attached", null),
                ),
            )
            return
        }
        if (!updateInFlight.compareAndSet(false, true)) {
            callback(
                Result.failure(
                    FlutterError("alreadyInProgress", "checkForUpdate is already running", null),
                ),
            )
            return
        }
        val once =
            OnceCallback<NativeStoreUpdateInfo?>(callback, mainHandler) {
                updateInFlight.set(false)
            }
        val timeout =
            Runnable {
                once.failure(FlutterError("timeout", "AppGallery update check timed out", null))
            }
        mainHandler.postDelayed(timeout, updateTimeoutMs)
        try {
            JosApps.getAppUpdateClient(currentActivity).checkAppUpdate(
                currentActivity,
                object : CheckUpdateCallBack {
                    override fun onUpdateInfo(intent: Intent?) {
                        mainHandler.removeCallbacks(timeout)
                        once.success(HmsStoreIntentReader.read(intent))
                    }

                    override fun onMarketInstallInfo(intent: Intent?) = Unit

                    override fun onMarketStoreError(responseCode: Int) = Unit

                    override fun onUpdateStoreError(responseCode: Int) = Unit
                },
            )
        } catch (error: Exception) {
            mainHandler.removeCallbacks(timeout)
            once.failure(FlutterError("nativeFailure", error.message, null))
        }
    }

    override fun requestPushPermission(callback: (Result<NativePermissionStatus>) -> Unit) {
        val currentActivity = activity
        if (currentActivity == null) {
            callback(
                Result.failure(FlutterError("noActivity", "No Activity is attached", null)),
            )
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            callback(Result.success(NativePermissionStatus.GRANTED))
            return
        }
        if (ContextCompat.checkSelfPermission(
                currentActivity,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
        ) {
            callback(Result.success(NativePermissionStatus.GRANTED))
            return
        }
        val once = OnceCallback(callback, mainHandler)
        permissionCallback = once
        ActivityCompat.requestPermissions(
            currentActivity,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            permissionRequestCode,
        )
    }

    override fun getPushPermissionStatus(): NativePermissionStatus {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return NativePermissionStatus.GRANTED
        }
        val granted =
            ContextCompat.checkSelfPermission(
                appContext,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
        return if (granted) {
            NativePermissionStatus.GRANTED
        } else {
            NativePermissionStatus.DENIED
        }
    }

    override fun getHmsToken(callback: (Result<String?>) -> Unit) {
        val once = OnceCallback(callback, mainHandler)
        scope.launch(ioDispatcher) {
            try {
                val persisted = prefs.readToken()
                val appId = resolveAppId()
                if (appId.isNullOrEmpty()) {
                    once.success(persisted)
                    return@launch
                }
                val token = HmsInstanceId.getInstance(appContext).getToken(appId, "HCM")
                if (token.isNullOrEmpty()) {
                    once.success(persisted)
                    return@launch
                }
                prefs.saveToken(token)
                once.success(token)
            } catch (error: Exception) {
                val persisted = prefs.readToken()
                if (persisted != null) {
                    once.success(persisted)
                } else {
                    once.failure(FlutterError("tokenUnavailable", error.message, null))
                }
            }
        }
    }

    override fun consumeInitialNotification(): NativePushMessage? = prefs.consumeInitial()

    override fun onEngineAttached(binding: FlutterPlugin.FlutterPluginBinding) {
        engineAttached = true
        flutterApi = NativeFlutterApi(binding.binaryMessenger)
        HmsPushHub.host = this
        registerLifecycleCallbacks()
    }

    override fun onEngineDetached() {
        engineAttached = false
        flutterApi = null
        if (HmsPushHub.host === this) {
            HmsPushHub.host = null
        }
        scope.cancel()
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        unregisterLifecycleCallbacks()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attachActivity(binding)
        handleLaunchIntent(binding.activity.intent, coldStart = true)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        attachActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detachActivity()
    }

    override fun onDetachedFromActivity() {
        detachActivity()
    }

    private fun attachActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activity = binding.activity
        val intentListener =
            PluginRegistry.NewIntentListener { intent ->
                handleLaunchIntent(intent, coldStart = false)
                false
            }
        newIntentListener = intentListener
        binding.addOnNewIntentListener(intentListener)
        val permissionsListener =
            PluginRegistry.RequestPermissionsResultListener { requestCode, _, grantResults ->
                if (requestCode != permissionRequestCode) {
                    return@RequestPermissionsResultListener false
                }
                val granted =
                    grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED
                permissionCallback?.success(
                    if (granted) {
                        NativePermissionStatus.GRANTED
                    } else {
                        NativePermissionStatus.DENIED
                    },
                )
                permissionCallback = null
                true
            }
        permissionListener = permissionsListener
        binding.addRequestPermissionsResultListener(permissionsListener)
    }

    private fun detachActivity() {
        val binding = activityBinding
        val intentListener = newIntentListener
        val permissionsListener = permissionListener
        if (binding != null && intentListener != null) {
            binding.removeOnNewIntentListener(intentListener)
        }
        if (binding != null && permissionsListener != null) {
            binding.removeRequestPermissionsResultListener(permissionsListener)
        }
        activityBinding = null
        activity = null
        newIntentListener = null
        permissionListener = null
    }

    private fun handleLaunchIntent(
        intent: Intent?,
        coldStart: Boolean,
    ) {
        val message = HmsNotificationParser.fromIntent(intent) ?: return
        val fingerprint = fingerprint(message)
        if (fingerprint == prefs.lastOpenFingerprint()) {
            return
        }
        prefs.saveOpenFingerprint(fingerprint)
        if (coldStart) {
            prefs.saveInitial(message)
        } else {
            emitOpened(message)
        }
    }

    private fun registerLifecycleCallbacks() {
        if (lifecycleCallbacks != null) {
            return
        }
        val callbacks =
            object : Application.ActivityLifecycleCallbacks {
                override fun onActivityStarted(activity: Activity) {
                    startedActivities.incrementAndGet()
                }

                override fun onActivityStopped(activity: Activity) {
                    startedActivities.updateAndGet { current -> (current - 1).coerceAtLeast(0) }
                }

                override fun onActivityCreated(
                    activity: Activity,
                    savedInstanceState: Bundle?,
                ) = Unit

                override fun onActivityResumed(activity: Activity) = Unit

                override fun onActivityPaused(activity: Activity) = Unit

                override fun onActivitySaveInstanceState(
                    activity: Activity,
                    outState: Bundle,
                ) = Unit

                override fun onActivityDestroyed(activity: Activity) = Unit
            }
        lifecycleCallbacks = callbacks
        (appContext as? Application)?.registerActivityLifecycleCallbacks(callbacks)
    }

    private fun unregisterLifecycleCallbacks() {
        val callbacks = lifecycleCallbacks ?: return
        (appContext as? Application)?.unregisterActivityLifecycleCallbacks(callbacks)
        lifecycleCallbacks = null
        startedActivities.set(0)
    }

    private fun resolveAppId(): String? {
        return try {
            AGConnectInstance.getInstance()?.options?.getString("client/app_id")
        } catch (_: Exception) {
            null
        }
    }

    private fun fingerprint(message: NativePushMessage): String {
        return "${message.id.orEmpty()}|${message.clickUri.orEmpty()}|${message.data}"
    }
}
