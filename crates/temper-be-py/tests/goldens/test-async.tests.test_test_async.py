from abc import ABCMeta, abstractmethod
from collections.abc import Callable
from concurrent.futures import Future
from temper_core import (
    BrokenPromise,
    CoreError,
    TemperFuture,
    adapt_generator_factory,
    async_launch,
    break_promise,
    complete_promise,
    end_test,
    int_add,
    list_get,
    new_unbound_promise,
)
from temper_std.testing import Test
from typing import Any, Generator
from unittest import TestCase


def _soon(n: int, /) -> TemperFuture[int]:
    pb: TemperFuture[int] = new_unbound_promise()
    @adapt_generator_factory
    def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
        if False:
            yield
        complete_promise(pb, n)
    async_launch(fn)
    return pb


def _broken() -> TemperFuture[int]:
    pb: TemperFuture[int] = new_unbound_promise()
    break_promise(pb)
    return pb


class _PortError(Exception, metaclass=ABCMeta):
    __slots__ = ()

    @property
    @abstractmethod
    def message(self, /) -> str:
        ...

    def __str__(self, /) -> str:
        return self.message


class _PortClosed(_PortError):
    __slots__ = ('_port',)
    _port: int

    def __init__(self, /, port: int) -> None:
        self._port = port

    @property
    def port(self, /) -> int:
        return self._port

    @property
    def message(self, /) -> str:
        return f'port closed (port: {self._port})'


def _open(port: int, /) -> int:
    raise _PortClosed(port)


