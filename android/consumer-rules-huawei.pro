# Huawei's Push Kit and AppGallery update obfuscation guidance:
# https://developer.huawei.com/consumer/en/doc/development/HMSCore-Guides/android-config-obfuscation-scripts-0000001050176973
# https://developer.huawei.com/consumer/en/doc/hms-guides/appgallerykit-upgrade-devguide/
# The SDK AARs supply their own rules for AGConnect registration, HMS base,
# and network APIs. Keep the remaining Push Kit and Update SDK packages.
-keepattributes *Annotation*,Exceptions,InnerClasses,Signature,SourceFile,LineNumberTable
-keep class com.huawei.hms.push.** { *; }
-keep class com.huawei.hms.aaid.** { *; }
-keep class com.huawei.updatesdk.** { *; }

# update 5.0.2.300 and ag-homecountry 12.4.1.301 catch missing platform APIs
# in their device feature probes and return false or null.
-dontwarn com.huawei.android.app.PackageManagerEx
-dontwarn com.huawei.android.content.pm.ApplicationInfoEx
-dontwarn com.huawei.system.BuildEx

# update 5.0.2.300 HarmonyUtils probes BundleAdapter inside a catch-all.
# Bundle and device lookups run only after the probe succeeds.
-dontwarn com.huawei.ohos.localability.BundleAdapter
-dontwarn com.huawei.ohos.localability.base.BundleInfo
-dontwarn com.huawei.ohos.localability.base.DeviceInfo

# network-framework-compat 8.0.1.304 checks class availability in
# EmuiUtil and CreateFileUtil, with standard java.io storage fallbacks.
-dontwarn com.huawei.android.os.BuildEx$VERSION
-dontwarn com.huawei.libcore.io.ExternalStorageFile
-dontwarn com.huawei.libcore.io.ExternalStorageFileInputStream
-dontwarn com.huawei.libcore.io.ExternalStorageFileOutputStream
-dontwarn com.huawei.libcore.io.ExternalStorageRandomAccessFile

# componentverifysdk 13.3.1.301 checks for LogAdaptor and falls back to android.util.Log.
-dontwarn com.huawei.appgallery.log.LogAdaptor

# stats 6.13.0.303 gates the optional Analytics Kit calls on HianalyticsExist
# and uses the HMS analytics path otherwise. network-common 8.0.1.304
# catches a missing Analytics SDK in HianalyticsHelper and uses the HMS path.
-dontwarn com.huawei.hianalytics.process.HiAnalyticsConfig$Builder
-dontwarn com.huawei.hianalytics.process.HiAnalyticsConfig
-dontwarn com.huawei.hianalytics.process.HiAnalyticsInstance$Builder
-dontwarn com.huawei.hianalytics.process.HiAnalyticsInstance
-dontwarn com.huawei.hianalytics.process.HiAnalyticsManager
-dontwarn com.huawei.hianalytics.util.HiAnalyticTools
