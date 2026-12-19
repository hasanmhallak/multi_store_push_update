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

    override fun hasHmsPush(): Boolean = true

    override fun getToken(callback: (Result<String?>) -> Unit) {
        val context = appContext
        if (context == null) {
            callback(Result.failure(FlutterError("no_context", "No Context attached", null)))
            return
        }
        HuaweiPush.getToken(context, callback)
    }
}
