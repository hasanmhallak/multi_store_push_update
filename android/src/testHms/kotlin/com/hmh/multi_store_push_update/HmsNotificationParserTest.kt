package com.hmh.multi_store_push_update

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class HmsNotificationParserTest {
    @Test
    fun ignoresLauncherIntentWithoutPushKeys() {
        assertNull(HmsNotificationParser.fromData(mapOf("from_launcher" to "1")))
    }

    @Test
    fun parsesPushExtrasAndClick() {
        val message =
            HmsNotificationParser.fromData(
                mapOf(
                    "_push_msgid" to "abc",
                    "click" to "app://chat",
                    "title" to "Hello",
                ),
            )
        assertEquals("abc", message?.id)
        assertEquals("app://chat", message?.clickUri)
        assertEquals("Hello", message?.title)
    }
}
