group = "com.hmh.multi_store_push_update"
version = "1.0-SNAPSHOT"

allprojects {
    repositories {
        google()
        mavenCentral()
        maven("https://developer.huawei.com/repo/")
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.hmh.multi_store_push_update"

    compileSdk = 37

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
    }

    defaultConfig {
        minSdk = 26
    }

    flavorDimensions += "store"
    productFlavors {
        create("play") {
            dimension = "store"
        }
        create("huawei") {
            dimension = "store"
            consumerProguardFiles("consumer-rules-huawei.pro")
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
    add("huaweiImplementation", "com.huawei.agconnect:agconnect-core:1.9.6.300")
    add("huaweiImplementation", "com.huawei.hms:push:6.13.0.301")
    add("huaweiImplementation", "com.huawei.hms:appservice:6.14.0.301")
}
