package com.hmh.multi_store_push_update

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class HmsPushPreferencesCodecTest {
    @Test
    fun roundTripMessage() {
        val original =
            NativePushMessage(
                id = "1",
                data = mapOf("click" to "app://home"),
                title = "t",
                body = "b",
                clickUri = "app://home",
            )
        val decoded = HmsPushPreferences.decode(HmsPushPreferences.encode(original))
        assertEquals(original.id, decoded?.id)
        assertEquals(original.title, decoded?.title)
        assertEquals(original.body, decoded?.body)
        assertEquals(original.clickUri, decoded?.clickUri)
        assertEquals("app://home", decoded?.data?.get("click"))
    }

    @Test
    fun decodeInvalidReturnsNull() {
        assertNull(HmsPushPreferences.decode("not-json"))
    }
}
