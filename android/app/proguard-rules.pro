# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.

# PyTorch Lite specific ProGuard rules
-keep class org.pytorch.** { *; }
-keep class com.facebook.jni.** { *; }
-keep class com.facebook.soloader.** { *; }

# Keep PyTorch native methods
-keepclassmembers class * {
    native <methods>;
}

# Keep PyTorch model loading classes
-keep class org.pytorch.LiteModuleLoader { *; }
-keep class org.pytorch.IValue { *; }
-keep class org.pytorch.Module { *; }
-keep class org.pytorch.Tensor { *; }

# Keep JNI methods and classes
-keep class * {
    native <methods>;
}

# Preserve all native library names
-keepnames class * {
    static {
        System.loadLibrary(*);
    }
}

# Flutter specific rules
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# Firebase specific rules (if using Firebase)
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Image picker and camera rules
-keep class androidx.camera.** { *; }

# Keep all classes that have native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Don't obfuscate any native library loading
-keepnames class ** {
    static {
        java.lang.System.loadLibrary(...);
    }
}

# PyTorch Lite specific - prevent obfuscation of critical classes
-keep class org.pytorch.LiteModuleLoader$LiteNativePeer { *; }
-keep class org.pytorch.NativePeer { *; }

# Keep all classes with @Keep annotation
-keep @interface androidx.annotation.Keep
-keep @androidx.annotation.Keep class *
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}
