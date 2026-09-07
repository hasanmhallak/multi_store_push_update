package com.hmh.multi_store_push_update

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** FCM variant factory. HMS variant replaces this class in src/hms. */
internal object NativeHostApiFactory {
    fun create(binding: FlutterPlugin.FlutterPluginBinding): ActivityAwareNativeHost {
        return FcmNativeHostApi()
    }
}
