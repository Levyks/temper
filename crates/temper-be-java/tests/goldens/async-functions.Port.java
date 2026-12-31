package async_functions;

import java.util.concurrent.CompletableFuture;

public interface Port {
    CompletableFuture<Integer> ask(int n);
}
