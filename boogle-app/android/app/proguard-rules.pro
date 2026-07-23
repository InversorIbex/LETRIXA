# ============================================================
# LETRIXA — ProGuard / R8 rules for release builds
# Generated from pre-launch audit. Do not remove without testing.
# ============================================================

# --- Flutter & Dart embedding ---
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# --- Kotlin coroutines / reflection ---
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keep class kotlin.Metadata { *; }
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**

# --- OkHttp / Okio (used by Supabase Realtime + many plugins) ---
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.conscrypt.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-keep class okio.** { *; }

# --- Supabase Flutter SDK (Realtime/Postgrest/GoTrue) ---
-keep class io.supabase.** { *; }
-keep class com.supabase.** { *; }
-dontwarn io.supabase.**
# Realtime uses reflection over Phoenix channels
-keep class org.phoenixframework.** { *; }
-dontwarn org.phoenixframework.**

# --- google_mobile_ads (AdMob) ---
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.internal.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# --- in_app_purchase / Play Billing ---
-keep class com.android.vending.billing.** { *; }
-keep class com.android.billingclient.api.** { *; }
-keep interface com.android.billingclient.api.** { *; }
-dontwarn com.android.billingclient.**

# --- audioplayers ---
-keep class xyz.luan.audioplayers.** { *; }
-dontwarn xyz.luan.audioplayers.**

# --- mobile_scanner (ML Kit / CameraX under the hood) ---
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.vision.** { *; }
-keep class androidx.camera.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.vision.**

# --- flutter_local_notifications ---
-keep class com.dexterous.** { *; }
-keep class androidx.core.app.NotificationCompat { *; }
-keep class androidx.core.app.NotificationCompat$* { *; }
-dontwarn com.dexterous.**

# --- Gson / JSON reflection (used by several plugins) ---
-keep class com.google.gson.** { *; }
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# --- Keep models that get serialized to/from JSON ---
-keepclassmembers class * {
  @com.fasterxml.jackson.annotation.* <fields>;
}

# --- Reempaquetado de clases ---
# Mueve todas las clases ofuscadas al paquete raíz: menos entradas en el
# pool de strings del DEX y jerarquía de paquetes aplanada. Va de la mano
# con -allowaccessmodification, que ya trae proguard-android-optimize.txt.
-repackageclasses ''

# --- Crash-friendly stack traces ---
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# --- Generic enum & Parcelable guards ---
-keepclassmembers enum * {
  public static **[] values();
  public static ** valueOf(java.lang.String);
}
-keep class * implements android.os.Parcelable {
  public static final ** CREATOR;
}
