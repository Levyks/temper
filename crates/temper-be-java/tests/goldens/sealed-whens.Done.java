package sealed_whens;

import temper.core.Nullable;

final class Done<T extends @Nullable Object> implements Outcome<T> {
    public final T value;

    public Done(T value) {
        this.value = value;
    }

    public T getValue() {
        return this.value;
    }
}
