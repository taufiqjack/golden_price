# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# flutter_local_notifications (used by alice_notification at startup).
# The plugin ships no consumer rules and serializes its models with Gson,
# which R8 breaks in release ("Missing type parameter" crash).
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# Google Play Billing (in_app_purchase)
-keep class com.android.vending.billing.** { *; }

# flutter_inappwebview
-keep class com.pichillilorenzo.flutter_inappwebview_android.** { *; }

# Play Core (referenced by Flutter deferred components, not bundled)
-dontwarn com.google.android.play.core.**

# WorkManager / Room (pulled in by plugins/Firebase).
# Room instantiates the generated *_Impl database reflectively via its no-arg
# constructor; R8 strips it -> "Failed to create an instance of
# androidx.work.impl.WorkDatabase" crash at startup.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class androidx.work.impl.background.systemjob.SystemJobService
-keep class androidx.work.impl.foreground.SystemForegroundService
-dontwarn androidx.room.paging.**
