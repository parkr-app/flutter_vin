group = "app.parkr.vin.flutter"
version = "0.1.1"

buildscript {
    val kotlinVersion = "2.4.0"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

rootProject.allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

val coreDir = System.getenv("VIN_CORE_DIR")?.takeIf { it.isNotEmpty() }?.let { File(it, "android/vin") }

android {
    namespace = "app.parkr.vin.flutter"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
            if (coreDir != null) {
                java.srcDirs("$coreDir/src/main/java")
                resources.srcDirs("$coreDir/src/main/resources")
            }
        }
    }

    defaultConfig {
        minSdk = 24
        if (coreDir != null) {
            consumerProguardFiles(File(coreDir, "consumer-rules.pro"))
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.core:core:1.13.1")
    if (coreDir != null) {
        implementation("androidx.lifecycle:lifecycle-runtime:2.6.2")
        implementation("androidx.exifinterface:exifinterface:1.3.7")
        implementation("androidx.camera:camera-core:1.5.1")
        implementation("androidx.camera:camera-camera2:1.5.1")
        implementation("androidx.camera:camera-lifecycle:1.5.1")
        implementation("androidx.camera:camera-view:1.5.1")
        implementation("com.google.mlkit:text-recognition:16.0.1")
        implementation("com.google.mlkit:barcode-scanning:17.3.0")
    } else {
        implementation("app.parkr:vin:0.1.1")
    }
}
