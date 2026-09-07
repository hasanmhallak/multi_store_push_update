package com.hmh.multi_store_push_update

internal object HmsPushHub {
    @Volatile
    var host: HmsNativeHostApi? = null
}
