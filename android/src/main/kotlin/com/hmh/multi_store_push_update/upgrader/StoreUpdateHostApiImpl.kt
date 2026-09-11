package com.hmh.multi_store_push_update.upgrader

import android.content.Context
import java.lang.ref.WeakReference

internal class StoreUpdateHostApiImpl : StoreUpdateHostApi {
    var contextRef: WeakReference<Context>? = null

    override fun checkForUpdate(callback: (Result<StoreUpdateInfo?>) -> Unit) {
        val context = contextRef?.get()
        if (context == null) {
            callback(Result.failure(FlutterError("no_context", "No Context attached", null)))
            return
        }
        if (!hasJosApps()) {
            callback(
                Result.failure(
                    FlutterError(
                        "missing_implementation",
                        "Add implementation of com.huawei.agconnect:agconnect-core, and com.huawei.hms:appservice in the app Gradle file",
                        null,
                    ),
                ),
            )
            return
        }
        HuaweiStoreUpdate.checkForUpdate(context, callback)
    }
}

internal fun hasJosApps(): Boolean {
    return try {
        Class.forName("com.huawei.hms.jos.JosApps")
        true
    } catch (_: ClassNotFoundException) {
        false
    }
}
