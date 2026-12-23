# jaudiotagger makes ID3 frame bodies by class name (TagChannel).
-keep class org.jaudiotagger.** { *; }
-dontwarn org.jaudiotagger.**
-dontwarn java.awt.**
-dontwarn javax.imageio.**
-dontwarn javax.swing.**
# Crash details in feedback (CrashLog) name our own code.
-keepnames class com.zemaapp.zema.** { *; }
-keepattributes SourceFile,LineNumberTable
