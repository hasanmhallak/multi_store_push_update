package com.hmh.multi_store_push_update

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

/** Optional activity/engine hooks implemented by flavor HostApi classes. */
internal interface ActivityAwareNativeHost : NativeHostApi {
    fun onEngineAttached(binding: FlutterPlugin.FlutterPluginBinding) {}

    fun onEngineDetached() {}

    fun onAttachedToActivity(binding: ActivityPluginBinding) {}

    fun onDetachedFromActivity() {}

    fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {}

    fun onDetachedFromActivityForConfigChanges() {}
}
