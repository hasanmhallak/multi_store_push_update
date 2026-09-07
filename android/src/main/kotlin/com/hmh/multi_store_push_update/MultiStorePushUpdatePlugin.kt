package com.hmh.multi_store_push_update

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

/** Android registrar. Flavor-specific HostApi lives in fcm/hms source sets. */
class MultiStorePushUpdatePlugin :
    FlutterPlugin,
    ActivityAware {
    private var host: ActivityAwareNativeHost? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val impl = NativeHostApiFactory.create(binding)
        NativeHostApi.setUp(binding.binaryMessenger, impl)
        host = impl
        impl.onEngineAttached(binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        NativeHostApi.setUp(binding.binaryMessenger, null)
        host?.onEngineDetached()
        host = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        host?.onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        host?.onDetachedFromActivityForConfigChanges()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        host?.onReattachedToActivityForConfigChanges(binding)
    }

    override fun onDetachedFromActivity() {
        host?.onDetachedFromActivity()
    }
}
