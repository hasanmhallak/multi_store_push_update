package com.hmh.multi_store_push_update.notification.host

import android.content.Context
import android.content.Intent

internal class PushHostApiImpl : PushHostApi {
    var appContext: Context? = null
    private var initialMessage: NativePushMessage? = null

    fun captureLaunchMessage(intent: Intent?) {
        if (initialMessage != null) {
            return
        }
        initialMessage = parseHmsTap(intent)
    }

    override fun getInitialMessage(): NativePushMessage? {
        val message = initialMessage
        initialMessage = null
        return message
    }

    override fun hasHmsPush(): Boolean = hasHmsMessaging()

    override fun getToken(callback: (Result<String?>) -> Unit) {
        val context = appContext
        if (context == null) {
            callback(Result.failure(FlutterError("no_context", "No Context attached", null)))
            return
        }
        if (!hasHmsMessaging()) {
            callback(
                Result.failure(
                    FlutterError(
                        "missing_implementation",
                        "Add implementation of com.huawei.hms:push in the app Gradle file",
                        null,
                    ),
                ),
            )
            return
        }
        HuaweiPush.getToken(context, callback)
    }
}

internal fun hasHmsMessaging(): Boolean {
    return try {
        Class.forName("com.huawei.hms.push.HmsMessaging")
        true
    } catch (_: ClassNotFoundException) {
        false
    }
}
