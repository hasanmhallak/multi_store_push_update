package com.hmh.multi_store_push_update

import kotlin.test.Test
import kotlin.test.assertNull

internal class HmsStoreIntentReaderTest {
    @Test
    fun nullIntentReturnsNull() {
        assertNull(HmsStoreIntentReader.read(null))
    }
}
