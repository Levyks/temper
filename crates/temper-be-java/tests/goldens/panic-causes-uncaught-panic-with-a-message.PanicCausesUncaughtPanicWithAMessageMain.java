package panic_causes_uncaught_panic_with_a_message;

import temper.core.Core;

public final class PanicCausesUncaughtPanicWithAMessageMain {
    private PanicCausesUncaughtPanicWithAMessageMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("panic_causes_uncaught_panic_with_a_message.PanicCausesUncaughtPanicWithAMessageGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.finishProgram();
    }
}
