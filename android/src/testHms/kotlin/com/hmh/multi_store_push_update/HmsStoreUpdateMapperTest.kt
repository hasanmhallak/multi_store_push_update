package com.hmh.multi_store_push_update

import com.huawei.updatesdk.service.otaupdate.UpdateStatusCode
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

internal class HmsStoreUpdateMapperTest {
    @Test
    fun returnsNullWhenStatusIsNotUpgrade() {
        val mapped =
            HmsStoreUpdateMapper.map(
                status = -1,
                hasUpgradeStatus = UpdateStatusCode.HAS_UPGRADE_INFO,
                versionName = "2.0.0",
                newFeatures = "notes",
                isCompulsoryUpdate = 1,
            )
        assertNull(mapped)
    }

    @Test
    fun returnsNullWhenVersionNameMissing() {
        val mapped =
            HmsStoreUpdateMapper.map(
                status = UpdateStatusCode.HAS_UPGRADE_INFO,
                hasUpgradeStatus = UpdateStatusCode.HAS_UPGRADE_INFO,
                versionName = "",
                newFeatures = "notes",
                isCompulsoryUpdate = 0,
            )
        assertNull(mapped)
    }

    @Test
    fun mapsCompulsoryUpdate() {
        val mapped =
            HmsStoreUpdateMapper.map(
                status = UpdateStatusCode.HAS_UPGRADE_INFO,
                hasUpgradeStatus = UpdateStatusCode.HAS_UPGRADE_INFO,
                versionName = "2.1.0",
                newFeatures = "notes",
                isCompulsoryUpdate = 1,
            )
        assertEquals("2.1.0", mapped?.versionName)
        assertEquals("notes", mapped?.releaseNotes)
        assertTrue(mapped?.isCriticalUpdate == true)
    }
}
