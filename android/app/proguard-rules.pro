# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Giữ tất cả classes của app
-keep class com.example.app_noti_bank.** { *; }

# Gson (nếu dùng)
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.** { *; }

# Bảo vệ các class model
-keep class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}

# Giữ native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Chống crash
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Giữ Service classes
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver

# Giữ NotificationListenerService
-keep class * extends android.service.notification.NotificationListenerService { *; }

# Tắt optimization để tránh lỗi R8
-dontoptimize
