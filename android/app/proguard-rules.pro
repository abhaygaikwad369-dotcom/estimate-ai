# Preserve Flutter embedding, plugin registration, and launch Activity explicitly
-keep public class * extends io.flutter.embedding.android.FlutterActivity { *; }
-keep public class * extends io.flutter.embedding.android.FlutterFragmentActivity { *; }
-keep class com.estimateai.app.MainActivity { *; }
-keep class com.estimateai.app.** { *; }
-keep class io.flutter.** { *; }
-dontwarn java.awt.**
# Standard Flutter rule for unused Play Core deferred components during R8 minify
-dontwarn com.google.android.play.core.**
# Preserve stack-trace line numbers for accurate crash diagnosis
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
