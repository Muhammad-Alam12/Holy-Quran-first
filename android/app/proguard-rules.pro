# v1.1.0 R8 keep rules (in addition to Flutter's own flutter_proguard_rules.pro
# and the consumer rules shipped inside each plugin/library AAR).

# --- Flutter embedding / plugins registered by reflection ---
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
# Play Core (deferred components) referenced by the embedding but not used
-dontwarn com.google.android.play.core.**

# --- flutter_local_notifications (Gson-serialised scheduled notifications) ---
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# --- alarm plugin (receivers/services started by the system, kotlinx-serialization models) ---
-keep class com.gdelataillade.alarm.** { *; }
-keep,includedescriptorclasses class **$$serializer { *; }

# --- Firebase: components are discovered from manifest metadata by reflection.
# (The Firebase AARs ship their own consumer rules; these narrow rules only make
# the discovery explicit. Database values are read as Maps, no POJOs.)
-keep class * implements com.google.firebase.components.ComponentRegistrar { <init>(); }
-keep class com.google.firebase.provider.FirebaseInitProvider
-dontwarn com.google.firebase.**

# --- Google Mobile Ads: the SDK ships consumer rules; keep the mediation /
# adapter entry points that are instantiated by name.
-keep class com.google.android.gms.ads.MobileAds { *; }
-keep class * extends com.google.android.gms.ads.mediation.Adapter { <init>(); }
-keep class io.flutter.plugins.googlemobileads.** { *; }
-dontwarn com.google.android.gms.**

# Keep enum helpers and Parcelables (used by notifications/alarm intents)
-keepclassmembers enum * { public static **[] values(); public static ** valueOf(java.lang.String); }
-keepclassmembers class * implements android.os.Parcelable { public static final ** CREATOR; }
