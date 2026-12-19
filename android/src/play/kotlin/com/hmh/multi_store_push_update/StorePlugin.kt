package com.hmh.multi_store_push_update

import com.hmh.multi_store_push_update.notification.host.PushHostApi
import com.hmh.multi_store_push_update.notification.host.PushHostApiImpl
import com.hmh.multi_store_push_update.upgrader.StoreUpdateHostApi
import com.hmh.multi_store_push_update.upgrader.StoreUpdateHostApiImpl
import io.flutter.embedding.engine.plugins.FlutterPlugin

abstract class StorePlugin : FlutterPlugin {
    private val pushApi = PushHostApiImpl()
    private val storeUpdateApi = StoreUpdateHostApiImpl()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PushHostApi.setUp(binding.binaryMessenger, pushApi)
        StoreUpdateHostApi.setUp(binding.binaryMessenger, storeUpdateApi)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PushHostApi.setUp(binding.binaryMessenger, null)
        StoreUpdateHostApi.setUp(binding.binaryMessenger, null)
    }
}
