# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Google Fonts
-keep class com.google.android.gms.** { *; }

# Keep annotations and generic type info (Gson needs Signature)
-keepattributes *Annotation*
-keepattributes Signature

# Gson (flutter_local_notifications uses it for serialization)
-keep class com.google.gson.** { *; }
-keep class com.google.gson.stream.** { *; }

# flutter_local_notifications
-keep class com.dexterous.** { *; }

# Play Core library (deferred components)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# RevenueCat
-keep class com.revenuecat.purchases.** { *; }

# Meta Audience Network
-dontwarn com.facebook.infer.annotation.**
