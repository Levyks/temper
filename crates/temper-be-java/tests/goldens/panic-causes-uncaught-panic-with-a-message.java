package panic_causes_uncaught_panic_with_a_message;

import java.util.logging.Logger;
import temper.core.Core;
import temper.core.Core.Console;

public final class PanicCausesUncaughtPanicWithAMessageGlobal {
    private PanicCausesUncaughtPanicWithAMessageGlobal() {}

    static int positive(int n) throws NotPositive {
        if (n <= 0) {
            throw new NotPositive(n);
        }
        return n;
    }

    static int stop(String why) {
        throw new AssertionError("stopped: " + why);
    }

    static {
        Console console = Core.getConsole(Logger.getLogger("panic_causes_uncaught_panic_with_a_message"));
        console.log("before");
        int t;
        try {
            t = positive(3);
        } catch (NotPositive ignored) {
            t = 0;
        }
        console.log("after " + stop(t + " reasons"));
    }
}
