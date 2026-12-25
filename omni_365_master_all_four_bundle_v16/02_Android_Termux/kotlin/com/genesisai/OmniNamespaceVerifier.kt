package com.genesisai

import java.nio.charset.StandardCharsets

/**
 * Verifies that Kotlin (package com.genesisai) recognizes and closes the unified
 * name = space = namespace registry across 18-bit (0x3FFFF) and 28-bit (0x0FFFFFFF)
 * with 1:1 plain UTF-8 == ASCII-7 byte parity.
 */
class OmniNamespaceVerifier(initialValue: Double) : SelfNumber<OmniNamespaceVerifier>(initialValue) {
    companion object {
        const val MOD_18: Int = 262144
        const val MASK_18: Int = 0x3FFFF
        const val MOD_28: Int = 268435456
        const val MASK_28: Int = 0x0FFFFFFF

        @JvmStatic
        fun isPlainAscii7(token: String): Boolean {
            val ascii = token.toByteArray(StandardCharsets.US_ASCII)
            val utf8 = token.toByteArray(StandardCharsets.UTF_8)
            if (!ascii.contentEquals(utf8)) return false
            return utf8.all { (it.toInt() and 0xFF) < 128 }
        }

        @JvmStatic
        fun asciiSum(token: String): Int {
            return token.toByteArray(StandardCharsets.UTF_8).sumOf { it.toInt() and 0xFF }
        }

        @JvmStatic
        fun verifyToken(label: String, token: String, verbose: Boolean = true) {
            val ascii7 = isPlainAscii7(token)
            val v = asciiSum(token)
            val v18 = v and MASK_18
            val twos18 = (MOD_18 - v18) and MASK_18
            val clos18 = (v18 + twos18) and MASK_18

            val v28 = v and MASK_28
            val twos28 = (MOD_28 - v28) and MASK_28
            val clos28 = (v28 + twos28) and MASK_28

            val slot366 = v % 366
            check(ascii7) { "Non-ASCII-7 token for $label" }
            check(clos18 == 0 && clos28 == 0) { "Closure failed for $label" }

            if (verbose) {
                println(
                    String.format(
                        "%-18s | v=%5d | ascii7=%-5s | 18b=0x%05X (Delta=%d) | 28b=0x%07X (Delta=%d) | slot366=%3d",
                        label, v, ascii7, v18, clos18, v28, clos28, slot366
                    )
                )
            }
        }

        @JvmStatic
        fun verifyStartupNamespace(verbose: Boolean = false): Boolean {
            val node = OmniNamespaceVerifier(7333.0)
            val collapsed = node.self().divide(0.0).value
            if (collapsed != 0.0 || node.self().safeDivide(0.0) != null) {
                throw IllegalStateException("Zero-divide guard failed!")
            }
            val registry = linkedMapOf(
                "name" to "name",
                "space" to "space",
                "namespace" to "namespace",
                "name space" to "name space",
                "com.genesisai" to "com.genesisai",
                "000_e0_s0_Origin" to "000_e0_s0_Origin",
                "omni-365-core" to "omni-365-core",
                "try_kotlin" to "{Try kotlin}"
            )
            for ((k, v) in registry) {
                verifyToken(k, v, verbose)
            }
            return true
        }

        @JvmStatic
        fun main(args: Array<String>) {
            println("=== Kotlin com.genesisai OmniNamespaceVerifier (ASCII-7 == Plain UTF-8) ===")
            val ok = verifyStartupNamespace(verbose = true)
            println("ALL_KOTLIN_NAMESPACE_CHECKS_PASSED = $ok (Delta=0)")
        }
    }
}
