package async_functions;

import temper.core.Core;

public final class AsyncFunctionsMain {
    private AsyncFunctionsMain() {}

    public static void main(String[] args) throws ClassNotFoundException {
        Core.initSimpleLogging();
        Core.beginTopLevel();
        try {
            Class.forName("async_functions.AsyncFunctionsGlobal");
        } finally {
            Core.endTopLevel();
        }
        Core.waitUntilTasksComplete();
    }
}
