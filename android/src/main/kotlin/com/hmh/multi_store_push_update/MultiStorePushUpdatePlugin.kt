package com.hmh.multi_store_push_update

import android.content.Intent
import com.hmh.multi_store_push_update.notification.host.PushFlutterApi
import com.hmh.multi_store_push_update.notification.host.PushHostApi
import com.hmh.multi_store_push_update.notification.host.PushHostApiImpl
import com.hmh.multi_store_push_update.notification.host.parseHmsTap
import com.hmh.multi_store_push_update.notification.pushEvent.PushEventHub
import com.hmh.multi_store_push_update.upgrader.StoreUpdateHostApi
import com.hmh.multi_store_push_update.upgrader.StoreUpdateHostApiImpl
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import java.lang.ref.WeakReference

class MultiStorePushUpdatePlugin :
    FlutterPlugin,
    ActivityAware {
    private val storeUpdateApi = StoreUpdateHostApiImpl()
    private val pushApi = PushHostApiImpl()
    private var capturedLaunchTap = false
    private var activityBinding: ActivityPluginBinding? = null
    private var newIntentListener: PluginRegistry.NewIntentListener? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        StoreUpdateHostApi.setUp(flutterPluginBinding.binaryMessenger, storeUpdateApi)
        PushHostApi.setUp(flutterPluginBinding.binaryMessenger, pushApi)
        pushApi.appContext = flutterPluginBinding.applicationContext
        PushEventHub.attach(PushFlutterApi(flutterPluginBinding.binaryMessenger))
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        StoreUpdateHostApi.setUp(binding.binaryMessenger, null)
        PushHostApi.setUp(binding.binaryMessenger, null)
        PushEventHub.detach()
        storeUpdateApi.contextRef = null
        pushApi.appContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        bindActivity(binding)
        captureLaunchTap(binding.activity.intent)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        unbindActivity()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        bindActivity(binding)
    }

    override fun onDetachedFromActivity() {
        unbindActivity()
    }

    private fun bindActivity(binding: ActivityPluginBinding) {
        storeUpdateApi.contextRef = WeakReference(binding.activity)
        activityBinding = binding
        val listener =
            PluginRegistry.NewIntentListener { intent ->
                emitMessageOpenedAppTap(intent)
                false
            }
        newIntentListener = listener
        binding.addOnNewIntentListener(listener)
    }

    private fun unbindActivity() {
        val listener = newIntentListener
        if (listener != null) {
            activityBinding?.removeOnNewIntentListener(listener)
        }
        newIntentListener = null
        activityBinding = null
        storeUpdateApi.contextRef = null
    }

    private fun captureLaunchTap(intent: Intent?) {
        if (capturedLaunchTap) {
            return
        }
        capturedLaunchTap = true
        val flags = intent?.flags ?: 0
        if (flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) {
            return
        }
        pushApi.captureLaunchMessage(intent)
    }

    private fun emitMessageOpenedAppTap(intent: Intent?) {
        val message = parseHmsTap(intent) ?: return
        PushEventHub.emitMessageOpenedApp(message)
    }
}
