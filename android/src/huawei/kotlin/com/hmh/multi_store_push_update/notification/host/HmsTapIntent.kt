package com.hmh.multi_store_push_update.notification.host

import android.content.Intent
import android.os.Bundle

internal fun parseHmsTap(intent: Intent?): NativePushMessage? {
    val extras = intent?.extras ?: return null
    if (!isHmsNotificationTap(extras)) {
        return null
    }
    val data = mutableMapOf<String?, String?>()
    for (key in extras.keySet()) {
        @Suppress("DEPRECATION")
        val value = extras.get(key) ?: continue
        data[key] = value.toString()
    }
    return NativePushMessage(
        title = extras.getString("title"),
        body = extras.getString("body") ?: extras.getString("message"),
        data = data,
    )
}

private fun isHmsNotificationTap(extras: Bundle): Boolean {
    return extras.containsKey("_push_msgid") ||
        extras.containsKey("_push_cmd_type") ||
        extras.containsKey("_push_notifyid")
}
