from collections.abc import Callable as _Callable
from concurrent.futures import Future as _Future
from temper_core import (
    LoggingConsole as _LoggingConsole,
    TemperFuture as _TemperFuture,
    adapt_generator_factory as _adapt_generator_factory,
    async_launch as _async_launch,
    boolean_to_string as _boolean_to_string,
    complete_promise as _complete_promise,
    new_unbound_promise as _new_unbound_promise,
)
from temper_std.cancellation import (
    CancelRegistration as _CancelRegistration,
    CancelSource as _CancelSource,
    CancelToken as _CancelToken,
    cancellable as _cancellable,
)
from typing import Any as _Any, Generator as _Generator

__all__ = ()


def _checked(token: _CancelToken, /) -> str:
    try:
        token.check()
        return 'goes on'
    except Exception:
        return 'stops'


_console: _LoggingConsole = _LoggingConsole(__name__)
_source: _CancelSource = _CancelSource()
_token: _CancelToken = _source.token
_console.log(f'cancelled {_boolean_to_string(_token.is_cancelled)}')


def _fn() -> None:
    _console.log('one')


_token.on_cancel(_fn)


def _fn2() -> None:
    _console.log('not shown')


_gone: _CancelRegistration = _token.on_cancel(_fn2)


def _fn3() -> None:
    _console.log(f'three {_boolean_to_string(_token.is_cancelled)}')
    def fn4() -> None:
        _console.log('nested, at once')
    _token.on_cancel(fn4)


_token.on_cancel(_fn3)
_gone.remove()
_gone.remove()
_console.log(_checked(_token))
_quick: _TemperFuture[int] = _new_unbound_promise()
_slow: _TemperFuture[int] = _new_unbound_promise()
_stuck: _TemperFuture[int] = _new_unbound_promise()
_other: _CancelSource = _CancelSource()


@_adapt_generator_factory
def _fn4(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
    t_0: int
    try:
        t_0 = yield do_await(_cancellable(_quick, _other.token))
    except Exception:
        t_0 = -1
    _console.log(f'quick {t_0}')
    t_1: int
    try:
        t_1 = yield do_await(_cancellable(_stuck, _token))
    except Exception:
        t_1 = -1
    _console.log(f'stuck {t_1}')
    t_2: int
    try:
        t_2 = yield do_await(_cancellable(_slow, _token))
    except Exception:
        t_2 = -1
    _console.log(f'slow {t_2}')


_async_launch(_fn4)


@_adapt_generator_factory
def _fn5(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
    _complete_promise(_quick, 1)
    try:
        got = yield do_await(_quick)
    except Exception:
        got = 0
    _console.log(f'got {got}')
    _source.cancel()
    _source.cancel()
    _console.log(_checked(_token))
    def fn6() -> None:
        _console.log('late, at once')
    _token.on_cancel(fn6)
    _complete_promise(_slow, 9)
    _complete_promise(_stuck, 9)


_async_launch(_fn5)
