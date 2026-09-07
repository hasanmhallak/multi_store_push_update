package com.hmh.multi_store_push_update

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class FcmNativeHostApiTest {
    private val api = FcmNativeHostApi()

    @Test
    fun compiledProviderIsFcm() {
        assertEquals(NativePushProvider.FCM, api.getCompiledProvider())
    }

    @Test
    fun checkForUpdateReturnsNull() {
        var value: NativeStoreUpdateInfo? = NativeStoreUpdateInfo(versionName = "sentinel")
        api.checkForUpdate { result ->
            value = result.getOrNull()
        }
        assertNull(value)
    }

    @Test
    fun hmsTokenIsNull() {
        var value: String? = "sentinel"
        api.getHmsToken { result ->
            value = result.getOrNull()
        }
        assertNull(value)
    }
}
