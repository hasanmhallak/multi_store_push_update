package com.hmh.multi_store_push_update

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

internal class OnceCallbackTest {
    @Test
    fun completesOnlyOnce() {
        var count = 0
        val once =
            OnceCallback<String?>(
                callback = { count += 1 },
                mainHandler = null,
            )
        once.success("one")
        once.success("two")
        once.failure(FlutterError("x", "y", null))
        assertEquals(1, count)
        assertTrue(once.isCompleted)
    }
}
