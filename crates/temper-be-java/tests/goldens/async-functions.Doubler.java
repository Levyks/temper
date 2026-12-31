package async_functions;

import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import temper.core.Core;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;

public final class Doubler implements Port {
    public int calls;

    public Doubler() {
        this.calls = 0;
    }

    public CompletableFuture<Integer> ask(int n) {
        CompletableFuture<Integer> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class ValueCell {
                int value;
            }
            final ValueCell value = new ValueCell();
            value.value = 0;
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                int caseIndexLocal = caseIndex.value;
                caseIndex.value = -1;
                switch (caseIndexLocal) {
                    case 0:
                        try {
                            this.calls = this.calls + 1;
                            if (n < 0) {
                                throw Core.bubble();
                            }
                            value.value = n * 2;
                            done.complete(value.value);
                        } catch (RuntimeException ignored) {
                            done.completeExceptionally(Core.bubble());
                        }
                        return DoneResult.get();
                    default:
                        return DoneResult.get();
                }
            };
            return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
        };
        Core.runAsync(fn);
        return done;
    }

    public int getCalls() {
        return this.calls;
    }

    public void setCalls(int newCalls) {
        this.calls = newCalls;
    }
}
