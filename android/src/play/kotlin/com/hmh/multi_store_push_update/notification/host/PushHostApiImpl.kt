package com.hmh.multi_store_push_update.notification.host

internal class PushHostApiImpl : PushHostApi {
    override fun hasHmsPush(): Boolean = false

    override fun getInitialMessage(): NativePushMessage? = null

    override fun getToken(callback: (Result<String?>) -> Unit) {
        callback(
            Result.failure(
                FlutterError(
                    "missing_implementation",
                    "Huawei Push is unavailable in the Play variant.",
                    null,
                ),
            ),
        )
    }
}
