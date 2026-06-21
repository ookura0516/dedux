# Flutter / Android release shrink 用ルール
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Play Core（split install / deferred components）は未使用なので警告を抑制
-dontwarn com.google.android.play.core.**
