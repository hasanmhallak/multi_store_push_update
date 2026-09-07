package com.hmh.multi_store_push_update

internal object HmsStoreUpdateMapper {
    fun map(
        status: Int,
        hasUpgradeStatus: Int,
        versionName: String?,
        newFeatures: String?,
        isCompulsoryUpdate: Int,
    ): NativeStoreUpdateInfo? {
        if (status != hasUpgradeStatus) {
            return null
        }
        if (versionName.isNullOrEmpty()) {
            return null
        }
        return NativeStoreUpdateInfo(
            versionName = versionName,
            releaseNotes = newFeatures ?: "",
            isCriticalUpdate = isCompulsoryUpdate == 1,
        )
    }
}
