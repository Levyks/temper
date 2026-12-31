package cancellation;

import temper.core.Core;

public final class CancellationMain {
    private CancellationMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("temper.std.cancellation.CancellationGlobal");
            Class.forName("cancellation.CancellationGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.finishProgram();
    }
}
