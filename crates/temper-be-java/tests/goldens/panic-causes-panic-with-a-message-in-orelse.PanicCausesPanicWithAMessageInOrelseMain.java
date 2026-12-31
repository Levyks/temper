package panic_causes_panic_with_a_message_in_orelse;

import temper.core.Core;

public final class PanicCausesPanicWithAMessageInOrelseMain {
    private PanicCausesPanicWithAMessageInOrelseMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("panic_causes_panic_with_a_message_in_orelse.PanicCausesPanicWithAMessageInOrelseGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.finishProgram();
    }
}
