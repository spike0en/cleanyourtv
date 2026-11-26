# Shrink and optimise with R8; keep AndroidManifest entry points and stack line tables while stripping verbose Log.v/d.
-keepattributes LineNumberTable
-renamesourcefileattribute T
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
