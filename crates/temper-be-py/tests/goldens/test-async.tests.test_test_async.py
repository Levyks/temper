from collections.abc import Callable
from concurrent.futures import Future
from temper_core import (
    TemperFuture,
    adapt_generator_factory,
    async_launch,
    complete_promise,
    finish_async_work,
    int_add,
    new_unbound_promise,
)
from temper_std.testing import Test
from typing import Any, Generator
from unittest import TestCase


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
