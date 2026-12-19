package com.hmh.multi_store_push_update.notification.pushEvent

import android.os.Bundle
import com.hmh.multi_store_push_update.notification.host.HuaweiPush
import com.huawei.hms.push.HmsMessageService
import com.huawei.hms.push.RemoteMessage

class HmsPushService : HmsMessageService() {
    override fun onNewToken(token: String) {
        super.onNewToken(token)
        HuaweiPush.onNewToken(token)
    }

    override fun onNewToken(
        token: String,
        bundle: Bundle,
    ) {
        super.onNewToken(token, bundle)
        HuaweiPush.onNewToken(token)
    }

    override fun onMessageReceived(message: RemoteMessage) {
        PushEventHub.emitForeground(message.toNativePushMessage())
    }
}
