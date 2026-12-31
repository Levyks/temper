from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Callable as _Callable
from concurrent.futures import Future as _Future
from temper_core import (
    LoggingConsole as _LoggingConsole,
    TemperFuture as _TemperFuture,
    adapt_generator_factory as _adapt_generator_factory,
    async_launch as _async_launch,
    break_promise as _break_promise,
    complete_promise as _complete_promise,
    int_add as _int_add,
    int_mul as _int_mul,
    new_unbound_promise as _new_unbound_promise,
)
from typing import Any as _Any, Generator as _Generator, TypeVar as _TypeVar

__all__ = ('Port', 'Doubler', 'ask_twice')

_T = _TypeVar('_T')


class Port(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def ask(self, n: int, /) -> _TemperFuture[int]:
        ...


class Doubler(Port):
    __slots__ = ('_calls',)
    _calls: int

    def __init__(self, /) -> None:
        self._calls = 0

    @property
    def calls(self, /) -> int:
        return self._calls

    @calls.setter
    def calls(self, value: int, /) -> None:
        self._calls = value

    def ask(self, n: int, /) -> _TemperFuture[int]:
        done: _TemperFuture[int] = _new_unbound_promise()
        @_adapt_generator_factory
        def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
            if False:
                yield
            try:
                self._calls = _int_add(self._calls, 1)
                if n < 0:
                    raise RuntimeError()
                value = _int_mul(n, 2)
                _complete_promise(done, value)
            except Exception:
                _break_promise(done)
        _async_launch(fn)
        return done


def ask_twice(port: Port, n: int, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            first = yield do_await(port.ask(n))
            value = yield do_await(port.ask(first))
            _complete_promise(done, value)
        except Exception:
            _break_promise(done)
    _async_launch(fn)
    return done


def _describe(port: Port, n: int, /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            if n == 0:
                _complete_promise(done, 'zero')
                return
            try:
                r = yield do_await(port.ask(n))
            except Exception:
                r = -1
            if r < 0:
                _complete_promise(done, 'failed')
                return
            else:
                _complete_promise(done, f'got {r}')
                return
        except Exception:
            _break_promise(done)
    _async_launch(fn)
    return done


class _Source(metaclass=_ABCMeta):
    __slots__ = ()


class _Fixed(_Source):
    __slots__ = ('_n',)
    _n: int

    def __init__(self, /, n: int) -> None:
        self._n = n

    @property
    def n(self, /) -> int:
        return self._n


class _Asked(_Source):
    __slots__ = ('_n',)
    _n: int

    def __init__(self, /, n: int) -> None:
        self._n = n

    @property
    def n(self, /) -> int:
        return self._n


def _read(source: _Source, port: Port, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value: int
            if isinstance(source, _Asked):
                _complete_promise(done, (yield do_await(port.ask(source.n))))
                return
            else:
                t_0: int
                if isinstance(source, _Fixed):
                    t_0 = source.n
                else:
                    raise BaseException('panic')
                value = t_0
            _complete_promise(done, value)
        except Exception:
            _break_promise(done)
    _async_launch(fn)
    return done


def _total(port: Port, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            sum = 0
            i = 0
            while i < 4:
                if i == 2:
                    i = _int_add(i, 1)
                    continue
                one = yield do_await(port.ask(i))
                sum = _int_add(sum, one)
                i = _int_add(i, 1)
            value = sum
            _complete_promise(done, value)
        except Exception:
            _break_promise(done)
    _async_launch(fn)
    return done


def _later(x: _T, /) -> _TemperFuture[_T]:
    done: _TemperFuture[_T] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        if False:
            yield
        value = x
        _complete_promise(done, value)
    _async_launch(fn)
    return done


_console: _LoggingConsole = _LoggingConsole(__name__)
_doubler: Doubler = Doubler()


@_adapt_generator_factory
def _fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
    t_0: int
    try:
        t_0 = yield do_await(ask_twice(_doubler, 3))
    except Exception:
        t_0 = -1
    _console.log(f'twice {t_0}')
    t_1: int
    try:
        t_1 = yield do_await(ask_twice(_doubler, -3))
    except Exception:
        t_1 = -1
    _console.log(f'fails {t_1}')
    t_2: str
    try:
        t_2 = yield do_await(_describe(_doubler, 0))
    except Exception:
        t_2 = '?'
    _console.log(t_2)
    t_3: str
    try:
        t_3 = yield do_await(_describe(_doubler, 1))
    except Exception:
        t_3 = '?'
    _console.log(t_3)
    t_4: str
    try:
        t_4 = yield do_await(_describe(_doubler, -1))
    except Exception:
        t_4 = '?'
    _console.log(t_4)
    t_5: int
    try:
        t_5 = yield do_await(_read(_Asked(5), _doubler))
    except Exception:
        t_5 = -1
    _console.log(f'asked {t_5}')
    t_6: int
    try:
        t_6 = yield do_await(_read(_Fixed(5), _doubler))
    except Exception:
        t_6 = -1
    _console.log(f'fixed {t_6}')
    t_7: int
    try:
        t_7 = yield do_await(_total(_doubler))
    except Exception:
        t_7 = -1
    _console.log(f'total {t_7}')
    t_8: str
    try:
        t_8 = yield do_await(_later('later'))
    except Exception:
        t_8 = '?'
    _console.log(t_8)
    _console.log(f'calls {_doubler.calls}')


_async_launch(_fn)
