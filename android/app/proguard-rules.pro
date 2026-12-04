# R8 rules for release builds (turned on 4 Dec 2026: Play flagged "DEX code optimization below threshold, obfuscation 1%",
# fix by Feb 2027). Most libraries (Room, WorkManager, OkHttp, Firebase, Play Billing, Media3, PostHog, kotlinx.serialization)
# ship their own rules. These cover what is looked up at run time.

# Readable crash lines in Play Console (Play gets the mapping file inside the .aab).
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# On-device Chotu: the LiteRT-LM engine calls back into these classes from native code.
-keep class com.google.ai.edge.litertlm.** { *; }
-dontwarn com.google.ai.edge.litertlm.**

# Enum names are saved in preferences and read back with valueOf (task ids, focus reasons and others). Keep them
# stable across updates.
-keepclassmembers enum com.upscpods.app.** { <fields>; public static **[] values(); public static ** valueOf(java.lang.String); }

# kotlinx.serialization: keep the generated serializers of our @Serializable models.
-keepattributes *Annotation*, InnerClasses
-keepclassmembers @kotlinx.serialization.Serializable class com.upscpods.app.** {
    *** Companion;
    kotlinx.serialization.KSerializer serializer(...);
}
-keep,includedescriptorclasses class com.upscpods.app.**$$serializer { *; }
