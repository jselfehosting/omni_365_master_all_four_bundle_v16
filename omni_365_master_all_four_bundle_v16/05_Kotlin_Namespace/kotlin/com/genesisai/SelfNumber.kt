package com.genesisai

/**
 * SelfNumber<T>: Fluent self-referential numeric state with zero-divide collapse.
 */
open class SelfNumber<T : SelfNumber<T>>(initialValue: Double) : BaseNode<T>() {
    var value: Double = initialValue
        private set

    fun divide(divisor: Double): T {
        value = if (divisor == 0.0) 0.0 else value / divisor
        return self()
    }

    fun safeDivide(divisor: Double): T? {
        if (divisor == 0.0) return null
        value /= divisor
        return self()
    }
}
