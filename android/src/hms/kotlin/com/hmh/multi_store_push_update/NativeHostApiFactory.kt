package com.hmh.multi_store_push_update

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** HMS variant factory. FCM variant replaces this class in src/fcm. */
internal object NativeHostApiFactory {
    fun create(binding: FlutterPlugin.FlutterPluginBinding): ActivityAwareNativeHost {
        return HmsNativeHostApi(binding.applicationContext)
    }
}
