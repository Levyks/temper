package layouts;

import temper.core.Core;

public final class LayoutsMain {
    private LayoutsMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("temper.std.binary.BinaryGlobal");
            Class.forName("layouts.LayoutsGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.finishProgram();
    }
}
