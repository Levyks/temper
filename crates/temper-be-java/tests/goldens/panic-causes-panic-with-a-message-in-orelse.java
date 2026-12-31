package panic_causes_panic_with_a_message_in_orelse;

import java.util.logging.Logger;
import temper.core.Core;
import temper.core.Core.Console;

public final class PanicCausesPanicWithAMessageInOrelseGlobal {
    private PanicCausesPanicWithAMessageInOrelseGlobal() {}

    static int positive(int n) throws NotPositive {
        if (n <= 0) {
            throw new NotPositive(n);
        }
        return n;
    }

    static int checked(int n) {
        try {
            return positive(n);
        } catch (NotPositive failure) {
            throw new AssertionError("bad count " + n, failure);
        }
    }

    static {
        Console console = Core.getConsole(Logger.getLogger("panic_causes_panic_with_a_message_in_orelse"));
        console.log("before");
        console.log("after " + checked(-4));
    }
}
