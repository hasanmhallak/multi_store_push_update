package com.hmh.multi_store_push_update

import com.huawei.hms.push.RemoteMessage

internal object HmsRemoteMessageMapper {
    fun map(message: RemoteMessage): NativePushMessage {
        val data = message.dataOfMap ?: emptyMap()
        val notification = message.notification
        return NativePushMessage(
            id = message.messageId?.takeIf { it.isNotEmpty() } ?: data["id"] ?: data["messageId"],
            data = data,
            title = notification?.title,
            body = notification?.body,
            clickUri = data["click"] ?: data["deeplink"] ?: data["link"],
        )
    }
}
