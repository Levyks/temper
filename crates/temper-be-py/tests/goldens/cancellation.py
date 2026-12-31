from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Callable as _Callable
from concurrent.futures import Future as _Future
from temper_core import (
    BrokenPromise as _BrokenPromise,
    LoggingConsole as _LoggingConsole,
    TemperFuture as _TemperFuture,
    adapt_generator_factory as _adapt_generator_factory,
    async_launch as _async_launch,
    boolean_to_string as _boolean_to_string,
    break_with as _break_with,
    complete_promise as _complete_promise,
    error_cause as _error_cause,
    new_unbound_promise as _new_unbound_promise,
)
from temper_std.cancellation import (
    CancelRegistration as _CancelRegistration,
    CancelSource as _CancelSource,
    CancelToken as _CancelToken,
    Cancelled as _Cancelled,
    cancellable as _cancellable,
)
from typing import Any as _Any, Generator as _Generator

__all__ = ()


def _checked(token: _CancelToken, /) -> str:
    try:
        token.check()
        return 'goes on'
    except _Cancelled as e:
        return f'stops: {str(e)}'


class _PortError(Exception, metaclass=_ABCMeta):
    __slots__ = ()

    @property
    @_abstractmethod
    def message(self, /) -> str:
        ...

    def __str__(self, /) -> str:
        return self.message


class _PortLost(_PortError):
    __slots__ = ('_port',)
    _port: int

    def __init__(self, /, port: int) -> None:
        self._port = port

    @property
    def port(self, /) -> int:
        return self._port

    @property
    def message(self, /) -> str:
        return f'port lost (port: {self._port})'


def _lost() -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        if False:
            yield
        try:
            raise _PortLost(3)
        except _PortLost as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _why(p: _TemperFuture[int], /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value = f'gave {(yield do_await(p))}'
        except _BrokenPromise as e:
            cause: Exception | None = _error_cause(e)
            value = 'was cancelled' if cause is not None and isinstance(cause, _Cancelled) else f'lost port {cause.port}' if cause is not None and isinstance(cause, _PortLost) else 'no reason'
        _complete_promise(done, value)
    _async_launch(fn)
    return done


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
    except _BrokenPromise:
        t_0 = -1
    _console.log(f'quick {t_0}')
    t_1: int
    try:
        t_1 = yield do_await(_cancellable(_stuck, _token))
    except _BrokenPromise:
        t_1 = -1
    _console.log(f'stuck {t_1}')
    t_2: int
    try:
        t_2 = yield do_await(_cancellable(_slow, _token))
    except _BrokenPromise:
        t_2 = -1
    _console.log(f'slow {t_2}')
    t_3: str
    try:
        t_3 = yield do_await(_why(_cancellable(_slow, _token)))
    except _BrokenPromise:
        t_3 = '?'
    _console.log(t_3)
    t_4: str
    try:
        t_4 = yield do_await(_why(_cancellable(_lost(), _other.token)))
    except _BrokenPromise:
        t_4 = '?'
    _console.log(t_4)


_async_launch(_fn4)


@_adapt_generator_factory
def _fn5(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
    _complete_promise(_quick, 1)
    try:
        got = yield do_await(_quick)
    except _BrokenPromise:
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
