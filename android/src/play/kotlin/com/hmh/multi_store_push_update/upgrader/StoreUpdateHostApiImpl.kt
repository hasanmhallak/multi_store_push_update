package com.hmh.multi_store_push_update.upgrader

internal class StoreUpdateHostApiImpl : StoreUpdateHostApi {
    override fun checkForUpdate(callback: (Result<StoreUpdateInfo?>) -> Unit) {
        callback(
            Result.failure(
                FlutterError(
                    "missing_implementation",
                    "AppGallery updates are unavailable in the Play variant.",
                    null,
                ),
            ),
        )
    }
}
