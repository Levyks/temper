package async_functions;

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
                            try {
                                awaited.value = port.ask(n);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 1:
                            done.completeExceptionally(Core.bubble());
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                first.value = Core.getPromiseResult(awaited.value);
                                awaited2.value = port.ask(first.value);
                                caseIndex.value = 3;
                                Core.awakeUpon(awaited2.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored2) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 3:
                            try {
                                value.value = Core.getPromiseResult(awaited2.value);
                                done.complete(value.value);
                                caseIndex.value = -1;
                            } catch (RuntimeException ignored3) {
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
                            try {
                                if (n == 0) {
                                    done.complete("zero");
                                    return DoneResult.get();
                                }
                                caseIndex.value = 4;
                            } catch (RuntimeException ignored) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 1:
                            done.completeExceptionally(Core.bubble());
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                r.value = -1;
                                caseIndex.value = 3;
                            } catch (RuntimeException ignored2) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 3:
                            try {
                                if (r.value < 0) {
                                    done.complete("failed");
                                    return DoneResult.get();
                                } else {
                                    done.complete("got " + r.value);
                                    return DoneResult.get();
                                }
                            } catch (RuntimeException ignored3) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 4:
                            try {
                                awaited.value = port.ask(n);
                                caseIndex.value = 5;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored4) {
                                caseIndex.value = 2;
                            }
                            break;
                        case 5:
                            try {
                                r.value = Core.getPromiseResult(awaited.value);
                                caseIndex.value = 3;
                            } catch (RuntimeException ignored5) {
                                caseIndex.value = 2;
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
                            try {
                                if (source instanceof Asked) {
                                    caseIndex.value = 2;
                                } else {
                                    caseIndex.value = 4;
                                }
                            } catch (RuntimeException ignored) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 1:
                            done.completeExceptionally(Core.bubble());
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                awaited.value = port.ask(((Asked) source).n);
                                caseIndex.value = 5;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored2) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 3:
                            try {
                                done.complete(value.value);
                                caseIndex.value = -1;
                            } catch (RuntimeException ignored3) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 4:
                            try {
                                value.value = source instanceof Fixed ? ((Fixed) source).n : Core.throwAssertionError("panic");
                                caseIndex.value = 3;
                            } catch (RuntimeException ignored4) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 5:
                            try {
                                t.value = Core.getPromiseResult(awaited.value);
                                done.complete(t.value);
                                return DoneResult.get();
                            } catch (RuntimeException ignored5) {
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
                                sum.value = 0;
                                i.value = 0;
                                caseIndex.value = 2;
                            } catch (RuntimeException ignored) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 1:
                            done.completeExceptionally(Core.bubble());
                            caseIndex.value = -1;
                            break;
                        case 2:
                            try {
                                if (i.value < 4) {
                                    caseIndex.value = 3;
                                } else {
                                    caseIndex.value = 4;
                                }
                            } catch (RuntimeException ignored2) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 3:
                            try {
                                if (i.value == 2) {
                                    i.value = i.value + 1;
                                    caseIndex.value = 2;
                                    continue;
                                }
                                awaited.value = port.ask(i.value);
                                caseIndex.value = 5;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored3) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 4:
                            try {
                                value.value = sum.value;
                                done.complete(value.value);
                                caseIndex.value = -1;
                            } catch (RuntimeException ignored4) {
                                caseIndex.value = 1;
                            }
                            break;
                        case 5:
                            try {
                                one.value = Core.getPromiseResult(awaited.value);
                                sum.value = sum.value + one.value;
                                i.value = i.value + 1;
                                caseIndex.value = 2;
                            } catch (RuntimeException ignored5) {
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
            Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                while (true) {
                    int caseIndexLocal = caseIndex.value;
                    caseIndex.value = -1;
                    switch (caseIndexLocal) {
                        case 0:
                            try {
                                awaited.value = askTwice(doubler, 3);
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
                            console.log("twice " + t.value);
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
                            console.log("fails " + t2.value);
                            caseIndex.value = 10;
                            break;
                        case 6:
                            try {
                                awaited2.value = askTwice(doubler, -3);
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
                            t3.value = "?";
                            caseIndex.value = 9;
                            break;
                        case 9:
                            console.log(t3.value);
                            caseIndex.value = 14;
                            break;
                        case 10:
                            try {
                                awaited3.value = describe(doubler, 0);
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
                        case 12:
                            t4.value = "?";
                            caseIndex.value = 13;
                            break;
                        case 13:
                            console.log(t4.value);
                            caseIndex.value = 18;
                            break;
                        case 14:
                            try {
                                awaited4.value = describe(doubler, 1);
                                caseIndex.value = 15;
                                Core.awakeUpon(awaited4.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored7) {
                                caseIndex.value = 12;
                            }
                            break;
                        case 15:
                            try {
                                t4.value = Core.getPromiseResult(awaited4.value);
                                caseIndex.value = 13;
                            } catch (RuntimeException ignored8) {
                                caseIndex.value = 12;
                            }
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
                            try {
                                awaited5.value = describe(doubler, -1);
                                caseIndex.value = 19;
                                Core.awakeUpon(awaited5.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored9) {
                                caseIndex.value = 16;
                            }
                            break;
                        case 19:
                            try {
                                t5.value = Core.getPromiseResult(awaited5.value);
                                caseIndex.value = 17;
                            } catch (RuntimeException ignored10) {
                                caseIndex.value = 16;
                            }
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
                            try {
                                awaited6.value = read(new Asked(5), doubler);
                                caseIndex.value = 23;
                                Core.awakeUpon(awaited6.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored11) {
                                caseIndex.value = 20;
                            }
                            break;
                        case 23:
                            try {
                                t6.value = Core.getPromiseResult(awaited6.value);
                                caseIndex.value = 21;
                            } catch (RuntimeException ignored12) {
                                caseIndex.value = 20;
                            }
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
                            try {
                                awaited7.value = read(new Fixed(5), doubler);
                                caseIndex.value = 27;
                                Core.awakeUpon(awaited7.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored13) {
                                caseIndex.value = 24;
                            }
                            break;
                        case 27:
                            try {
                                t7.value = Core.getPromiseResult(awaited7.value);
                                caseIndex.value = 25;
                            } catch (RuntimeException ignored14) {
                                caseIndex.value = 24;
                            }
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
                            try {
                                awaited8.value = total(doubler);
                                caseIndex.value = 31;
                                Core.awakeUpon(awaited8.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored15) {
                                caseIndex.value = 28;
                            }
                            break;
                        case 31:
                            try {
                                t8.value = Core.getPromiseResult(awaited8.value);
                                caseIndex.value = 29;
                            } catch (RuntimeException ignored16) {
                                caseIndex.value = 28;
                            }
                            break;
                        case 32:
                            t9.value = "?";
                            caseIndex.value = 33;
                            break;
                        case 33:
                            console.log(t9.value);
                            console.log("calls " + doubler.calls);
                            return DoneResult.get();
                        case 34:
                            try {
                                awaited9.value = later("later");
                                caseIndex.value = 35;
                                Core.awakeUpon(awaited9.value, generator);
                                return new ValueResult<>(Optional.empty());
                            } catch (RuntimeException ignored17) {
                                caseIndex.value = 32;
                            }
                            break;
                        case 35:
                            try {
                                t9.value = Core.getPromiseResult(awaited9.value);
                                caseIndex.value = 33;
                            } catch (RuntimeException ignored18) {
                                caseIndex.value = 32;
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
    }
}
