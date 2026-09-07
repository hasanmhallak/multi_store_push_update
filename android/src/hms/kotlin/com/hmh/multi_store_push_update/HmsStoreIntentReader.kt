package com.hmh.multi_store_push_update

import android.content.Intent
import android.os.Build
import com.huawei.updatesdk.service.appmgr.bean.ApkUpgradeInfo
import com.huawei.updatesdk.service.otaupdate.UpdateKey
import com.huawei.updatesdk.service.otaupdate.UpdateStatusCode

internal object HmsStoreIntentReader {
    fun read(intent: Intent?): NativeStoreUpdateInfo? {
        if (intent == null) {
            return null
        }
        val status = intent.getIntExtra(UpdateKey.STATUS, -1)
        val info = readInfo(intent)
        return HmsStoreUpdateMapper.map(
            status = status,
            hasUpgradeStatus = UpdateStatusCode.HAS_UPGRADE_INFO,
            versionName = info?.version_,
            newFeatures = info?.newFeatures_,
            isCompulsoryUpdate = info?.isCompulsoryUpdate_ ?: 0,
        )
    }

    private fun readInfo(intent: Intent): ApkUpgradeInfo? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getSerializableExtra(UpdateKey.INFO, ApkUpgradeInfo::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getSerializableExtra(UpdateKey.INFO) as? ApkUpgradeInfo
        }
    }
}
