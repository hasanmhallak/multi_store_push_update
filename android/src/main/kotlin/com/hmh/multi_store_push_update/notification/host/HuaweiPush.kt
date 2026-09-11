package com.hmh.multi_store_push_update.notification.host

import android.content.Context
import com.hmh.multi_store_push_update.notification.pushEvent.PushEventHub
import com.huawei.agconnect.AGConnectInstance
import com.huawei.agconnect.AGConnectOptionsBuilder
import com.huawei.hms.aaid.HmsInstanceId
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

internal object HuaweiPush {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val lock = Any()
    private var getTokenValue: String? = null
    private var fromService: String? = null
    private var tokenWaiter: CompletableDeferred<String>? = null

    fun onNewToken(token: String) {
        if (token.isEmpty()) {
            return
        }
        var emit = false
        synchronized(lock) {
            val waiter = tokenWaiter
            if (waiter != null) {
                fromService = token
                getTokenValue = token
                tokenWaiter = null
                waiter.complete(token)
                return
            }
            if (token == getTokenValue) {
                fromService = token
                return
            }
            if (token == fromService) {
                return
            }
            fromService = token
            emit = true
        }
        if (emit) {
            PushEventHub.emitToken(token)
        }
    }

    fun getToken(
        context: Context,
        callback: (Result<String?>) -> Unit,
    ) {
        scope.launch {
            try {
                val appContext = context.applicationContext
                val appId = hmsAppId(appContext)
                if (appId.isNullOrEmpty()) {
                    callback(
                        Result.failure(
                            FlutterError(
                                "missing_implementation",
                                "Add agconnect-services.json and implementation of com.huawei.agconnect:agconnect-core",
                                null,
                            ),
                        ),
                    )
                    return@launch
                }
                val fromHms = HmsInstanceId.getInstance(appContext).getToken(appId, "HCM")
                if (!fromHms.isNullOrEmpty()) {
                    synchronized(lock) {
                        getTokenValue = fromHms
                    }
                    callback(Result.success(fromHms))
                    return@launch
                }
                callback(Result.success(waitForServiceToken()))
            } catch (error: Throwable) {
                callback(Result.failure(FlutterError("hms_failure", error.message, error.javaClass.name)))
            }
        }
    }

    private suspend fun waitForServiceToken(): String {
        val waiter: CompletableDeferred<String>
        synchronized(lock) {
            val pending = fromService
            if (!pending.isNullOrEmpty()) {
                getTokenValue = pending
                return pending
            }
            waiter = tokenWaiter ?: CompletableDeferred<String>().also { tokenWaiter = it }
        }
        return waiter.await()
    }
}

internal fun hmsAppId(context: Context): String? {
    return try {
        AGConnectOptionsBuilder().build(context).getString("client/app_id")
    } catch (_: Throwable) {
        try {
            AGConnectInstance.getInstance()?.options?.getString("client/app_id")
        } catch (_: Throwable) {
            null
        }
    }
}
