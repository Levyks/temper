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
import temper.core.CoreException;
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

    static int half(int n) throws Negative {
        if (n < 0) {
            throw new Negative(n);
        }
        return n / 2;
    }

    static CompletableFuture<String> sorted(Source source, Port port) {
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
            class FirstCell {
                int value;
            }
            final FirstCell first = new FirstCell();
            first.value = 0;
            class NCell {
                int value;
            }
            final NCell n = new NCell();
            n.value = 0;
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
                            awaited.value = port.ask(1);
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
                                if (source instanceof Fixed) {
                                    n.value = ((Fixed) source).n;
                                    if (n.value > first.value) {
                                        done.complete("high");
                                        return DoneResult.get();
                                    }
                                    value.value = "low " + n.value;
                                } else {
                                    value.value = source instanceof Asked ? "half " + half(((Asked) source).n) : Core.throwAssertionError("panic");
                                }
                                done.complete(value.value);
                            } catch (CoreException | AskException failure) {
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

    static int any(int n) throws AskException {
        if (n > 90) {
            throw new Negative(n);
        }
        return n;
    }

    static CompletableFuture<@Nullable Integer> noted(Port port, int n) {
        CompletableFuture<@Nullable Integer> done = new CompletableFuture<>();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class ValueCell {
                @Nullable Integer value;
            }
            final ValueCell value = new ValueCell();
            value.value = null;
            class GotCell {
                @Nullable Integer value;
            }
            final GotCell got = new GotCell();
            got.value = null;
            class E2Cell {
                @LateInit Negative value;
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
                            awaited.value = port.ask(n);
                            caseIndex.value = 4;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 1:
                            Core.breakWith(done, e2.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                console.log("noted");
                                throw Core.withCause(new Negative(-2), e.value);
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

    static int firstOver(int limit) {
        int i = 1;
        while (true) {
            if (i > limit) {
                return i;
            }
            i = i * 2;
        }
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

    static CompletableFuture<String> tried(Port port, int n) {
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
            class GotCell {
                int value;
            }
            final GotCell got = new GotCell();
            got.value = 0;
            class CaughtCell {
                @Nullable BrokenPromise value;
            }
            final CaughtCell caught = new CaughtCell();
            caught.value = null;
            class HeldCell {
                @Nullable Integer value;
            }
            final HeldCell held = new HeldCell();
            held.value = null;
            class ECell {
                @LateInit BrokenPromise value;
            }
            final ECell e = new ECell();
            class PartCell {
                int value;
            }
            final PartCell part = new PartCell();
            part.value = 0;
            class Caught2Cell {
                @Nullable Negative value;
            }
            final Caught2Cell caught2 = new Caught2Cell();
            caught2.value = null;
            class Held2Cell {
                @Nullable Integer value;
            }
            final Held2Cell held2 = new Held2Cell();
            held2.value = null;
            class E2Cell {
                @LateInit Negative value;
            }
            final E2Cell e2 = new E2Cell();
            class MoreCell {
                int value;
            }
            final MoreCell more = new MoreCell();
            more.value = 0;
            class E4Cell {
                @LateInit Negative value;
            }
            final E4Cell e4 = new E4Cell();
            class FailureCell {
                @LateInit BrokenPromise value;
            }
            final FailureCell failure = new FailureCell();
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
                            caught.value = null;
                            held.value = null;
                            caseIndex.value = 4;
                            break;
                        case 1:
                            Core.breakWith(done, e4.value);
                            caseIndex.value = -1;
                            break;
                        case 2:
                            caught.value = Core.requireNonNull(failure.value);
                            caseIndex.value = 3;
                            break;
                        case 3:
                            if (held.value == null) {
                                caseIndex.value = 6;
                            } else {
                                caseIndex.value = 8;
                            }
                            break;
                        case 4:
                            awaited.value = port.ask(n);
                            caseIndex.value = 5;
                            Core.awakeUpon(awaited.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 5:
                            try {
                                held.value = Core.getPromiseResult(awaited.value);
                            } catch (BrokenPromise failure2) {
                                failure.value = failure2;
                                caseIndex.value = 2;
                                continue;
                            }
                            caseIndex.value = 3;
                            break;
                        case 6:
                            e.value = Core.requireNonNull(caught.value);
                            done.complete("no: " + why(e.value));
                            return DoneResult.get();
                        case 7:
                            caught2.value = null;
                            held2.value = null;
                            try {
                                held2.value = half(got.value - 8);
                            } catch (Negative failure2) {
                                caught2.value = failure2;
                            }
                            if (held2.value == null) {
                                caseIndex.value = 9;
                            } else {
                                caseIndex.value = 11;
                            }
                            break;
                        case 8:
                            got.value = Core.requireNonNull(held.value);
                            caseIndex.value = 7;
                            break;
                        case 9:
                            e2.value = Core.requireNonNull(caught2.value);
                            done.complete("low " + e2.value.n);
                            return DoneResult.get();
                        case 10:
                            try {
                                try {
                                    more.value = half(part.value);
                                } catch (Negative e3) {
                                    console.log("less " + e3.n);
                                    throw e3;
                                }
                                if (more.value > 9) {
                                    caseIndex.value = 12;
                                } else {
                                    caseIndex.value = 13;
                                }
                            } catch (Negative failure2) {
                                e4.value = failure2;
                                caseIndex.value = 1;
                                continue;
                            }
                            break;
                        case 11:
                            part.value = Core.requireNonNull(held2.value);
                            caseIndex.value = 10;
                            break;
                        case 12:
                            done.complete("more");
                            return DoneResult.get();
                        case 13:
                            value.value = "gave " + part.value;
                            done.complete(value.value);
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

    static {
        console = Core.getConsole(Logger.getLogger("async_functions"));
        doubler = new Doubler();
        Supplier<Generator<Optional<? super Object>>> fn = () -> {
            class CaseIndexCell {
                int value;
            }
            final CaseIndexCell caseIndex = new CaseIndexCell();
            caseIndex.value = 0;
            class CheckerCell {
                @LateInit Checker value;
            }
            final CheckerCell checker = new CheckerCell();
            class KeptCell {
                @Nullable Integer value;
            }
            final KeptCell kept = new KeptCell();
            kept.value = null;
            class LostCell {
                @Nullable Integer value;
            }
            final LostCell lost = new LostCell();
            lost.value = null;
            class GaugeCell {
                @LateInit Gauge value;
            }
            final GaugeCell gauge = new GaugeCell();
            class FilledCell {
                int value;
            }
            final FilledCell filled = new FilledCell();
            filled.value = 0;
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
            class T17Cell {
                @LateInit String value;
            }
            final T17Cell t17 = new T17Cell();
            t17.value = "";
            class Awaited17Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited17Cell awaited17 = new Awaited17Cell();
            class T18Cell {
                @LateInit String value;
            }
            final T18Cell t18 = new T18Cell();
            t18.value = "";
            class Awaited18Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited18Cell awaited18 = new Awaited18Cell();
            class T19Cell {
                @LateInit String value;
            }
            final T19Cell t19 = new T19Cell();
            t19.value = "";
            class Awaited19Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited19Cell awaited19 = new Awaited19Cell();
            class T20Cell {
                @LateInit String value;
            }
            final T20Cell t20 = new T20Cell();
            t20.value = "";
            class Awaited20Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited20Cell awaited20 = new Awaited20Cell();
            class T21Cell {
                @LateInit String value;
            }
            final T21Cell t21 = new T21Cell();
            t21.value = "";
            class Awaited21Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited21Cell awaited21 = new Awaited21Cell();
            class T22Cell {
                @LateInit String value;
            }
            final T22Cell t22 = new T22Cell();
            t22.value = "";
            class Awaited22Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited22Cell awaited22 = new Awaited22Cell();
            class T23Cell {
                @LateInit String value;
            }
            final T23Cell t23 = new T23Cell();
            t23.value = "";
            class Awaited23Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited23Cell awaited23 = new Awaited23Cell();
            class T24Cell {
                @LateInit String value;
            }
            final T24Cell t24 = new T24Cell();
            t24.value = "";
            class Awaited24Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited24Cell awaited24 = new Awaited24Cell();
            class T25Cell {
                @LateInit String value;
            }
            final T25Cell t25 = new T25Cell();
            t25.value = "";
            class Awaited25Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited25Cell awaited25 = new Awaited25Cell();
            class T26Cell {
                @LateInit String value;
            }
            final T26Cell t26 = new T26Cell();
            t26.value = "";
            class Awaited26Cell {
                @LateInit CompletableFuture<String> value;
            }
            final Awaited26Cell awaited26 = new Awaited26Cell();
            class Awaited27Cell {
                @LateInit CompletableFuture<@Nullable Integer> value;
            }
            final Awaited27Cell awaited27 = new Awaited27Cell();
            class Awaited28Cell {
                @LateInit CompletableFuture<@Nullable Integer> value;
            }
            final Awaited28Cell awaited28 = new Awaited28Cell();
            class Awaited29Cell {
                @LateInit CompletableFuture<Integer> value;
            }
            final Awaited29Cell awaited29 = new Awaited29Cell();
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
                        case 61:
                            console.log("found " + t16.value);
                            caseIndex.value = 66;
                            break;
                        case 62:
                            awaited16.value = found(doubler, 5);
                            caseIndex.value = 63;
                            Core.awakeUpon(awaited16.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 63:
                            try {
                                t16.value = Core.getPromiseResult(awaited16.value);
                            } catch (BrokenPromise ignored16) {
                                caseIndex.value = 60;
                                continue;
                            }
                            caseIndex.value = 61;
                            break;
                        case 64:
                            t17.value = "?";
                            caseIndex.value = 65;
                            break;
                        case 65:
                            console.log(t17.value);
                            caseIndex.value = 70;
                            break;
                        case 66:
                            awaited17.value = sorted(new Fixed(9), doubler);
                            caseIndex.value = 67;
                            Core.awakeUpon(awaited17.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 67:
                            try {
                                t17.value = Core.getPromiseResult(awaited17.value);
                            } catch (BrokenPromise ignored17) {
                                caseIndex.value = 64;
                                continue;
                            }
                            caseIndex.value = 65;
                            break;
                        case 68:
                            t18.value = "?";
                            caseIndex.value = 69;
                            break;
                        case 69:
                            console.log(t18.value);
                            caseIndex.value = 74;
                            break;
                        case 70:
                            awaited18.value = sorted(new Fixed(1), doubler);
                            caseIndex.value = 71;
                            Core.awakeUpon(awaited18.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 71:
                            try {
                                t18.value = Core.getPromiseResult(awaited18.value);
                            } catch (BrokenPromise ignored18) {
                                caseIndex.value = 68;
                                continue;
                            }
                            caseIndex.value = 69;
                            break;
                        case 72:
                            t19.value = "?";
                            caseIndex.value = 73;
                            break;
                        case 73:
                            console.log(t19.value);
                            caseIndex.value = 78;
                            break;
                        case 74:
                            awaited19.value = sorted(new Asked(3), doubler);
                            caseIndex.value = 75;
                            Core.awakeUpon(awaited19.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 75:
                            try {
                                t19.value = Core.getPromiseResult(awaited19.value);
                            } catch (BrokenPromise ignored19) {
                                caseIndex.value = 72;
                                continue;
                            }
                            caseIndex.value = 73;
                            break;
                        case 76:
                            t20.value = "?";
                            caseIndex.value = 77;
                            break;
                        case 77:
                            console.log(t20.value);
                            checker.value = new Checker(doubler);
                            caseIndex.value = 82;
                            break;
                        case 78:
                            awaited20.value = sorted(new Asked(-3), doubler);
                            caseIndex.value = 79;
                            Core.awakeUpon(awaited20.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 79:
                            try {
                                t20.value = Core.getPromiseResult(awaited20.value);
                            } catch (BrokenPromise ignored20) {
                                caseIndex.value = 76;
                                continue;
                            }
                            caseIndex.value = 77;
                            break;
                        case 80:
                            t21.value = "?";
                            caseIndex.value = 81;
                            break;
                        case 81:
                            console.log(t21.value);
                            caseIndex.value = 86;
                            break;
                        case 82:
                            awaited21.value = explain(checker.value.check(4));
                            caseIndex.value = 83;
                            Core.awakeUpon(awaited21.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 83:
                            try {
                                t21.value = Core.getPromiseResult(awaited21.value);
                            } catch (BrokenPromise ignored21) {
                                caseIndex.value = 80;
                                continue;
                            }
                            caseIndex.value = 81;
                            break;
                        case 84:
                            t22.value = "?";
                            caseIndex.value = 85;
                            break;
                        case 85:
                            console.log(t22.value);
                            caseIndex.value = 90;
                            break;
                        case 86:
                            awaited22.value = explain(checker.value.check(50));
                            caseIndex.value = 87;
                            Core.awakeUpon(awaited22.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 87:
                            try {
                                t22.value = Core.getPromiseResult(awaited22.value);
                            } catch (BrokenPromise ignored22) {
                                caseIndex.value = 84;
                                continue;
                            }
                            caseIndex.value = 85;
                            break;
                        case 88:
                            t23.value = "?";
                            caseIndex.value = 89;
                            break;
                        case 89:
                            console.log(t23.value);
                            caseIndex.value = 94;
                            break;
                        case 90:
                            awaited23.value = explain(checker.value.check(99));
                            caseIndex.value = 91;
                            Core.awakeUpon(awaited23.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 91:
                            try {
                                t23.value = Core.getPromiseResult(awaited23.value);
                            } catch (BrokenPromise ignored23) {
                                caseIndex.value = 88;
                                continue;
                            }
                            caseIndex.value = 89;
                            break;
                        case 92:
                            t24.value = "?";
                            caseIndex.value = 93;
                            break;
                        case 93:
                            console.log(t24.value);
                            caseIndex.value = 98;
                            break;
                        case 94:
                            awaited24.value = tried(doubler, 5);
                            caseIndex.value = 95;
                            Core.awakeUpon(awaited24.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 95:
                            try {
                                t24.value = Core.getPromiseResult(awaited24.value);
                            } catch (BrokenPromise ignored24) {
                                caseIndex.value = 92;
                                continue;
                            }
                            caseIndex.value = 93;
                            break;
                        case 96:
                            t25.value = "?";
                            caseIndex.value = 97;
                            break;
                        case 97:
                            console.log(t25.value);
                            caseIndex.value = 102;
                            break;
                        case 98:
                            awaited25.value = tried(doubler, 1);
                            caseIndex.value = 99;
                            Core.awakeUpon(awaited25.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 99:
                            try {
                                t25.value = Core.getPromiseResult(awaited25.value);
                            } catch (BrokenPromise ignored25) {
                                caseIndex.value = 96;
                                continue;
                            }
                            caseIndex.value = 97;
                            break;
                        case 100:
                            t26.value = "?";
                            caseIndex.value = 101;
                            break;
                        case 101:
                            console.log(t26.value);
                            caseIndex.value = 106;
                            break;
                        case 102:
                            awaited26.value = tried(doubler, -1);
                            caseIndex.value = 103;
                            Core.awakeUpon(awaited26.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 103:
                            try {
                                t26.value = Core.getPromiseResult(awaited26.value);
                            } catch (BrokenPromise ignored26) {
                                caseIndex.value = 100;
                                continue;
                            }
                            caseIndex.value = 101;
                            break;
                        case 104:
                            kept.value = null;
                            caseIndex.value = 105;
                            break;
                        case 105:
                            awaited28.value = noted(doubler, -3);
                            caseIndex.value = 110;
                            Core.awakeUpon(awaited28.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 106:
                            awaited27.value = noted(doubler, 3);
                            caseIndex.value = 107;
                            Core.awakeUpon(awaited27.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 107:
                            try {
                                kept.value = Core.getPromiseResult(awaited27.value);
                            } catch (BrokenPromise ignored27) {
                                caseIndex.value = 104;
                                continue;
                            }
                            caseIndex.value = 105;
                            break;
                        case 108:
                            lost.value = null;
                            caseIndex.value = 109;
                            break;
                        case 109: {
                            console.log((kept.value == null ? 0 : kept.value) + " " + (lost.value == null ? 0 : lost.value));
                            console.log("over " + firstOver(20));
                            List<Integer> t27;
                            try {
                                t27 = sure(2);
                            } catch (Negative ignored28) {
                                t27 = List.<Integer>of();
                            }
                            String t28 = "sure " + t27.size() + " ";
                            List<Integer> t29;
                            try {
                                t29 = sure(-2);
                            } catch (Negative ignored29) {
                                t29 = List.<Integer>of();
                            }
                            console.log(t28 + t29.size());
                            gauge.value = new Gauge(0);
                            caseIndex.value = 113;
                            break;
                        }
                        case 110:
                            try {
                                lost.value = Core.getPromiseResult(awaited28.value);
                            } catch (BrokenPromise ignored30) {
                                caseIndex.value = 108;
                                continue;
                            }
                            caseIndex.value = 109;
                            break;
                        case 111:
                            filled.value = 0;
                            caseIndex.value = 112;
                            break;
                        case 112:
                            console.log("gauge " + gauge.value.level + " " + filled.value);
                            return DoneResult.get();
                        case 113:
                            awaited29.value = gauge.value.fill(doubler, 6);
                            caseIndex.value = 114;
                            Core.awakeUpon(awaited29.value, generator);
                            return new ValueResult<>(Optional.empty());
                        case 114:
                            try {
                                filled.value = Core.getPromiseResult(awaited29.value);
                            } catch (BrokenPromise ignored31) {
                                caseIndex.value = 111;
                                continue;
                            }
                            caseIndex.value = 112;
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
