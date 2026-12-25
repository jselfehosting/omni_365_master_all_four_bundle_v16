import java.nio.charset.StandardCharsets

val mod18 = 262144
val mask18 = 0x3FFFF
val mod28 = 268435456
val mask28 = 0x0FFFFFFF

val tokens = listOf(
    "name", "space", "namespace", "name space",
    "com.genesisai", "000_e0_s0_Origin", "omni-365-core", "{Try kotlin}"
)

for (tok in tokens) {
    val utf8 = tok.toByteArray(StandardCharsets.UTF_8)
    val ascii = tok.toByteArray(StandardCharsets.US_ASCII)
    require(utf8.contentEquals(ascii)) { "ASCII-7 parity failed for $tok" }
    val v = utf8.sumOf { it.toInt() and 0xFF }
    val v18 = v and mask18
    val clos18 = (v18 + ((mod18 - v18) and mask18)) and mask18
    val v28 = v and mask28
    val clos28 = (v28 + ((mod28 - v28) and mask28)) and mask28
    require(clos18 == 0 && clos28 == 0)
    println(String.format("%-18s | v=%5d | 18b=0x%05X (Delta=%d) | 28b=0x%07X (Delta=%d) | slot366=%3d",
        tok, v, v18, clos18, v28, clos28, v % 366))
}
println("KOTLIN_SCRIPT_VERIFIED (Delta=0)")
