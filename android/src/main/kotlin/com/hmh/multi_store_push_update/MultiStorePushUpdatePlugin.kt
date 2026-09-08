package com.hmh.multi_store_push_update

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import java.lang.ref.WeakReference

class MultiStorePushUpdatePlugin :
    FlutterPlugin,
    ActivityAware {
    private val storeUpdateApi = StoreUpdateHostApiImpl()

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        StoreUpdateHostApi.setUp(flutterPluginBinding.binaryMessenger, storeUpdateApi)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        StoreUpdateHostApi.setUp(binding.binaryMessenger, null)
        storeUpdateApi.contextRef = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        storeUpdateApi.contextRef = WeakReference(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        storeUpdateApi.contextRef = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        storeUpdateApi.contextRef = WeakReference(binding.activity)
    }

    override fun onDetachedFromActivity() {
        storeUpdateApi.contextRef = null
    }
}
