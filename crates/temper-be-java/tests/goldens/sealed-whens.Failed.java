package sealed_whens;

import temper.core.Nullable;

final class Failed<T extends @Nullable Object> implements Outcome<T> {
    public final String why;

    public Failed(String why) {
        this.why = why;
    }

    public String getWhy() {
        return this.why;
    }
}
