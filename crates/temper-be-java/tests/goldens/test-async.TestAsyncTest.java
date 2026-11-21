package test_async;

import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import temper.core.Core;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;
import temper.core.Generator.ValueResult;
import temper.core.LateInit;
import temper.std.testing.Test;

public final class TestAsyncTest {
    @org.junit.jupiter.api.Test
    public void anAsyncBlock() {
        Test test = new Test();
        try {
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
                Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            test.assert_(1 + 1 == 2, () -> "not shown");
                            return DoneResult.get();
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } finally {
            Core.finishAsyncWork();
            test.softFailToHard();
        }
    }

    @org.junit.jupiter.api.Test
    public void aLaterTurn() {
        Test test = new Test();
        try {
            CompletableFuture<Integer> pb = new CompletableFuture<>();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
                class NCell {
                    int value;
                }
                final NCell n = new NCell();
                n.value = 0;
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
                                    awaited.value = pb;
                                    caseIndex.value = 3;
                                    Core.awakeUpon(awaited.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 1:
                                n.value = -1;
                                caseIndex.value = 2;
                                break;
                            case 2:
                                test.assert_(n.value == 1, () -> "later turn got " + n.value);
                                return DoneResult.get();
                            case 3:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
                                    caseIndex.value = 2;
                                } catch (RuntimeException ignored2) {
                                    caseIndex.value = 1;
                                }
                                break;
                            default:
                                return DoneResult.get();
                        }
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
            Supplier<Generator<Optional<? super Object>>> fn3 = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
                Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            pb.complete(1);
                            return DoneResult.get();
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn3);
        } finally {
            Core.finishAsyncWork();
            test.softFailToHard();
        }
    }
}
