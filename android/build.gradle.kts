group = "com.hmh.multi_store_push_update"
version = "1.0-SNAPSHOT"

buildscript {
    val kotlinVersion = "2.4.0"
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://developer.huawei.com/repo/") }
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://developer.huawei.com/repo/") }
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.hmh.multi_store_push_update"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    flavorDimensions += "pushProvider"
    productFlavors {
        create("fcm") {
            dimension = "pushProvider"
            isDefault = true
        }
        create("hms") {
            dimension = "pushProvider"
        }
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
        getByName("fcm") {
            java.srcDirs("src/fcm/kotlin")
        }
        getByName("hms") {
            java.srcDirs("src/hms/kotlin")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
        getByName("testFcm") {
            java.srcDirs("src/testFcm/kotlin")
        }
        getByName("testHms") {
            java.srcDirs("src/testHms/kotlin")
        }
    }

    defaultConfig {
        minSdk = 24
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("org.mockito:mockito-core:5.0.0")
    add("hmsImplementation", "com.huawei.hms:push:6.13.0.301")
    add("hmsImplementation", "com.huawei.hms:appservice:6.14.0.300")
    add("hmsImplementation", "com.huawei.agconnect:agconnect-core:1.9.3.300")
}
