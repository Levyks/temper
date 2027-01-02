package async_functions;

import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import temper.core.BrokenPromise;
import temper.core.Core;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;
import temper.core.Generator.ValueResult;
import temper.core.LateInit;

public final class Gauge {
    public int level;

    public Gauge(int level) {
        this.level = level;
    }

    public CompletableFuture<Integer> fill(Port port, int n) {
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
            class ECell {
                @LateInit BrokenPromise value;
            }
            final ECell e = new ECell();
            class TCell {
                int value;
            }
            final TCell t = new TCell();
            t.value = 0;
            class AwaitedCell {
                @LateInit CompletableFuture<Integer> value;
            }
            final AwaitedCell awaited = new AwaitedCell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            awaited.value = port.ask(n);
                            caseIndex.value = 2;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                this.level = t.value;
                                value.value = this.level;
                                done.complete(value.value);
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = -1;
                            break;
                        default:
                            return DoneResult.get();
                    }
                }
            };
            return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
        };
        Core.runAsync(fn);
        return done;
    }

    public int getLevel() {
        return this.level;
    }

    public void setLevel(int newLevel) {
        this.level = newLevel;
    }
}
