package com.hmh.multi_store_push_update

import android.content.Context

internal class HmsPushPreferences(
    context: Context,
) {
    private val prefs =
        context.applicationContext.getSharedPreferences(
            PREFS_NAME,
            Context.MODE_PRIVATE,
        )

    fun saveToken(token: String) {
        prefs.edit().putString(KEY_TOKEN, token).apply()
    }

    fun readToken(): String? = prefs.getString(KEY_TOKEN, null)?.takeIf { it.isNotEmpty() }

    fun saveInitial(message: NativePushMessage) {
        prefs.edit().putString(KEY_INITIAL, encode(message)).apply()
    }

    fun consumeInitial(): NativePushMessage? {
        val raw = prefs.getString(KEY_INITIAL, null) ?: return null
        prefs.edit().remove(KEY_INITIAL).apply()
        return decode(raw)
    }

    fun lastOpenFingerprint(): String? = prefs.getString(KEY_OPEN_FINGERPRINT, null)

    fun saveOpenFingerprint(value: String) {
        prefs.edit().putString(KEY_OPEN_FINGERPRINT, value).apply()
    }

    companion object {
        private const val PREFS_NAME = "multi_store_push_update_hms"
        private const val KEY_TOKEN = "token"
        private const val KEY_INITIAL = "initial_open"
        private const val KEY_OPEN_FINGERPRINT = "open_fingerprint"

        internal fun encode(message: NativePushMessage): String {
            val data =
                message.data
                    ?.entries
                    ?.joinToString("\u001f") { "${escape(it.key)}=${escape(it.value)}" }
                    .orEmpty()
            return listOf(
                escape(message.id),
                escape(message.title),
                escape(message.body),
                escape(message.clickUri),
                data,
            ).joinToString("\u001e")
        }

        internal fun decode(raw: String): NativePushMessage? {
            return try {
                val parts = raw.split("\u001e")
                if (parts.size < 5) {
                    return null
                }
                val data = linkedMapOf<String, String>()
                if (parts[4].isNotEmpty()) {
                    parts[4].split("\u001f").forEach { pair ->
                        val index = pair.indexOf('=')
                        if (index <= 0) {
                            return@forEach
                        }
                        data[unescape(pair.substring(0, index))] =
                            unescape(pair.substring(index + 1))
                    }
                }
                NativePushMessage(
                    id = nonempty(unescape(parts[0])),
                    data = data,
                    title = nonempty(unescape(parts[1])),
                    body = nonempty(unescape(parts[2])),
                    clickUri = nonempty(unescape(parts[3])),
                )
            } catch (_: Exception) {
                null
            }
        }

        private fun escape(value: String?): String {
            return (value ?: "")
                .replace("\\", "\\\\")
                .replace("=", "\\e")
                .replace("\u001e", "\\x")
                .replace("\u001f", "\\u")
        }

        private fun unescape(value: String): String {
            return value
                .replace("\\u", "\u001f")
                .replace("\\x", "\u001e")
                .replace("\\e", "=")
                .replace("\\\\", "\\")
        }

        private fun nonempty(value: String): String? = value.takeIf { it.isNotEmpty() }
    }
}
