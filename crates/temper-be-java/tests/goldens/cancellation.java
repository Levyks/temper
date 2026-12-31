package cancellation;

import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.logging.Logger;
import temper.core.Core;
import temper.core.Core.Console;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;
import temper.core.Generator.ValueResult;
import temper.core.LateInit;
import temper.std.cancellation.CancelCallback;
import temper.std.cancellation.CancelRegistration;
import temper.std.cancellation.CancelSource;
import temper.std.cancellation.CancelToken;

public final class CancellationGlobal {
    private CancellationGlobal() {}

    static final Console console;
    static final CancelSource source;
    static final CancelToken token;
    static final CompletableFuture<Integer> quick;
    static final CompletableFuture<Integer> slow;
    static final CompletableFuture<Integer> stuck;
    static final CancelSource other;

    static String checked(CancelToken token) {
        try {
            token.check();
            return "goes on";
        } catch (RuntimeException ignored) {
            return "stops";
        }
    }

    static {
        console = Core.getConsole(Logger.getLogger("cancellation"));
        source = new CancelSource();
        token = source.getToken();
        console.log("cancelled " + token.isCancelled());
        token.onCancel(() -> console.log("one"));
        CancelRegistration gone = token.onCancel(() -> console.log("not shown"));
        CancelCallback fn3 = () -> {
            console.log("three " + token.isCancelled());
            token.onCancel(() -> console.log("nested, at once"));
        };
        token.onCancel(fn3);
        gone.remove();
        gone.remove();
        console.log(checked(token));
        quick = new CompletableFuture<>();
        slow = new CompletableFuture<>();
        stuck = new CompletableFuture<>();
        other = new CancelSource();
        Supplier<Generator<Optional<? super Object>>> fn4 = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class TCell {
                int value;
            }
            final TCell t = new TCell();
            t.value = 0;
            class AwaitedCell {
                @LateInit CompletableFuture<Integer> value;
            }
            final AwaitedCell awaited = new AwaitedCell();
            class T2Cell {
                int value;
            }
            final T2Cell t2 = new T2Cell();
            t2.value = 0;
            class Awaited2Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited2Cell awaited2 = new Awaited2Cell();
            class T3Cell {
                int value;
            }
            final T3Cell t3 = new T3Cell();
            t3.value = 0;
            class Awaited3Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited3Cell awaited3 = new Awaited3Cell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            try {
                                awaited.value = temper.std.cancellation.CancellationGlobal.cancellable(quick, other.getToken());
                                caseIndex.value = 3;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 1:
                            t.value = -1;
                            caseIndex.value = 2;
                            break;
                        case 2:
                            console.log("quick " + t.value);
                            caseIndex.value = 6;
                            break;
                        case 3:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                caseIndex.value = 2;
                            } catch (RuntimeException ignored2) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 4:
                            t2.value = -1;
                            caseIndex.value = 5;
                            break;
                        case 5:
                            console.log("stuck " + t2.value);
                            caseIndex.value = 10;
                            break;
                        case 6:
                            try {
                                awaited2.value = temper.std.cancellation.CancellationGlobal.cancellable(stuck, token);
                                caseIndex.value = 7;
                                Core.awakeUpon(awaited2.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored3) {
                                caseIndex.value = 4;
                            }
                            break;
                        case 7:
                            try {
                                t2.value = Core.getPromiseResult(awaited2.value);
                                caseIndex.value = 5;
                            } catch (RuntimeException ignored4) {
                                caseIndex.value = 4;
                            }
                            break;
                        case 8:
                            t3.value = -1;
                            caseIndex.value = 9;
                            break;
                        case 9:
                            console.log("slow " + t3.value);
                            return DoneResult.get();
                        case 10:
                            try {
                                awaited3.value = temper.std.cancellation.CancellationGlobal.cancellable(slow, token);
                                caseIndex.value = 11;
                                Core.awakeUpon(awaited3.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored5) {
                                caseIndex.value = 8;
                            }
                            break;
                        case 11:
                            try {
                                t3.value = Core.getPromiseResult(awaited3.value);
                                caseIndex.value = 9;
                            } catch (RuntimeException ignored6) {
                                caseIndex.value = 8;
                            }
                            break;
                        default:
                            return DoneResult.get();
                    }
                }
            };
            return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
        };
        Core.runAsync(fn4);
        Supplier<Generator<Optional<? super Object>>> fn5 = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class GotCell {
                int value;
            }
            final GotCell got = new GotCell();
            got.value = 0;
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
                            quick.complete(1);
                            caseIndex.value = 3;
                            break;
                        case 1:
                            got.value = 0;
                            caseIndex.value = 2;
                            break;
                        case 2:
                            console.log("got " + got.value);
                            source.cancel();
                            source.cancel();
                            console.log(checked(token));
                            token.onCancel(() -> console.log("late, at once"));
                            slow.complete(9);
                            stuck.complete(9);
                            return DoneResult.get();
                        case 3:
                            try {
                                awaited.value = quick;
                                caseIndex.value = 4;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored7) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 4:
                            try {
                                got.value = Core.getPromiseResult(awaited.value);
                                caseIndex.value = 2;
                            } catch (RuntimeException ignored8) {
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
        Core.runAsync(fn5);
    }
}
