package com.hmh.multi_store_push_update.upgrader

import android.content.Context
import android.content.Intent
import com.huawei.hms.jos.JosApps
import com.huawei.updatesdk.service.appmgr.bean.ApkUpgradeInfo
import com.huawei.updatesdk.service.otaupdate.CheckUpdateCallBack
import com.huawei.updatesdk.service.otaupdate.UpdateKey
import com.huawei.updatesdk.service.otaupdate.UpdateStatusCode
import java.lang.ref.WeakReference

internal object HuaweiStoreUpdate {
    fun checkForUpdate(
        context: Context,
        callback: (Result<StoreUpdateInfo?>) -> Unit,
    ) {
        try {
            JosApps.getAppUpdateClient(context)
                .checkAppUpdate(context, Callback(context, callback))
        } catch (error: Throwable) {
            callback(Result.failure(FlutterError("hms_failure", error.message, error.javaClass.name)))
        }
    }
}

private class Callback(
    context: Context,
    private val callback: (Result<StoreUpdateInfo?>) -> Unit,
) : CheckUpdateCallBack {
    private val contextRef = WeakReference(context)

    override fun onUpdateInfo(intent: Intent?) {
        if (contextRef.get() == null) {
            callback(Result.failure(FlutterError("no_context", "No Context attached", null)))
            return
        }
        callback(parseUpdateIntent(intent))
    }

    override fun onMarketInstallInfo(intent: Intent?) {
        // Reserved method. No handling is required.
    }

    override fun onMarketStoreError(responseCode: Int) {
        // Reserved method. No handling is required.
    }

    override fun onUpdateStoreError(responseCode: Int) {
        // Reserved method. No handling is required.
    }
}

internal fun parseUpdateIntent(intent: Intent?): Result<StoreUpdateInfo?> {
    if (intent == null) {
        return Result.failure(FlutterError("check_failed", "Empty update intent", null))
    }
    val status = intent.getIntExtra(UpdateKey.STATUS, -1)
    val failCode = intent.getIntExtra(UpdateKey.FAIL_CODE, -1)
    val failReason = intent.getStringExtra(UpdateKey.FAIL_REASON)
    return when (status) {
        UpdateStatusCode.HAS_UPGRADE_INFO -> {
            @Suppress("DEPRECATION")
            val info = intent.getSerializableExtra(UpdateKey.INFO) as? ApkUpgradeInfo
            val versionName = info?.version_
            if (info == null || versionName.isNullOrEmpty()) {
                Result.failure(
                    FlutterError("invalid_update_info", failReason ?: "Upgrade info missing", failCode),
                )
            } else {
                Result.success(
                    StoreUpdateInfo(
                        versionName = versionName,
                        newFeatures = info.newFeatures_,
                        isCompulsoryUpdate = info.isCompulsoryUpdate_ == 1,
                    ),
                )
            }
        }
        UpdateStatusCode.NO_UPGRADE_INFO -> Result.success(null)
        else -> {
            Result.failure(
                FlutterError(
                    "check_failed",
                    failReason ?: "AppGallery check failed",
                    "status=$status failCode=$failCode",
                ),
            )
        }
    }
}
