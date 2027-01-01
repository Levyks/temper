package modules.garage.marks;

import temper.core.Core;

public final class MarksMain {
    private MarksMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("modules.garage.marks.MarksGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.finishProgram();
    }
}