class TestTestAsync(TestCase):
    def test_fails_in_an_async_block(self, /) -> None:
        'fails in an async block'
        test: Test = Test()
        with end_test(test):
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                test.assert_(int_add(1, 1) == 3, lambda: 'failed in async')
            async_launch(fn)

    def test_passes_in_an_async_block(self, /) -> None:
        'passes in an async block'
        test: Test = Test()
        with end_test(test):
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                test.assert_(int_add(1, 1) == 2, lambda: 'not shown')
            async_launch(fn)

    def test_fails_in_a_later_turn(self, /) -> None:
        'fails in a later turn'
        test: Test = Test()
        with end_test(test):
            pb: TemperFuture[int] = new_unbound_promise()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(pb)
                except BrokenPromise:
                    n = -1
                test.assert_(n == 2, lambda: f'later turn got {n}')
            async_launch(fn)
            @adapt_generator_factory
            def fn3(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                complete_promise(pb, 1)
            async_launch(fn3)

    def test_passes_after_a_later_turn(self, /) -> None:
        'passes after a later turn'
        test: Test = Test()
        with end_test(test):
            actual = int_add(1, 1)
            expected = 2
            test.assert_(actual == expected, lambda: f'expected 1 + 1 == ({expected}) not ({actual})')

    def test_fails_hard_in_an_async_block(self, /) -> None:
        'fails hard in an async block'
        test: Test = Test()
        with end_test(test):
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                test.fail('failed hard in async')
            async_launch(fn)

    def test_dies_in_an_async_block(self, /) -> None:
        'dies in an async block'
        test: Test = Test()
        with end_test(test):
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                raise BaseException('panic')
            async_launch(fn)

    def test_passes_after(self, /) -> None:
        'passes after'
        test: Test = Test()
        with end_test(test):
            actual = int_add(1, 1)
            expected = 2
            test.assert_(actual == expected, lambda: f'expected 1 + 1 == ({expected}) not ({actual})')

    def test_waits_on_nothing(self, /) -> None:
        'waits on nothing'
        test: Test = Test()
        with end_test(test):
            never: TemperFuture[int] = new_unbound_promise()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(never)
                except BrokenPromise:
                    n = -1
                test.assert_(False, lambda: f'ran {n}')
            async_launch(fn)

    def test_own_failure_wins(self, /) -> None:
        'own failure wins'
        test: Test = Test()
        with end_test(test):
            test.assert_(False, lambda: 'soft failure')
            @adapt_generator_factory
            def fn2(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                test.fail('async failure')
            async_launch(fn2)
            ls = (1,)
            actual = list_get(ls, 5)
            expected = 1
            test.assert_(actual == expected, lambda: f'expected ls[5] == ({expected}) not ({actual})')

    def test_awaits(self, /) -> None:
        'awaits'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(_soon(1))
                    actual = n
                    expected = 1
                    test.assert_(actual == expected, lambda: f'expected n == ({expected}) not ({actual})')
                    if (yield do_await(_soon(n))) == 1:
                        actual2 = yield do_await(_soon(2))
                        expected2 = 2
                        test.assert_(actual2 == expected2, lambda: f'expected await soon(2) == ({expected2}) not ({actual2})')
                    else:
                        test.assert_(False, lambda: 'expected false')
                    try:
                        r = yield do_await(_broken())
                    except BrokenPromise:
                        r = 5
                    actual3 = r
                    expected3 = 5
                    test.assert_(actual3 == expected3, lambda: f'expected r == ({expected3}) not ({actual3})')
                    t.end_awaiting(None)
                except BrokenPromise as e:
                    t.end_awaiting(str(e))
            async_launch(fn)

    def test_returns_after_an_await(self, /) -> None:
        'returns after an await'
        t: Test = Test()
        with end_test(t):
            t2 = t
            t2.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    if (yield do_await(_soon(1))) == 1:
                        t2.end_awaiting(None)
                        return
                    t.assert_(False, lambda: 'unreached')
                    t2.end_awaiting(None)
                except BrokenPromise as e:
                    t2.end_awaiting(str(e))
            async_launch(fn)

    def test_returns_in_a_handler(self, /) -> None:
        'returns in a handler'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                n: int
                held: int | None = None
                try:
                    held = yield do_await(_soon(1))
                except BrokenPromise:
                    pass
                if held is None:  # pyright: ignore[reportUnnecessaryComparison]
                    t.end_awaiting(None)
                    return
                else:
                    n = held
                m: int
                held = None
                try:
                    held = yield do_await(_broken())
                except BrokenPromise:
                    pass
                if held is None:  # pyright: ignore[reportUnnecessaryComparison]
                    t.end_awaiting(None)
                    return
                else:
                    m = held
                test.assert_(False, lambda: f'went on {n} {m}')
                t.end_awaiting(None)
            async_launch(fn)

    def test_awaits_in_a_loop(self, /) -> None:
        'awaits in a loop'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                sum = 0
                i = 0
                while i < 4:
                    if i == 1:
                        i = int_add(i, 1)
                        continue
                    if i == 3:
                        break
                    try:
                        k = yield do_await(_soon(i))
                    except BrokenPromise:
                        k = -1
                    actual = k
                    expected = i
                    t_0 = actual == expected
                    def make_fn2(actual: int, expected: int, /) -> Callable[[], str]:
                        return lambda: f'expected k == ({expected}) not ({actual})'
                    test.assert_(t_0, make_fn2(actual, expected))
                    sum = int_add(sum, k)
                    i = int_add(i, 1)
                actual2 = sum
                expected2 = 2
                test.assert_(actual2 == expected2, lambda: f'expected sum == ({expected2}) not ({actual2})')
                t.end_awaiting(None)
            async_launch(fn)

    def test_fails_after_an_await(self, /) -> None:
        'fails after an await'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(_soon(1))
                    test.assert_(n == 2, lambda: f'own await got {n}')
                    t.end_awaiting(None)
                except BrokenPromise as e:
                    t.end_awaiting(str(e))
            async_launch(fn)

    def test_fails_hard_after_an_await(self, /) -> None:
        'fails hard after an await'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(_soon(1))
                    test.assert_hard(n == 2, lambda: f'own hard got {n}')
                    test.assert_(False, lambda: 'went on')
                    t.end_awaiting(None)
                except BrokenPromise as e:
                    t.end_awaiting(str(e))
            async_launch(fn)

    def test_awaits_a_broken_promise(self, /) -> None:
        'awaits a broken promise'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    yield do_await(_broken())
                    test.assert_(False, lambda: 'went on')
                    t.end_awaiting(None)
                except BrokenPromise as e:
                    t.end_awaiting(str(e))
            async_launch(fn)

    def test_throws_after_an_await(self, /) -> None:
        'throws after an await'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(_soon(1))
                    _open(n)
                    test.assert_(False, lambda: 'went on')
                    t.end_awaiting(None)
                except (CoreError, _PortError) as e:
                    t.end_awaiting(str(e))
            async_launch(fn)

    def test_never_ends(self, /) -> None:
        'never ends'
        test: Test = Test()
        with end_test(test):
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    yield do_await(new_unbound_promise())
                    test.assert_(False, lambda: 'went on')
                    t.end_awaiting(None)
                except BrokenPromise as e:
                    t.end_awaiting(str(e))
            async_launch(fn)
