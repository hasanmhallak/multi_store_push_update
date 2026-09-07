package com.hmh.multi_store_push_update

import android.os.Handler
import android.os.Looper
import com.huawei.hms.push.HmsMessageService
import com.huawei.hms.push.RemoteMessage

/** HMS-only messaging service. Must not exist in the fcm source set. */
class HmsPushMessagingService : HmsMessageService() {
    override fun onNewToken(token: String) {
        handleToken(token)
    }

    override fun onNewToken(
        token: String,
        bundle: android.os.Bundle?,
    ) {
        handleToken(token)
    }

    override fun onMessageReceived(message: RemoteMessage) {
        val host = HmsPushHub.host
        if (host == null || !host.isEngineAttached() || !host.isForeground()) {
            return
        }
        val mapped = HmsRemoteMessageMapper.map(message)
        Handler(Looper.getMainLooper()).post { host.emitForegroundMessage(mapped) }
    }

    private fun handleToken(token: String) {
        if (token.isEmpty()) {
            return
        }
        HmsPushPreferences(applicationContext).saveToken(token)
        Handler(Looper.getMainLooper()).post {
            HmsPushHub.host?.emitToken(token)
        }
    }
}
