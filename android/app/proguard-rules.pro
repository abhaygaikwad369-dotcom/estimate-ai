# Preserve Flutter embedding & Dart JNI reflection classes
-keep class io.flutter.** { *; }
-keep class com.estimateai.app.** { *; }
-dontwarn java.awt.**
# Standard Flutter rule for unused Play Core deferred components during R8 minify
-dontwarn com.google.android.play.core.**
