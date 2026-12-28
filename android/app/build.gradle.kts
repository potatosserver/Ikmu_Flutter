import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 若本機或 CI 已放置 android/app/google-services.json，自動套用 Google Services 外掛
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.potatossever.ikmuplus"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    androidResources {
        // 僅保留繁體中文與英文資源，過濾 Play Services / AndroidX 內建的 70+ 種無用語系
        localeFilters += listOf("zh", "zh-rTW", "en")
    }

    defaultConfig {
        applicationId = "com.potatossever.ikmuplus"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { rootProject.file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else if (System.getenv("CI") == "true") {
                throw GradleException("Release build in CI requires android/key.properties; refusing to fall back to debug keystore.")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    packaging {
        jniLibs {
            // Compress native .so libraries inside the APK to substantially reduce download size
            useLegacyPackaging = true

            // 當僅指定單一或部分 --target-platform（例如本機編譯 android-arm64）且未啟用 --split-per-abi 時，
            // 排除未請求 ABI 的第三方 .so（CameraX / DataStore / dartjni），避免 arm64 APK 夾帶其他架構 .so；
            // --split-per-abi（GitHub 分架構 APK）與未指定 target-platform 的 AAB 編譯不受影響。
            val isSplitPerAbi = project.findProperty("split-per-abi")?.toString()?.toBoolean() == true
            val targetPlatformsRaw = project.findProperty("target-platform")?.toString()
            if (!isSplitPerAbi && !targetPlatformsRaw.isNullOrBlank()) {
                val platformToAbi = mapOf(
                    "android-arm" to "armeabi-v7a",
                    "android-arm64" to "arm64-v8a",
                    "android-x64" to "x86_64",
                )
                val requestedAbis = targetPlatformsRaw
                    .split(",")
                    .mapNotNull { platformToAbi[it.trim()] }
                    .toSet()
                if (requestedAbis.isNotEmpty()) {
                    val excludedAbis = setOf("armeabi-v7a", "arm64-v8a", "x86", "x86_64") - requestedAbis
                    excludes += excludedAbis.map { "lib/$it/*.so" }
                }
            }
        }
        resources {
            excludes += setOf(
                "google/**/*.proto",
                "META-INF/*.kotlin_module",
                "META-INF/androidx/**/LICENSE.txt",
                "**/*.kotlin_builtins",
                "DebugProbesKt.bin",
                "org/eclipse/paho/client/mqttv3/package-info.html",
            )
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

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.16.0"))
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("org.eclipse.paho:org.eclipse.paho.client.mqttv3:1.2.5")
}
