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
import temper.core.Nullable;

public final class Checker {
    private final Port port;
    public @Nullable Integer limit;

    public Checker(Port port) {
        this.port = port;
        this.limit = 50;
    }

    public boolean within(int n) {
        if (n >= 0) {
            @Nullable Integer subject = this.limit;
            return (subject == null ? 0 : subject) != n;
        } else {
            return false;
        }
    }

    public CompletableFuture<Integer> check(int n) {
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
            class MCell {
                int value;
            }
            final MCell m = new MCell();
            m.value = 0;
            class GotCell {
                int value;
            }
            final GotCell got = new GotCell();
            got.value = 0;
            class E2Cell {
                @LateInit AskException value;
            }
            final E2Cell e2 = new E2Cell();
            class ECell {
                @LateInit BrokenPromise value;
            }
            final ECell e = new ECell();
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
                            try {
                                m.value = AsyncFunctionsGlobal.any(n);
                                if (!this.within(m.value)) {
                                    throw new Negative(0);
                                }
                            } catch (AskException failure) {
                                e2.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = 4;
                            break;
                        case 1:
                            Core.breakWith(done, e2.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                throw Core.withCause(new Negative(-1), e.value);
                            } catch (Negative failure) {
                                e2.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                        case 3:
                            value.value = got.value;
                            done.complete(value.value);
                            caseIndex.value = -1;
                            break;
                        case 4:
                            awaited.value = this.port.ask(m.value);
                            caseIndex.value = 5;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 5:
                            try {
                                got.value = Core.getPromiseResult(awaited.value);
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 2;
                                continue;
                            }
                            caseIndex.value = 3;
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

    public @Nullable Integer getLimit() {
        return this.limit;
    }

    public void setLimit(@Nullable Integer newLimit) {
        this.limit = newLimit;
    }
}
