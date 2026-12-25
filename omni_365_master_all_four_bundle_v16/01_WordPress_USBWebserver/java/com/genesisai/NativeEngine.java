package com.genesisai;

/**
 * Android JNI Bridge wired to verify the unified com.genesisai namespace
 * and plain UTF-8 / ASCII-7 parity on startup before invoking genesis_jni.
 */
public class NativeEngine {
    private static volatile boolean namespaceVerified = false;

    static {
        namespaceVerified = OmniNamespaceVerifier.verifyStartupNamespace();
        System.loadLibrary("genesis_jni");
    }

    public static boolean isNamespaceVerified() {
        return namespaceVerified;
    }

    public static native double runRadialCycle(double[] stateBuffer);
}
