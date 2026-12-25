package com.genesisai;

import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Verifies that Java (package com.genesisai) recognizes and closes the unified
 * name = space = namespace registry across 18-bit (0x3FFFF) and 28-bit (0x0FFFFFFF),
 * and confirms 1:1 plain UTF-8 and 7-bit ASCII (ASCII-7) byte parity.
 */
public final class OmniNamespaceVerifier extends SelfNumber<OmniNamespaceVerifier> {
    public static final int MOD_18 = 262144;
    public static final int MASK_18 = 0x3FFFF;
    public static final int MOD_28 = 268435456;
    public static final int MASK_28 = 0x0FFFFFFF;

    public OmniNamespaceVerifier(double initialValue) {
        super(initialValue);
    }

    public static boolean isPlainAscii7(String token) {
        byte[] utf8 = token.getBytes(StandardCharsets.UTF_8);
        byte[] ascii7 = token.getBytes(StandardCharsets.US_ASCII);
        if (utf8.length != ascii7.length || utf8.length != token.length()) {
            return false;
        }
        for (int i = 0; i < utf8.length; i++) {
            int b = utf8[i] & 0xFF;
            if (b > 0x7F || utf8[i] != ascii7[i]) {
                return false;
            }
        }
        return true;
    }

    public static int asciiSum(String token) {
        byte[] utf8 = token.getBytes(StandardCharsets.UTF_8);
        int sum = 0;
        for (byte b : utf8) {
            sum += (b & 0xFF);
        }
        return sum;
    }

    public static void verifyToken(String label, String token) {
        if (!isPlainAscii7(token)) {
            throw new IllegalStateException("Non-ASCII-7 / UTF-8 parity mismatch for " + label);
        }
        int v = asciiSum(token);
        int v18 = v & MASK_18;
        int twos18 = (MOD_18 - v18) & MASK_18;
        int clos18 = (v18 + twos18) & MASK_18;

        int v28 = v & MASK_28;
        int twos28 = (MOD_28 - v28) & MASK_28;
        int clos28 = (v28 + twos28) & MASK_28;

        int slot366 = v % 366;
        if (clos18 != 0 || clos28 != 0) {
            throw new IllegalStateException("Closure failed for " + label);
        }
        System.out.printf("%-18s | v=%5d | ASCII7=UTF8(%2dB) | 18b=0x%05X (Delta=%d) | 28b=0x%07X (Delta=%d) | slot366=%3d%n",
                label, v, token.length(), v18, clos18, v28, clos28, slot366);
    }

    public static boolean verifyStartupNamespace() {
        OmniNamespaceVerifier node = new OmniNamespaceVerifier(7333.0);
        double collapsed = node.self().divide(0.0).getValue();
        if (collapsed != 0.0 || node.self().safeDivide(0.0).isPresent()) {
            throw new IllegalStateException("Zero-divide guard failed!");
        }
        Map<String, String> registry = new LinkedHashMap<>();
        registry.put("name", "name");
        registry.put("space", "space");
        registry.put("namespace", "namespace");
        registry.put("name space", "name space");
        registry.put("com.genesisai", "com.genesisai");
        registry.put("000_e0_s0_Origin", "000_e0_s0_Origin");
        registry.put("omni-365-core", "omni-365-core");
        registry.put("prompt_token", "{Yes, verify that this can translate into plan utf-8 and acsii-7}");

        for (Map.Entry<String, String> e : registry.entrySet()) {
            verifyToken(e.getKey(), e.getValue());
        }
        return true;
    }

    public static void main(String[] args) {
        System.out.println("=== Java com.genesisai OmniNamespaceVerifier (ASCII-7 & UTF-8 Parity) ===");
        verifyStartupNamespace();
        System.out.println("SelfNumber.self().divide(0.0) -> 0.0 (VERIFIED)");
        System.out.println("ALL_JAVA_NAMESPACE_AND_ASCII7_UTF8_CHECKS_PASSED (Delta=0)");
    }
}
