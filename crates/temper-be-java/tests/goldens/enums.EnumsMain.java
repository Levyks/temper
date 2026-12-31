package enums;

import temper.core.Core;

public final class EnumsMain {
    private EnumsMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("enums.link.LinkGlobal");
            Class.forName("enums.EnumsGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.waitUntilTasksComplete();
    }
}
