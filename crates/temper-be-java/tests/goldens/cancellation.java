package cancellation;

import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.logging.Logger;
import temper.core.BrokenPromise;
import temper.core.Core;
import temper.core.Core.Console;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;
import temper.core.Generator.ValueResult;
import temper.core.LateInit;
import temper.core.Nullable;
import temper.std.cancellation.CancelCallback;
import temper.std.cancellation.CancelRegistration;
import temper.std.cancellation.CancelSource;
import temper.std.cancellation.CancelToken;
import temper.std.cancellation.Cancelled;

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
        } catch (Cancelled e) {
            return "stops: " + Core.errorMessage(e);
        }
    }

    static CompletableFuture<Integer> lost() {
        CompletableFuture<Integer> done = new CompletableFuture<>();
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
                        try {
                            throw new PortLost(3);
                        } catch (PortLost e) {
                            Core.breakWith(done, e);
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

    static CompletableFuture<String> why(CompletableFuture<Integer> p) {
        CompletableFuture<String> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class ValueCell {
                @LateInit String value;
            }
            final ValueCell value = new ValueCell();
            value.value = "";
            class CauseCell {
                @Nullable RuntimeException value;
            }
            final CauseCell cause = new CauseCell();
            cause.value = null;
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
                            awaited.value = p;
                            caseIndex.value = 3;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            cause.value = Core.errorCause(e.value);
                            value.value = cause.value != null && cause.value instanceof Cancelled ? "was cancelled" : cause.value != null && cause.value instanceof PortLost ? "lost port " + ((PortLost) cause.value).port : "no reason";
                            caseIndex.value = 2;
                            break;
                        case 2:
                            done.complete(value.value);
                            return DoneResult.get();
                        case 3:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                value.value = "gave " + t.value;
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = 2;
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
            class T4Cell {
                @LateInit String value;
            }
            final T4Cell t4 = new T4Cell();
            t4.value = "";
            class Awaited4Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited4Cell awaited4 = new Awaited4Cell();
            class T5Cell {
                @LateInit String value;
            }
            final T5Cell t5 = new T5Cell();
            t5.value = "";
            class Awaited5Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited5Cell awaited5 = new Awaited5Cell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            awaited.value = temper.std.cancellation.CancellationGlobal.cancellable(quick, other.getToken());
                            caseIndex.value = 3;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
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
                            } catch (BrokenPromise ignored) {
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = 2;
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
                            awaited2.value = temper.std.cancellation.CancellationGlobal.cancellable(stuck, token);
                            caseIndex.value = 7;
                            Core.awakeUpon(awaited2.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 7:
                            try {
                                t2.value = Core.getPromiseResult(awaited2.value);
                            } catch (BrokenPromise ignored2) {
                                caseIndex.value = 4;
                                continue;
                            }
                            caseIndex.value = 5;
                            break;
                        case 8:
                            t3.value = -1;
                            caseIndex.value = 9;
                            break;
                        case 9:
                            console.log("slow " + t3.value);
                            caseIndex.value = 14;
                            break;
                        case 10:
                            awaited3.value = temper.std.cancellation.CancellationGlobal.cancellable(slow, token);
                            caseIndex.value = 11;
                            Core.awakeUpon(awaited3.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 11:
                            try {
                                t3.value = Core.getPromiseResult(awaited3.value);
                            } catch (BrokenPromise ignored3) {
                                caseIndex.value = 8;
                                continue;
                            }
                            caseIndex.value = 9;
                            break;
                        case 12:
                            t4.value = "?";
                            caseIndex.value = 13;
                            break;
                        case 13:
                            console.log(t4.value);
                            caseIndex.value = 18;
                            break;
                        case 14:
                            awaited4.value = why(temper.std.cancellation.CancellationGlobal.cancellable(slow, token));
                            caseIndex.value = 15;
                            Core.awakeUpon(awaited4.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 15:
                            try {
                                t4.value = Core.getPromiseResult(awaited4.value);
                            } catch (BrokenPromise ignored4) {
                                caseIndex.value = 12;
                                continue;
                            }
                            caseIndex.value = 13;
                            break;
                        case 16:
                            t5.value = "?";
                            caseIndex.value = 17;
                            break;
                        case 17:
                            console.log(t5.value);
                            return DoneResult.get();
                        case 18:
                            awaited5.value = why(temper.std.cancellation.CancellationGlobal.cancellable(lost(), other.getToken()));
                            caseIndex.value = 19;
                            Core.awakeUpon(awaited5.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 19:
                            try {
                                t5.value = Core.getPromiseResult(awaited5.value);
                            } catch (BrokenPromise ignored5) {
                                caseIndex.value = 16;
                                continue;
                            }
                            caseIndex.value = 17;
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
                            awaited.value = quick;
                            caseIndex.value = 4;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 4:
                            try {
                                got.value = Core.getPromiseResult(awaited.value);
                            } catch (BrokenPromise ignored6) {
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = 2;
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
