# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Ikmu Plus native components (Widgets, IRS Foreground Service, Alarm/Boot Receivers)
-keep class com.potatossever.ikmuplus.** { *; }

# Eclipse Paho MQTT Client (uses ServiceLoader reflection for TCP/SSL NetworkModuleFactory)
-keep class org.eclipse.paho.** { *; }
-dontwarn org.eclipse.paho.**

# Mobile Scanner (plugin 與 MLKit/CameraX 各自已附帶 consumer ProGuard rules，僅保留外掛入口與條碼掃描核心)
-keep class dev.steenbakker.mobile_scanner.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn androidx.camera.**

# Google Play Core (for deferred components) - ignore missing classes
-dontwarn com.google.android.play.core.**

# Keep native libraries
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep annotations
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes EnclosingMethod

# Keep Flutter generated code
-keep class **GeneratedPluginRegistrant { *; }
-keep class **PluginRegistry { *; }

# Avoid obfuscating resource names (for shrinkResources)
-keepclassmembers class **.R$* {
    public static <fields>;
}
