package com.hmh.multi_store_push_update

import android.content.Intent

internal object HmsNotificationParser {
    fun fromIntent(intent: Intent?): NativePushMessage? {
        val extras = intent?.extras ?: return null
        val data = linkedMapOf<String, String>()
        for (key in extras.keySet()) {
            if (key.startsWith("android.") || key.startsWith("io.flutter.")) {
                continue
            }
            val value = extras.get(key) ?: continue
            data[key] = value.toString()
        }
        return fromData(data)
    }

    fun fromData(data: Map<String, String>): NativePushMessage? {
        if (!looksLikePush(data)) {
            return null
        }
        val id = data["id"] ?: data["messageId"] ?: data["_push_msgid"] ?: data["msgId"]
        val click = data["click"] ?: data["deeplink"] ?: data["link"]
        return NativePushMessage(
            id = id,
            data = data,
            title = data["title"],
            body = data["body"] ?: data["message"],
            clickUri = click,
        )
    }

    private fun looksLikePush(data: Map<String, String>): Boolean {
        return data.keys.any { key ->
            key.startsWith("_push") ||
                key.equals("click", ignoreCase = true) ||
                key.equals("deeplink", ignoreCase = true) ||
                key.equals("messageId", ignoreCase = true) ||
                key.equals("msgId", ignoreCase = true) ||
                key.contains("hms", ignoreCase = true)
        }
    }
}
