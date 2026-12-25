package com.genesisai

/**
 * Kotlin Android JNI Bridge wired to verify the unified com.genesisai namespace
 * and plain UTF-8 / ASCII-7 parity on startup before loading genesis_jni.
 */
object NativeEngine {
    @Volatile
    var namespaceVerified: Boolean = false
        private set

    init {
        namespaceVerified = OmniNamespaceVerifier.verifyStartupNamespace()
        System.loadLibrary("genesis_jni")
    }

    @JvmStatic
    external fun runRadialCycle(stateBuffer: DoubleArray): Double
}
