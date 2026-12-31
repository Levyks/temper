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
    static CompletableFuture<Integer> soon(int n) {
        CompletableFuture<Integer> pb = new CompletableFuture<>();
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
                        pb.complete(n);
                        return DoneResult.get();
                    default:
                        return DoneResult.get();
                }
            };
            return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
        };
        Core.runAsync(fn);
        return pb;
    }

    static CompletableFuture<Integer> broken() {
        CompletableFuture<Integer> pb = new CompletableFuture<>();
        pb.completeExceptionally(Core.bubble());
        return pb;
    }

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

    @org.junit.jupiter.api.Test
    public void awaits() {
        Test test = new Test();
        try {
            Test t = test;
            t.beginAwaiting();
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
                class ActualCell {
                    int value;
                }
                final ActualCell actual = new ActualCell();
                actual.value = 0;
                class ExpectedCell {
                    int value;
                }
                final ExpectedCell expected = new ExpectedCell();
                expected.value = 0;
                class Actual2Cell {
                    int value;
                }
                final Actual2Cell actual2 = new Actual2Cell();
                actual2.value = 0;
                class Expected2Cell {
                    int value;
                }
                final Expected2Cell expected2 = new Expected2Cell();
                expected2.value = 0;
                class RCell {
                    int value;
                }
                final RCell r = new RCell();
                r.value = 0;
                class Actual3Cell {
                    int value;
                }
                final Actual3Cell actual3 = new Actual3Cell();
                actual3.value = 0;
                class Expected3Cell {
                    int value;
                }
                final Expected3Cell expected3 = new Expected3Cell();
                expected3.value = 0;
                class AwaitedCell {
                    @LateInit CompletableFuture<Integer> value;
                }
                final AwaitedCell awaited = new AwaitedCell();
                class T2Cell {
                    boolean value;
                }
                final T2Cell t2 = new T2Cell();
                t2.value = false;
                class T3Cell {
                    int value;
                }
                final T3Cell t3 = new T3Cell();
                t3.value = 0;
                class Awaited2Cell {
                    @LateInit CompletableFuture<Integer> value;
                }
                final Awaited2Cell awaited2 = new Awaited2Cell();
                class Awaited3Cell {
                    @LateInit CompletableFuture<Integer> value;
                }
                final Awaited3Cell awaited3 = new Awaited3Cell();
                class Awaited4Cell {
                    @LateInit CompletableFuture<Integer> value;
                }
                final Awaited4Cell awaited4 = new Awaited4Cell();
                Function<Generator<Optional<? super Object>>, Result<Optional<? super Object>>> convertedCoroutine = generator -> {
                    while (true) {
                        int caseIndexLocal = caseIndex.value;
                        caseIndex.value = -1;
                        switch (caseIndexLocal) {
                            case 0:
                                try {
                                    awaited.value = soon(1);
                                    caseIndex.value = 2;
                                    Core.awakeUpon(awaited.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 1:
                                t.endAwaiting(true);
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
                                    {
                                        actual.value = n.value;
                                        expected.value = 1;
                                        test.assert_(actual.value == expected.value, () -> "expected n == (" + expected.value + ") not (" + actual.value + ")");
                                    }
                                    awaited2.value = soon(n.value);
                                    caseIndex.value = 3;
                                    Core.awakeUpon(awaited2.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored2) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 3:
                                try {
                                    t3.value = Core.getPromiseResult(awaited2.value);
                                    t2.value = t3.value == 1;
                                    if (t2.value) {
                                        caseIndex.value = 4;
                                    } else {
                                        caseIndex.value = 6;
                                    }
                                } catch (RuntimeException ignored3) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 4:
                                try {
                                    awaited3.value = soon(2);
                                    caseIndex.value = 7;
                                    Core.awakeUpon(awaited3.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored4) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 5:
                                try {
                                    awaited4.value = broken();
                                    caseIndex.value = 10;
                                    Core.awakeUpon(awaited4.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored5) {
                                    caseIndex.value = 8;
                                }
                                break;
                            case 6:
                                try {
                                    {
                                        test.assert_(false, () -> "expected false");
                                    }
                                    caseIndex.value = 5;
                                } catch (RuntimeException ignored6) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 7:
                                try {
                                    actual2.value = Core.getPromiseResult(awaited3.value);
                                    expected2.value = 2;
                                    test.assert_(actual2.value == expected2.value, () -> "expected await soon(2) == (" + expected2.value + ") not (" + actual2.value + ")");
                                    caseIndex.value = 5;
                                } catch (RuntimeException ignored7) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 8:
                                try {
                                    r.value = 5;
                                    caseIndex.value = 9;
                                } catch (RuntimeException ignored8) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 9:
                                try {
                                    {
                                        actual3.value = r.value;
                                        expected3.value = 5;
                                        test.assert_(actual3.value == expected3.value, () -> "expected r == (" + expected3.value + ") not (" + actual3.value + ")");
                                    }
                                    t.endAwaiting(false);
                                    caseIndex.value = -1;
                                } catch (RuntimeException ignored9) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 10:
                                try {
                                    r.value = Core.getPromiseResult(awaited4.value);
                                    caseIndex.value = 9;
                                } catch (RuntimeException ignored10) {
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
            Core.runAsync(fn);
        } finally {
            Core.finishAsyncWork();
            test.softFailToHard();
        }
    }

    @org.junit.jupiter.api.Test
    public void returnsAfterAnAwait() {
        Test t = new Test();
        try {
            Test t2 = t;
            t2.beginAwaiting();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
                class T3Cell {
                    boolean value;
                }
                final T3Cell t3 = new T3Cell();
                t3.value = false;
                class T4Cell {
                    int value;
                }
                final T4Cell t4 = new T4Cell();
                t4.value = 0;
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
                                    awaited.value = soon(1);
                                    caseIndex.value = 2;
                                    Core.awakeUpon(awaited.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 1:
                                t2.endAwaiting(true);
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    t4.value = Core.getPromiseResult(awaited.value);
                                    t3.value = t4.value == 1;
                                    if (t3.value) {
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
                                    t2.endAwaiting(false);
                                    return DoneResult.get();
                                } catch (RuntimeException ignored3) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 4:
                                try {
                                    t.assert_(false, () -> "unreached");
                                    t2.endAwaiting(false);
                                    caseIndex.value = -1;
                                } catch (RuntimeException ignored4) {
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
        } finally {
            Core.finishAsyncWork();
            t.softFailToHard();
        }
    }

    @org.junit.jupiter.api.Test
    public void awaitsInALoop() {
        Test test = new Test();
        try {
            Test t = test;
            t.beginAwaiting();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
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
                class KCell {
                    int value;
                }
                final KCell k = new KCell();
                k.value = 0;
                class ActualCell {
                    int value;
                }
                final ActualCell actual = new ActualCell();
                actual.value = 0;
                class ExpectedCell {
                    int value;
                }
                final ExpectedCell expected = new ExpectedCell();
                expected.value = 0;
                class Actual2Cell {
                    int value;
                }
                final Actual2Cell actual2 = new Actual2Cell();
                actual2.value = 0;
                class Expected2Cell {
                    int value;
                }
                final Expected2Cell expected2 = new Expected2Cell();
                expected2.value = 0;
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
                                t.endAwaiting(true);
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
                                    if (i.value == 1) {
                                        i.value = i.value + 1;
                                        caseIndex.value = 2;
                                        continue;
                                    }
                                    if (i.value == 3) {
                                        caseIndex.value = 4;
                                        continue;
                                    }
                                    caseIndex.value = 7;
                                } catch (RuntimeException ignored3) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 4:
                                try {
                                    {
                                        actual2.value = sum.value;
                                        expected2.value = 2;
                                        test.assert_(actual2.value == expected2.value, () -> "expected sum == (" + expected2.value + ") not (" + actual2.value + ")");
                                    }
                                    t.endAwaiting(false);
                                    caseIndex.value = -1;
                                } catch (RuntimeException ignored4) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 5:
                                try {
                                    k.value = -1;
                                    caseIndex.value = 6;
                                } catch (RuntimeException ignored5) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 6:
                                try {
                                    {
                                        actual.value = k.value;
                                        expected.value = i.value;
                                        boolean t2 = actual.value == expected.value;
                                        int actual3 = actual.value;
                                        int expected3 = expected.value;
                                        test.assert_(t2, () -> "expected k == (" + expected3 + ") not (" + actual3 + ")");
                                    }
                                    sum.value = sum.value + k.value;
                                    i.value = i.value + 1;
                                    caseIndex.value = 2;
                                } catch (RuntimeException ignored6) {
                                    caseIndex.value = 1;
                                }
                                break;
                            case 7:
                                try {
                                    awaited.value = soon(i.value);
                                    caseIndex.value = 8;
                                    Core.awakeUpon(awaited.value, generator);
                                    return new ValueResult<>(Optional.empty());
                                } catch (RuntimeException ignored7) {
                                    caseIndex.value = 5;
                                }
                                break;
                            case 8:
                                try {
                                    k.value = Core.getPromiseResult(awaited.value);
                                    caseIndex.value = 6;
                                } catch (RuntimeException ignored8) {
                                    caseIndex.value = 5;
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
        } finally {
            Core.finishAsyncWork();
            test.softFailToHard();
        }
    }
}
