package com.genesisai;

/**
 * Curiously Recurring Generic Pattern (CRGP) BaseNode for a.self() recognition.
 */
public abstract class BaseNode<T extends BaseNode<T>> {
    @SuppressWarnings("unchecked")
    public T self() {
        return (T) this;
    }

    public T doSomething() {
        return self();
    }
}
