package test_async;

import java.util.List;
import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.function.Function;
import java.util.function.Supplier;
import temper.core.BrokenPromise;
import temper.core.Core;
import temper.core.CoreException;
import temper.core.Generator;
import temper.core.Generator.DoneResult;
import temper.core.Generator.Result;
import temper.core.Generator.ValueResult;
import temper.core.LateInit;
import temper.core.Nullable;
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
        pb.completeExceptionally(new BrokenPromise());
        return pb;
    }

    static int open_(int port) throws PortClosed {
        throw new PortClosed(port);
    }

    @org.junit.jupiter.api.Test
    public void failsInAnAsyncBlock() {
        Test test = new Test();
        Throwable failure = null;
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
                            test.assert_(1 + 1 == 3, () -> "failed in async");
                            return DoneResult.get();
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void passesInAnAsyncBlock() {
        Test test = new Test();
        Throwable failure = null;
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
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void failsInALaterTurn() {
        Test test = new Test();
        Throwable failure = null;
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
                                awaited.value = pb;
                                caseIndex.value = 3;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                n.value = -1;
                                caseIndex.value = 2;
                                break;
                            case 2:
                                test.assert_(n.value == 2, () -> "later turn got " + n.value);
                                return DoneResult.get();
                            case 3:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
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
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void passesAfterALaterTurn() {
        Test test = new Test();
        Throwable failure = null;
        try {
            int actual = 1 + 1;
            int expected = 2;
            test.assert_(actual == expected, () -> "expected 1 + 1 == (" + expected + ") not (" + actual + ")");
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void failsHardInAnAsyncBlock() {
        Test test = new Test();
        Throwable failure = null;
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
                            test.fail("failed hard in async");
                            throw new AssertionError("panic");
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void diesInAnAsyncBlock() {
        Test test = new Test();
        Throwable failure = null;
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
                            throw new AssertionError("panic");
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void passesAfter() {
        Test test = new Test();
        Throwable failure = null;
        try {
            int actual = 1 + 1;
            int expected = 2;
            test.assert_(actual == expected, () -> "expected 1 + 1 == (" + expected + ") not (" + actual + ")");
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void waitsOnNothing() {
        Test test = new Test();
        Throwable failure = null;
        try {
            CompletableFuture<Integer> never = new CompletableFuture<>();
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
                                awaited.value = never;
                                caseIndex.value = 3;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                n.value = -1;
                                caseIndex.value = 2;
                                break;
                            case 2:
                                test.assert_(false, () -> "ran " + n.value);
                                return DoneResult.get();
                            case 3:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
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
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void ownFailureWins() {
        Test test = new Test();
        Throwable failure = null;
        try {
            test.assert_(false, () -> "soft failure");
            Supplier<Generator<Optional<? super Object>>> fn2 = () -> {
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
                            test.fail("async failure");
                            throw new AssertionError("panic");
                        default:
                            return DoneResult.get();
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn2);
            List<Integer> ls = List.<Integer>of(1);
            int actual = Core.listGet(ls, 5);
            int expected = 1;
            test.assert_(actual == expected, () -> "expected ls[5] == (" + expected + ") not (" + actual + ")");
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void awaits() {
        Test test = new Test();
        Throwable failure2 = null;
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
                class ECell {
                    @LateInit BrokenPromise value;
                }
                final ECell e = new ECell();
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
                                awaited.value = soon(1);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t.endAwaiting(Core.errorMessage(e.value));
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
                                    t3.value = Core.getPromiseResult(awaited2.value);
                                    t2.value = t3.value == 1;
                                    if (t2.value) {
                                        caseIndex.value = 4;
                                    } else {
                                        caseIndex.value = 6;
                                    }
                                } catch (BrokenPromise failure) {
                                    e.value = failure;
                                    caseIndex.value = 1;
                                    continue;
                                }
                                break;
                            case 4:
                                awaited3.value = soon(2);
                                caseIndex.value = 7;
                                Core.awakeUpon(awaited3.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 5:
                                awaited4.value = broken();
                                caseIndex.value = 10;
                                Core.awakeUpon(awaited4.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 6:
                                {
                                    test.assert_(false, () -> "expected false");
                                }
                                caseIndex.value = 5;
                                break;
                            case 7:
                                try {
                                    actual2.value = Core.getPromiseResult(awaited3.value);
                                    expected2.value = 2;
                                    test.assert_(actual2.value == expected2.value, () -> "expected await soon(2) == (" + expected2.value + ") not (" + actual2.value + ")");
                                } catch (BrokenPromise failure) {
                                    e.value = failure;
                                    caseIndex.value = 1;
                                    continue;
                                }
                                caseIndex.value = 5;
                                break;
                            case 8:
                                r.value = 5;
                                caseIndex.value = 9;
                                break;
                            case 9:
                                {
                                    actual3.value = r.value;
                                    expected3.value = 5;
                                    test.assert_(actual3.value == expected3.value, () -> "expected r == (" + expected3.value + ") not (" + actual3.value + ")");
                                }
                                t.endAwaiting(null);
                                caseIndex.value = -1;
                                break;
                            case 10:
                                try {
                                    r.value = Core.getPromiseResult(awaited4.value);
                                } catch (BrokenPromise ignored) {
                                    caseIndex.value = 8;
                                    continue;
                                }
                                caseIndex.value = 9;
                                break;
                            default:
                                return DoneResult.get();
                        }
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void returnsAfterAnAwait() {
        Test t = new Test();
        Throwable failure2 = null;
        try {
            Test t2 = t;
            t2.beginAwaiting();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
                class ECell {
                    @LateInit BrokenPromise value;
                }
                final ECell e = new ECell();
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
                                awaited.value = soon(1);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t2.endAwaiting(Core.errorMessage(e.value));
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
                                } catch (BrokenPromise failure) {
                                    e.value = failure;
                                    caseIndex.value = 1;
                                    continue;
                                }
                                break;
                            case 3:
                                t2.endAwaiting(null);
                                return DoneResult.get();
                            case 4:
                                t.assert_(false, () -> "unreached");
                                t2.endAwaiting(null);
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, t::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void returnsInAHandler() {
        Test test = new Test();
        Throwable failure = null;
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
                class HeldCell {
                    @Nullable Integer value;
                }
                final HeldCell held = new HeldCell();
                held.value = null;
                class MCell {
                    int value;
                }
                final MCell m = new MCell();
                m.value = 0;
                class Held2Cell {
                    @Nullable Integer value;
                }
                final Held2Cell held2 = new Held2Cell();
                held2.value = null;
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
                                held.value = null;
                                caseIndex.value = 2;
                                break;
                            case 1:
                                if (held.value == null) {
                                    t.endAwaiting(null);
                                    return DoneResult.get();
                                } else {
                                    n.value = Core.requireNonNull(held.value);
                                }
                                held2.value = null;
                                caseIndex.value = 5;
                                break;
                            case 2:
                                awaited.value = soon(1);
                                caseIndex.value = 3;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 3:
                                try {
                                    held.value = Core.getPromiseResult(awaited.value);
                                } catch (BrokenPromise ignored) {
                                    caseIndex.value = 1;
                                    continue;
                                }
                                caseIndex.value = 1;
                                break;
                            case 4:
                                if (held2.value == null) {
                                    t.endAwaiting(null);
                                    return DoneResult.get();
                                } else {
                                    m.value = Core.requireNonNull(held2.value);
                                }
                                test.assert_(false, () -> "went on " + n.value + " " + m.value);
                                t.endAwaiting(null);
                                return DoneResult.get();
                            case 5:
                                awaited2.value = broken();
                                caseIndex.value = 6;
                                Core.awakeUpon(awaited2.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 6:
                                try {
                                    held2.value = Core.getPromiseResult(awaited2.value);
                                } catch (BrokenPromise ignored2) {
                                    caseIndex.value = 4;
                                    continue;
                                }
                                caseIndex.value = 4;
                                break;
                            default:
                                return DoneResult.get();
                        }
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void awaitsInALoop() {
        Test test = new Test();
        Throwable failure = null;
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
                                sum.value = 0;
                                i.value = 0;
                                caseIndex.value = 1;
                                break;
                            case 1:
                                if (i.value < 4) {
                                    caseIndex.value = 2;
                                } else {
                                    caseIndex.value = 3;
                                }
                                break;
                            case 2:
                                if (i.value == 1) {
                                    i.value = i.value + 1;
                                    caseIndex.value = 1;
                                    continue;
                                }
                                if (i.value == 3) {
                                    caseIndex.value = 3;
                                    continue;
                                }
                                caseIndex.value = 6;
                                break;
                            case 3:
                                {
                                    actual2.value = sum.value;
                                    expected2.value = 2;
                                    test.assert_(actual2.value == expected2.value, () -> "expected sum == (" + expected2.value + ") not (" + actual2.value + ")");
                                }
                                t.endAwaiting(null);
                                return DoneResult.get();
                            case 4:
                                k.value = -1;
                                caseIndex.value = 5;
                                break;
                            case 5:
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
                                caseIndex.value = 1;
                                break;
                            case 6:
                                awaited.value = soon(i.value);
                                caseIndex.value = 7;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 7:
                                try {
                                    k.value = Core.getPromiseResult(awaited.value);
                                } catch (BrokenPromise ignored) {
                                    caseIndex.value = 4;
                                    continue;
                                }
                                caseIndex.value = 5;
                                break;
                            default:
                                return DoneResult.get();
                        }
                    }
                };
                return Core.safeAdaptGeneratorFn(convertedCoroutine::apply);
            };
            Core.runAsync(fn);
        } catch (Throwable e) {
            failure = e;
            throw e;
        } finally {
            Core.endTest(failure, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void failsAfterAnAwait() {
        Test test = new Test();
        Throwable failure2 = null;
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
                                awaited.value = soon(1);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t.endAwaiting(Core.errorMessage(e.value));
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
                                    test.assert_(n.value == 2, () -> "own await got " + n.value);
                                    t.endAwaiting(null);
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void failsHardAfterAnAwait() {
        Test test = new Test();
        Throwable failure2 = null;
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
                                awaited.value = soon(1);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t.endAwaiting(Core.errorMessage(e.value));
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
                                    test.assertHard(n.value == 2, () -> "own hard got " + n.value);
                                    test.assert_(false, () -> "went on");
                                    t.endAwaiting(null);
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void awaitsABrokenPromise() {
        Test test = new Test();
        Throwable failure2 = null;
        try {
            Test t = test;
            t.beginAwaiting();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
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
                                t.endAwaiting(Core.errorMessage(e.value));
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    Core.getPromiseResult(awaited.value);
                                    test.assert_(false, () -> "went on");
                                    t.endAwaiting(null);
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void throwsAfterAnAwait() {
        Test test = new Test();
        Throwable failure2 = null;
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
                                awaited.value = soon(1);
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t.endAwaiting(Core.errorMessage(e.value));
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    n.value = Core.getPromiseResult(awaited.value);
                                    open_(n.value);
                                    test.assert_(false, () -> "went on");
                                    t.endAwaiting(null);
                                } catch (CoreException | PortException failure) {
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }

    @org.junit.jupiter.api.Test
    public void neverEnds() {
        Test test = new Test();
        Throwable failure2 = null;
        try {
            Test t = test;
            t.beginAwaiting();
            Supplier<Generator<Optional<? super Object>>> fn = () -> {
                class CaseIndexCell {
                    int value;
                }
                final CaseIndexCell caseIndex = new CaseIndexCell();
                caseIndex.value = 0;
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
                                awaited.value = new CompletableFuture<>();
                                caseIndex.value = 2;
                                Core.awakeUpon(awaited.value, generator);
                                return new ValueResult<>(Optional.empty());
                            case 1:
                                t.endAwaiting(Core.errorMessage(e.value));
                                caseIndex.value = -1;
                                break;
                            case 2:
                                try {
                                    Core.getPromiseResult(awaited.value);
                                    test.assert_(false, () -> "went on");
                                    t.endAwaiting(null);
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
        } catch (Throwable e2) {
            failure2 = e2;
            throw e2;
        } finally {
            Core.endTest(failure2, test::softFailToHard);
        }
    }
}
