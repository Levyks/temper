from collections.abc import Callable
from concurrent.futures import Future
from temper_core import (
    TemperFuture,
    adapt_generator_factory,
    async_launch,
    break_promise,
    complete_promise,
    finish_async_work,
    int_add,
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


class TestTestAsync(TestCase):
    def test_an_async_block(self, /) -> None:
        'an async block'
        test: Test = Test()
        try:
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                test.assert_(int_add(1, 1) == 2, lambda: 'not shown')
            async_launch(fn)
        finally:
            finish_async_work()
            test.soft_fail_to_hard()

    def test_a_later_turn(self, /) -> None:
        'a later turn'
        test: Test = Test()
        try:
            pb: TemperFuture[int] = new_unbound_promise()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    n = yield do_await(pb)
                except Exception:
                    n = -1
                test.assert_(n == 1, lambda: f'later turn got {n}')
            async_launch(fn)
            @adapt_generator_factory
            def fn3(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                if False:
                    yield
                complete_promise(pb, 1)
            async_launch(fn3)
        finally:
            finish_async_work()
            test.soft_fail_to_hard()

    def test_awaits(self, /) -> None:
        'awaits'
        test: Test = Test()
        try:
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
                    except Exception:
                        r = 5
                    actual3 = r
                    expected3 = 5
                    test.assert_(actual3 == expected3, lambda: f'expected r == ({expected3}) not ({actual3})')
                    t.end_awaiting(False)
                except Exception:
                    t.end_awaiting(True)
            async_launch(fn)
        finally:
            finish_async_work()
            test.soft_fail_to_hard()

    def test_returns_after_an_await(self, /) -> None:
        'returns after an await'
        t: Test = Test()
        try:
            t2 = t
            t2.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
                    if (yield do_await(_soon(1))) == 1:
                        t2.end_awaiting(False)
                        return
                    t.assert_(False, lambda: 'unreached')
                    t2.end_awaiting(False)
                except Exception:
                    t2.end_awaiting(True)
            async_launch(fn)
        finally:
            finish_async_work()
            t.soft_fail_to_hard()

    def test_awaits_in_a_loop(self, /) -> None:
        'awaits in a loop'
        test: Test = Test()
        try:
            t = test
            t.begin_awaiting()
            @adapt_generator_factory
            def fn(do_await: Callable[[Future[Any]], Any], /) -> Generator[Any, Any, None]:
                try:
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
                        except Exception:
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
                    t.end_awaiting(False)
                except Exception:
                    t.end_awaiting(True)
            async_launch(fn)
        finally:
            finish_async_work()
            test.soft_fail_to_hard()
