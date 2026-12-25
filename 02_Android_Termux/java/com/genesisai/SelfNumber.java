package com.genesisai;

import java.util.Optional;

/**
 * SelfNumber<T>: Fluent self-referential numeric state with zero-divide collapse.
 */
public class SelfNumber<T extends SelfNumber<T>> extends BaseNode<T> {
    private double value;

    public SelfNumber(double value) {
        this.value = value;
    }

    public T divide(double divisor) {
        if (divisor == 0.0) {
            this.value = 0.0;
        } else {
            this.value /= divisor;
        }
        return self();
    }

    public Optional<T> safeDivide(double divisor) {
        if (divisor == 0.0) {
            return Optional.empty();
        }
        this.value /= divisor;
        return Optional.of(self());
    }

    public double getValue() {
        return value;
    }
}
