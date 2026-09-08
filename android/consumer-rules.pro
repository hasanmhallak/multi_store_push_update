# HMS Core obfuscation (AppGallery in-app update / JosApps).
# https://developer.huawei.com/consumer/en/doc/hmscore-guides/config-obfuscation-scripts-0000001050033103
-ignorewarnings
-keepattributes *Annotation*
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable
-keep class com.huawei.hianalytics.**{*;}
-keep class com.huawei.updatesdk.**{*;}
-keep class com.huawei.hms.**{*;}
-keep class com.huawei.agconnect.**{*;}
