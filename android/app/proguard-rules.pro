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

# Google Play Core (for deferred components) - ignore missing classes
-dontwarn com.google.android.play.core.**

# Material Components
-keep class com.google.android.material.** { *; }

# OkHttp / Retrofit (if used via plugins)
-keep class okhttp3.** { *; }
-keep class retrofit2.** { *; }

# Gson
-keep class com.google.gson.** { *; }

# Kotlin coroutines
-keep class kotlinx.coroutines.** { *; }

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
