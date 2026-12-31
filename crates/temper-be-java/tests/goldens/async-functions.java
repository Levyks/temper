package async_functions;

import java.util.List;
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

public final class AsyncFunctionsGlobal {
    private AsyncFunctionsGlobal() {}

    static final Console console;
    static final Doubler doubler;

    public static CompletableFuture<Integer> askTwice(Port port, int n) {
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
            class FirstCell {
                int value;
            }
            final FirstCell first = new FirstCell();
            first.value = 0;
            class ECell {
                @LateInit BrokenPromise value;
            }
            final ECell e = new ECell();
            class AwaitedCell {
                @LateInit CompletableFuture<Integer> value;
            }
            final AwaitedCell awaited = new AwaitedCell();
            class Awaited2Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited2Cell awaited2 = new Awaited2Cell();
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
                                first.value = Core.getPromiseResult(awaited.value);
                                awaited2.value = port.ask(first.value);
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            caseIndex.value = 3;
                            Core.awakeUpon(awaited2.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 3:
                            try {
                                value.value = Core.getPromiseResult(awaited2.value);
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

    static CompletableFuture<String> describe(Port port, int n) {
        CompletableFuture<String> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class RCell {
                int value;
            }
            final RCell r = new RCell();
            r.value = 0;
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
                            if (n == 0) {
                                done.complete("zero");
                                return DoneResult.get();
                            }
                            caseIndex.value = 3;
                            break;
                        case 1:
                            r.value = -1;
                            caseIndex.value = 2;
                            break;
                        case 2:
                            if (r.value < 0) {
                                done.complete("failed");
                                return DoneResult.get();
                            } else {
                                done.complete("got " + r.value);
                                return DoneResult.get();
                            }
                        case 3:
                            awaited.value = port.ask(n);
                            caseIndex.value = 4;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 4:
                            try {
                                r.value = Core.getPromiseResult(awaited.value);
                            } catch (BrokenPromise ignored) {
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

    static CompletableFuture<Integer> read(Source source, Port port) {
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
                            if (source instanceof Asked) {
                                caseIndex.value = 2;
                            } else {
                                caseIndex.value = 4;
                            }
                            break;
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            awaited.value = port.ask(((Asked) source).n);
                            caseIndex.value = 5;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 3:
                            done.complete(value.value);
                            caseIndex.value = -1;
                            break;
                        case 4:
                            value.value = source instanceof Fixed ? ((Fixed) source).n : Core.throwAssertionError("panic");
                            caseIndex.value = 3;
                            break;
                        case 5:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                done.complete(t.value);
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            return DoneResult.get();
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

    static CompletableFuture<Integer> total(Port port) {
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
            class SumCell {
                int value;
            }
            final SumCell sum = new SumCell();
            sum.value = 0;
            class ICell {
                int value;
            }
            final ICell i = new ICell();
            i.value = 0;
            class OneCell {
                int value;
            }
            final OneCell one = new OneCell();
            one.value = 0;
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
                            sum.value = 0;
                            i.value = 0;
                            caseIndex.value = 2;
                            break;
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            if (i.value < 4) {
                                caseIndex.value = 3;
                            } else {
                                caseIndex.value = 4;
                            }
                            break;
                        case 3:
                            if (i.value == 2) {
                                caseIndex.value = 5;
                            } else {
                                caseIndex.value = 6;
                            }
                            break;
                        case 4:
                            value.value = sum.value;
                            done.complete(value.value);
                            caseIndex.value = -1;
                            break;
                        case 5:
                            i.value = i.value + 1;
                            caseIndex.value = 2;
                            break;
                        case 6:
                            awaited.value = port.ask(i.value);
                            caseIndex.value = 7;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 7:
                            try {
                                one.value = Core.getPromiseResult(awaited.value);
                                sum.value = sum.value + one.value;
                                i.value = i.value + 1;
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

    static <T extends @Nullable Object> CompletableFuture<T> later(T x) {
        CompletableFuture<T> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class ValueCell {
                @LateInit T value;
            }
            final ValueCell value = new ValueCell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                int caseIndexLocal = caseIndex.value;
                caseIndex.value = -1;
                switch (caseIndexLocal) {
                    case 0:
                        value.value = x;
                        done.complete(value.value);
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

    static CompletableFuture<Integer> deep(Port port) {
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
                            awaited.value = askTwice(port, -7);
                            caseIndex.value = 2;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                value.value = Core.getPromiseResult(awaited.value);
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

    static int half(int n) throws Negative {
        if (n < 0) {
            throw new Negative(n);
        }
        return n / 2;
    }

    static CompletableFuture<Integer> halved(int n) {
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
                            value.value = half(n);
                            done.complete(value.value);
                        } catch (Negative e) {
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

    static CompletableFuture<Integer> broken() {
        CompletableFuture<Integer> done = new CompletableFuture<>();
        done.completeExceptionally(new BrokenPromise());
        return done;
    }

    static CompletableFuture<Integer> through() {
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
                            awaited.value = broken();
                            caseIndex.value = 2;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                value.value = Core.getPromiseResult(awaited.value);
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

    static String why(BrokenPromise e) {
        @Nullable RuntimeException cause = Core.errorCause(e);
        if (cause != null && cause instanceof Negative) {
            return "negative " + ((Negative) cause).n;
        } else {
            @Nullable String subject = cause == null ? null : Core.errorMessage(cause);
            if (subject == null) {
                return "none";
            } else {
                return subject;
            }
        }
    }

    static CompletableFuture<String> explain(CompletableFuture<Integer> p) {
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
                            value.value = why(e.value);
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

    static CompletableFuture<List<Integer>> search(Port port, int n) {
        CompletableFuture<List<Integer>> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class ICell {
                int value;
            }
            final ICell i = new ICell();
            i.value = 0;
            class GotCell {
                int value;
            }
            final GotCell got = new GotCell();
            got.value = 0;
            class ECell {
                @LateInit RuntimeException value;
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
                            i.value = 1;
                            caseIndex.value = 2;
                            break;
                        case 1:
                            Core.breakWith(done, e.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            if (i.value < 3) {
                                caseIndex.value = 3;
                            } else {
                                caseIndex.value = 4;
                            }
                            break;
                        case 3:
                            awaited.value = port.ask(i.value);
                            caseIndex.value = 5;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 4:
                            try {
                                throw new Negative(-n);
                            } catch (Negative failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                        case 5:
                            try {
                                got.value = Core.getPromiseResult(awaited.value);
                                if (got.value == n) {
                                    caseIndex.value = 6;
                                } else {
                                    caseIndex.value = 7;
                                }
                            } catch (BrokenPromise failure) {
                                e.value = failure;
                                caseIndex.value = 1;
                                continue;
                            }
                            break;
                        case 6:
                            done.complete(List.<Integer>of(i.value));
                            return DoneResult.get();
                        case 7:
                            i.value = i.value + 1;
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

    static List<Integer> sure(int n) throws Negative {
        if (n > 0) {
            return List.<Integer>of(n);
        }
        throw new Negative(n);
    }

    static CompletableFuture<Integer> found(Port port, int n) {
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
                @LateInit List<Integer> value;
            }
            final TCell t = new TCell();
            class AwaitedCell {
                @LateInit CompletableFuture<List<Integer>> value;
            }
            final AwaitedCell awaited = new AwaitedCell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            awaited.value = search(port, n);
                            caseIndex.value = 3;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            cause.value = Core.errorCause(e.value);
                            value.value = cause.value != null && cause.value instanceof Negative ? ((Negative) cause.value).n : 0;
                            caseIndex.value = 2;
                            break;
                        case 2:
                            done.complete(value.value);
                            return DoneResult.get();
                        case 3:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                value.value = t.value.size();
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
        console = Core.getConsole(Logger.getLogger("async_functions"));
        doubler = new Doubler();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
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
                @LateInit String value;
            }
            final T3Cell t3 = new T3Cell();
            t3.value = "";
            class Awaited3Cell {
                @LateInit CompletableFuture<String> value;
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
            class T6Cell {
                int value;
            }
            final T6Cell t6 = new T6Cell();
            t6.value = 0;
            class Awaited6Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited6Cell awaited6 = new Awaited6Cell();
            class T7Cell {
                int value;
            }
            final T7Cell t7 = new T7Cell();
            t7.value = 0;
            class Awaited7Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited7Cell awaited7 = new Awaited7Cell();
            class T8Cell {
                int value;
            }
            final T8Cell t8 = new T8Cell();
            t8.value = 0;
            class Awaited8Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited8Cell awaited8 = new Awaited8Cell();
            class T9Cell {
                @LateInit String value;
            }
            final T9Cell t9 = new T9Cell();
            t9.value = "";
            class Awaited9Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited9Cell awaited9 = new Awaited9Cell();
            class T10Cell {
                @LateInit String value;
            }
            final T10Cell t10 = new T10Cell();
            t10.value = "";
            class Awaited10Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited10Cell awaited10 = new Awaited10Cell();
            class T11Cell {
                @LateInit String value;
            }
            final T11Cell t11 = new T11Cell();
            t11.value = "";
            class Awaited11Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited11Cell awaited11 = new Awaited11Cell();
            class T12Cell {
                @LateInit String value;
            }
            final T12Cell t12 = new T12Cell();
            t12.value = "";
            class Awaited12Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited12Cell awaited12 = new Awaited12Cell();
            class T13Cell {
                @LateInit String value;
            }
            final T13Cell t13 = new T13Cell();
            t13.value = "";
            class Awaited13Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited13Cell awaited13 = new Awaited13Cell();
            class T14Cell {
                @LateInit String value;
            }
            final T14Cell t14 = new T14Cell();
            t14.value = "";
            class Awaited14Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited14Cell awaited14 = new Awaited14Cell();
            class T15Cell {
                int value;
            }
            final T15Cell t15 = new T15Cell();
            t15.value = 0;
            class Awaited15Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited15Cell awaited15 = new Awaited15Cell();
            class T16Cell {
                int value;
            }
            final T16Cell t16 = new T16Cell();
            t16.value = 0;
            class Awaited16Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited16Cell awaited16 = new Awaited16Cell();
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            awaited.value = askTwice(doubler, 3);
                            caseIndex.value = 3;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            t.value = -1;
                            caseIndex.value = 2;
                            break;
                        case 2:
                            console.log("twice " + t.value);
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
                            console.log("fails " + t2.value);
                            caseIndex.value = 10;
                            break;
                        case 6:
                            awaited2.value = askTwice(doubler, -3);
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
                            t3.value = "?";
                            caseIndex.value = 9;
                            break;
                        case 9:
                            console.log(t3.value);
                            caseIndex.value = 14;
                            break;
                        case 10:
                            awaited3.value = describe(doubler, 0);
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
                            awaited4.value = describe(doubler, 1);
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
                            caseIndex.value = 22;
                            break;
                        case 18:
                            awaited5.value = describe(doubler, -1);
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
                        case 20:
                            t6.value = -1;
                            caseIndex.value = 21;
                            break;
                        case 21:
                            console.log("asked " + t6.value);
                            caseIndex.value = 26;
                            break;
                        case 22:
                            awaited6.value = read(new Asked(5), doubler);
                            caseIndex.value = 23;
                            Core.awakeUpon(awaited6.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 23:
                            try {
                                t6.value = Core.getPromiseResult(awaited6.value);
                            } catch (BrokenPromise ignored6) {
                                caseIndex.value = 20;
                                continue;
                            }
                            caseIndex.value = 21;
                            break;
                        case 24:
                            t7.value = -1;
                            caseIndex.value = 25;
                            break;
                        case 25:
                            console.log("fixed " + t7.value);
                            caseIndex.value = 30;
                            break;
                        case 26:
                            awaited7.value = read(new Fixed(5), doubler);
                            caseIndex.value = 27;
                            Core.awakeUpon(awaited7.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 27:
                            try {
                                t7.value = Core.getPromiseResult(awaited7.value);
                            } catch (BrokenPromise ignored7) {
                                caseIndex.value = 24;
                                continue;
                            }
                            caseIndex.value = 25;
                            break;
                        case 28:
                            t8.value = -1;
                            caseIndex.value = 29;
                            break;
                        case 29:
                            console.log("total " + t8.value);
                            caseIndex.value = 34;
                            break;
                        case 30:
                            awaited8.value = total(doubler);
                            caseIndex.value = 31;
                            Core.awakeUpon(awaited8.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 31:
                            try {
                                t8.value = Core.getPromiseResult(awaited8.value);
                            } catch (BrokenPromise ignored8) {
                                caseIndex.value = 28;
                                continue;
                            }
                            caseIndex.value = 29;
                            break;
                        case 32:
                            t9.value = "?";
                            caseIndex.value = 33;
                            break;
                        case 33:
                            console.log(t9.value);
                            console.log("calls " + doubler.calls);
                            caseIndex.value = 38;
                            break;
                        case 34:
                            awaited9.value = later("later");
                            caseIndex.value = 35;
                            Core.awakeUpon(awaited9.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 35:
                            try {
                                t9.value = Core.getPromiseResult(awaited9.value);
                            } catch (BrokenPromise ignored9) {
                                caseIndex.value = 32;
                                continue;
                            }
                            caseIndex.value = 33;
                            break;
                        case 36:
                            t10.value = "?";
                            caseIndex.value = 37;
                            break;
                        case 37:
                            console.log(t10.value);
                            caseIndex.value = 42;
                            break;
                        case 38:
                            awaited10.value = explain(doubler.ask(4));
                            caseIndex.value = 39;
                            Core.awakeUpon(awaited10.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 39:
                            try {
                                t10.value = Core.getPromiseResult(awaited10.value);
                            } catch (BrokenPromise ignored10) {
                                caseIndex.value = 36;
                                continue;
                            }
                            caseIndex.value = 37;
                            break;
                        case 40:
                            t11.value = "?";
                            caseIndex.value = 41;
                            break;
                        case 41:
                            console.log(t11.value);
                            caseIndex.value = 46;
                            break;
                        case 42:
                            awaited11.value = explain(deep(doubler));
                            caseIndex.value = 43;
                            Core.awakeUpon(awaited11.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 43:
                            try {
                                t11.value = Core.getPromiseResult(awaited11.value);
                            } catch (BrokenPromise ignored11) {
                                caseIndex.value = 40;
                                continue;
                            }
                            caseIndex.value = 41;
                            break;
                        case 44:
                            t12.value = "?";
                            caseIndex.value = 45;
                            break;
                        case 45:
                            console.log(t12.value);
                            caseIndex.value = 50;
                            break;
                        case 46:
                            awaited12.value = explain(halved(-5));
                            caseIndex.value = 47;
                            Core.awakeUpon(awaited12.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 47:
                            try {
                                t12.value = Core.getPromiseResult(awaited12.value);
                            } catch (BrokenPromise ignored12) {
                                caseIndex.value = 44;
                                continue;
                            }
                            caseIndex.value = 45;
                            break;
                        case 48:
                            t13.value = "?";
                            caseIndex.value = 49;
                            break;
                        case 49:
                            console.log(t13.value);
                            caseIndex.value = 54;
                            break;
                        case 50:
                            awaited13.value = explain(broken());
                            caseIndex.value = 51;
                            Core.awakeUpon(awaited13.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 51:
                            try {
                                t13.value = Core.getPromiseResult(awaited13.value);
                            } catch (BrokenPromise ignored13) {
                                caseIndex.value = 48;
                                continue;
                            }
                            caseIndex.value = 49;
                            break;
                        case 52:
                            t14.value = "?";
                            caseIndex.value = 53;
                            break;
                        case 53:
                            console.log(t14.value);
                            caseIndex.value = 58;
                            break;
                        case 54:
                            awaited14.value = explain(through());
                            caseIndex.value = 55;
                            Core.awakeUpon(awaited14.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 55:
                            try {
                                t14.value = Core.getPromiseResult(awaited14.value);
                            } catch (BrokenPromise ignored14) {
                                caseIndex.value = 52;
                                continue;
                            }
                            caseIndex.value = 53;
                            break;
                        case 56:
                            t15.value = 0;
                            caseIndex.value = 57;
                            break;
                        case 57:
                            console.log("found " + t15.value);
                            caseIndex.value = 62;
                            break;
                        case 58:
                            awaited15.value = found(doubler, 4);
                            caseIndex.value = 59;
                            Core.awakeUpon(awaited15.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 59:
                            try {
                                t15.value = Core.getPromiseResult(awaited15.value);
                            } catch (BrokenPromise ignored15) {
                                caseIndex.value = 56;
                                continue;
                            }
                            caseIndex.value = 57;
                            break;
                        case 60:
                            t16.value = 0;
                            caseIndex.value = 61;
                            break;
                        case 61: {
                            console.log("found " + t16.value);
                            List<Integer> t17;
                            try {
                                t17 = sure(2);
                            } catch (Negative ignored16) {
                                t17 = List.<Integer>of();
                            }
                            String t18 = "sure " + t17.size() + " ";
                            List<Integer> t19;
                            try {
                                t19 = sure(-2);
                            } catch (Negative ignored17) {
                                t19 = List.<Integer>of();
                            }
                            console.log(t18 + t19.size());
                            return DoneResult.get();
                        }
                        case 62:
                            awaited16.value = found(doubler, 5);
                            caseIndex.value = 63;
                            Core.awakeUpon(awaited16.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 63:
                            try {
                                t16.value = Core.getPromiseResult(awaited16.value);
                            } catch (BrokenPromise ignored18) {
                                caseIndex.value = 60;
                                continue;
                            }
                            caseIndex.value = 61;
                            break;
                        default:
                            return DoneResult.get();
                    }
                }
            };
            return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
        };
        Core.runAsync(fn);
    }
}
