package com.hmh.multi_store_push_update.notification.pushEvent

import com.hmh.multi_store_push_update.notification.host.NativePushMessage
import com.hmh.multi_store_push_update.notification.host.PushFlutterApi
import com.huawei.hms.push.RemoteMessage
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

internal object PushEventHub {
    private val mainScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    var flutterApi: PushFlutterApi? = null

    fun attach(api: PushFlutterApi) {
        flutterApi = api
    }

    fun detach() {
        flutterApi = null
    }

    fun emitToken(token: String) {
        if (token.isEmpty()) {
            return
        }
        send { it.onNativeTokenChanged(token) }
    }

    fun emitForeground(message: NativePushMessage) {
        send { it.onNativeForegroundMessage(message) }
    }

    fun emitMessageOpenedApp(message: NativePushMessage) {
        send { it.onNativeMessageOpenedApp(message) }
    }

    private fun send(block: suspend (PushFlutterApi) -> Unit) {
        val api = flutterApi ?: return
        mainScope.launch {
            try {
                block(api)
            } catch (_: Throwable) {
            }
        }
    }
}

internal fun RemoteMessage.toNativePushMessage(): NativePushMessage {
    val notification = notification
    val data = HashMap<String?, String?>()
    for ((key, value) in dataOfMap) {
        data[key] = value
    }
    return NativePushMessage(
        title = notification?.title,
        body = notification?.body,
        data = data,
    )
}
