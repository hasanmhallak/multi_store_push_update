package com.hmh.multi_store_push_update

/** FCM/Play compiled variant. Push and store lookup are handled in Dart. */
internal class FcmNativeHostApi : ActivityAwareNativeHost {
    override fun getCompiledProvider(): NativePushProvider = NativePushProvider.FCM

    override fun checkForUpdate(callback: (Result<NativeStoreUpdateInfo?>) -> Unit) {
        callback(Result.success(null))
    }

    override fun requestPushPermission(callback: (Result<NativePermissionStatus>) -> Unit) {
        callback(Result.success(NativePermissionStatus.GRANTED))
    }

    override fun getPushPermissionStatus(): NativePermissionStatus = NativePermissionStatus.GRANTED

    override fun getHmsToken(callback: (Result<String?>) -> Unit) {
        callback(Result.success(null))
    }

    override fun consumeInitialNotification(): NativePushMessage? = null
}
