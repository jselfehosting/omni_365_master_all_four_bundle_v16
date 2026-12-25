package com.genesisai

/**
 * Curiously Recurring Generic Pattern (CRGP) BaseNode for a.self() recognition in Kotlin.
 */
abstract class BaseNode<T : BaseNode<T>> {
    @Suppress("UNCHECKED_CAST")
    fun self(): T = this as T

    fun doSomething(): T = self()
}
