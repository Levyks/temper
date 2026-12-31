package modules;

import java.util.function.Function;

public final class Paired implements Steps, On<Function<String, String>> {
    public final String s;

    public Paired(String s) {
        this.s = s;
    }

    public String apply(Function<String, String> f) {
        return f.apply(this.s);
    }

    public String getS() {
        return this.s;
    }
}
