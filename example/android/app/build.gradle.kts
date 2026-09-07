plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.hmh.multi_store_push_update_example"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.hmh.multi_store_push_update_example"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        missingDimensionStrategy("pushProvider", "fcm")
    }

    flavorDimensions += "store"
    productFlavors {
        create("play") {
            dimension = "store"
            isDefault = true
        }
        create("huawei") {
            dimension = "store"
            missingDimensionStrategy("pushProvider", "hms")
        }
    }

    buildTypes {
        release {
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

fun Project.assertNoHuaweiArtifacts(configurationName: String) {
    val leaked =
        configurations
            .getByName(configurationName)
            .incoming
            .resolutionResult
            .allComponents
            .mapNotNull { it.moduleVersion }
            .filter { it.group.startsWith("com.huawei") }
            .map { "${it.group}:${it.name}:${it.version}" }
    if (leaked.isNotEmpty()) {
        throw GradleException("Huawei artifacts leaked into $configurationName: $leaked")
    }
}

fun Project.assertHasHmsArtifacts(configurationName: String) {
    val artifacts =
        configurations
            .getByName(configurationName)
            .incoming
            .resolutionResult
            .allComponents
            .mapNotNull { it.moduleVersion }
            .map { "${it.group}:${it.name}" }
            .toSet()
    val required =
        setOf(
            "com.huawei.hms:push",
            "com.huawei.hms:appservice",
        )
    val missing = required.filterNot { artifacts.contains(it) }
    if (missing.isNotEmpty()) {
        throw GradleException("Huawei classpath $configurationName is missing $missing")
    }
}

tasks.register("assertPlayHasNoHms") {
    doLast {
        assertNoHuaweiArtifacts("playDebugRuntimeClasspath")
        assertNoHuaweiArtifacts("playReleaseRuntimeClasspath")
    }
}

tasks.register("assertHuaweiHasHms") {
    doLast {
        assertHasHmsArtifacts("huaweiDebugRuntimeClasspath")
        assertHasHmsArtifacts("huaweiReleaseRuntimeClasspath")
    }
}
