from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Callable as _Callable, Sequence as _Sequence
from concurrent.futures import Future as _Future
from temper_core import (
    BrokenPromise as _BrokenPromise,
    CoreError as _CoreError,
    LoggingConsole as _LoggingConsole,
    TemperFuture as _TemperFuture,
    adapt_generator_factory as _adapt_generator_factory,
    async_launch as _async_launch,
    break_promise as _break_promise,
    break_with as _break_with,
    complete_promise as _complete_promise,
    error_cause as _error_cause,
    int_add as _int_add,
    int_div as _int_div,
    int_mul as _int_mul,
    int_negate as _int_negate,
    int_sub as _int_sub,
    new_unbound_promise as _new_unbound_promise,
)
from typing import Any as _Any, Generator as _Generator, TypeVar as _TypeVar

__all__ = (
    'Port',
    'AskError',
    'Negative',
    'Doubler',
    'Gauge',
    'ask_twice',
    'Checker',
)

_T = _TypeVar('_T')


class Port(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def ask(self, n: int, /) -> _TemperFuture[int]:
        ...


class AskError(Exception, metaclass=_ABCMeta):
    __slots__ = ()

    @property
    @_abstractmethod
    def message(self, /) -> str:
        ...

    def __str__(self, /) -> str:
        return self.message


class Negative(AskError):
    __slots__ = ('_n',)
    _n: int

    def __init__(self, /, n: int) -> None:
        self._n = n

    @property
    def n(self, /) -> int:
        return self._n

    @property
    def message(self, /) -> str:
        return f'negative (n: {self._n})'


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
                    raise Negative(n)
                value = _int_mul(n, 2)
                _complete_promise(done, value)
            except Negative as e:
                _break_with(done, e)
        _async_launch(fn)
        return done


class Gauge:
    __slots__ = ('_level',)
    _level: int

    def __init__(self, /, level: int) -> None:
        self._level = level

    @property
    def level(self, /) -> int:
        return self._level

    @level.setter
    def level(self, value: int, /) -> None:
        self._level = value

    def fill(self, port: Port, n: int, /) -> _TemperFuture[int]:
        done: _TemperFuture[int] = _new_unbound_promise()
        @_adapt_generator_factory
        def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
            try:
                self._level = yield do_await(port.ask(n))
                value = self._level
                _complete_promise(done, value)
            except _BrokenPromise as e:
                _break_with(done, e)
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
        except _BrokenPromise as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _describe(port: Port, n: int, /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        if n == 0:
            _complete_promise(done, 'zero')
            return
        try:
            r = yield do_await(port.ask(n))
        except _BrokenPromise:
            r = -1
        if r < 0:
            _complete_promise(done, 'failed')
            return
        else:
            _complete_promise(done, f'got {r}')
            return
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
        except _BrokenPromise as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _half(n: int, /) -> int:
    if n < 0:
        raise Negative(n)
    return _int_div(n, 2)


def _sorted(source: _Source, port: Port, /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            first = yield do_await(port.ask(1))
            string: str
            if isinstance(source, _Fixed):
                n = source.n
                if n > first:
                    _complete_promise(done, 'high')
                    return
                string = f'low {n}'
            else:
                t_0: str
                if isinstance(source, _Asked):
                    t_0 = f'half {_half(source.n)}'
                else:
                    raise BaseException('panic')
                string = t_0
            value = string
            _complete_promise(done, value)
        except (_CoreError, AskError) as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _any(n: int, /) -> int:
    if n > 90:
        raise Negative(n)
    return n


class Checker:
    __slots__ = ('_port', '_limit')
    _port: Port
    _limit: int | None

    def __init__(self, /, port: Port) -> None:
        self._port = port
        self._limit = 50

    @property
    def limit(self, /) -> int | None:
        return self._limit

    @limit.setter
    def limit(self, value: int | None, /) -> None:
        self._limit = value

    def within(self, n: int, /) -> bool:
        if n >= 0:
            return (0 if (subject := self._limit) is None else subject) != n
        else:
            return False

    def check(self, n: int, /) -> _TemperFuture[int]:
        done: _TemperFuture[int] = _new_unbound_promise()
        @_adapt_generator_factory
        def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
            try:
                m = _any(n)
                if not self.within(m):
                    raise Negative(0)
                try:
                    got = yield do_await(self._port.ask(m))
                except _BrokenPromise as e:
                    raise Negative(-1) from e
                value = got
                _complete_promise(done, value)
            except AskError as e2:
                _break_with(done, e2)
        _async_launch(fn)
        return done


def _noted(port: Port, n: int, /) -> _TemperFuture[int | None]:
    done: _TemperFuture[int | None] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            t_0: int
            try:
                t_0 = yield do_await(port.ask(n))
            except _BrokenPromise as e:
                _console.log('noted')
                raise Negative(-2) from e
            got: int | None = t_0
            value: int | None = got
            _complete_promise(done, value)
        except Negative as e2:
            _break_with(done, e2)
    _async_launch(fn)
    return done


def _first_over(limit: int, /) -> int:
    i = 1
    while True:
        if i > limit:
            return i
        i = _int_mul(i, 2)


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
        except _BrokenPromise as e:
            _break_with(done, e)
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


def _deep(port: Port, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value = yield do_await(ask_twice(port, -7))
            _complete_promise(done, value)
        except _BrokenPromise as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _halved(n: int, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        if False:
            yield
        try:
            value = _half(n)
            _complete_promise(done, value)
        except Negative as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _broken() -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    _break_promise(done)
    return done


def _through() -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value = yield do_await(_broken())
            _complete_promise(done, value)
        except _BrokenPromise as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _why(e: _BrokenPromise, /) -> str:
    cause: Exception | None = _error_cause(e)
    if cause is not None and isinstance(cause, Negative):
        return f'negative {cause.n}'
    else:
        subject: str | None = None if cause is None else str(cause)
        if subject is None:
            return 'none'
        else:
            return subject


def _explain(p: _TemperFuture[int], /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value = f'gave {(yield do_await(p))}'
        except _BrokenPromise as e:
            value = _why(e)
        _complete_promise(done, value)
    _async_launch(fn)
    return done


def _search(port: Port, n: int, /) -> _TemperFuture[_Sequence[int]]:
    done: _TemperFuture[_Sequence[int]] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            i = 1
            while i < 3:
                got = yield do_await(port.ask(i))
                if got == n:
                    _complete_promise(done, (i,))
                    return
                i = _int_add(i, 1)
            raise Negative(_int_negate(n))
        except (_CoreError, AskError) as e:
            _break_with(done, e)
    _async_launch(fn)
    return done


def _sure(n: int, /) -> _Sequence[int]:
    if n > 0:
        return (n,)
    raise Negative(n)


def _found(port: Port, n: int, /) -> _TemperFuture[int]:
    done: _TemperFuture[int] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            value = len((yield do_await(_search(port, n))))
        except _BrokenPromise as e:
            cause: Exception | None = _error_cause(e)
            value = cause.n if cause is not None and isinstance(cause, Negative) else 0
        _complete_promise(done, value)
    _async_launch(fn)
    return done


def _tried(port: Port, n: int, /) -> _TemperFuture[str]:
    done: _TemperFuture[str] = _new_unbound_promise()
    @_adapt_generator_factory
    def fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        try:
            got: int
            caught: _BrokenPromise | None = None
            held: int | None = None
            try:
                held = yield do_await(port.ask(n))
            except _BrokenPromise as failure:
                caught = failure
            if held is None:  # pyright: ignore[reportUnnecessaryComparison]
                assert caught is not None
                e = caught
                _complete_promise(done, f'no: {_why(e)}')
                return
            else:
                got = held
            part: int
            caught2: Negative | None = None
            held = None
            try:
                held = _half(_int_sub(got, 8))
            except Negative as failure2:
                caught2 = failure2
            if held is None:  # pyright: ignore[reportUnnecessaryComparison]
                assert caught2 is not None
                e2 = caught2
                _complete_promise(done, f'low {e2.n}')
                return
            else:
                part = held
            try:
                more = _half(part)
            except Negative as e2:
                _console.log(f'less {e2.n}')
                raise e2
            if more > 9:
                _complete_promise(done, 'more')
                return
            value = f'gave {part}'
            _complete_promise(done, value)
        except Negative as e2:
            _break_with(done, e2)
    _async_launch(fn)
    return done


_console: _LoggingConsole = _LoggingConsole(__name__)
_doubler: Doubler = Doubler()


@_adapt_generator_factory
def _fn(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
    t_0: int
    try:
        t_0 = yield do_await(ask_twice(_doubler, 3))
    except _BrokenPromise:
        t_0 = -1
    _console.log(f'twice {t_0}')
    t_1: int
    try:
        t_1 = yield do_await(ask_twice(_doubler, -3))
    except _BrokenPromise:
        t_1 = -1
    _console.log(f'fails {t_1}')
    t_2: str
    try:
        t_2 = yield do_await(_describe(_doubler, 0))
    except _BrokenPromise:
        t_2 = '?'
    _console.log(t_2)
    t_3: str
    try:
        t_3 = yield do_await(_describe(_doubler, 1))
    except _BrokenPromise:
        t_3 = '?'
    _console.log(t_3)
    t_4: str
    try:
        t_4 = yield do_await(_describe(_doubler, -1))
    except _BrokenPromise:
        t_4 = '?'
    _console.log(t_4)
    t_5: int
    try:
        t_5 = yield do_await(_read(_Asked(5), _doubler))
    except _BrokenPromise:
        t_5 = -1
    _console.log(f'asked {t_5}')
    t_6: int
    try:
        t_6 = yield do_await(_read(_Fixed(5), _doubler))
    except _BrokenPromise:
        t_6 = -1
    _console.log(f'fixed {t_6}')
    t_7: int
    try:
        t_7 = yield do_await(_total(_doubler))
    except _BrokenPromise:
        t_7 = -1
    _console.log(f'total {t_7}')
    t_8: str
    try:
        t_8 = yield do_await(_later('later'))
    except _BrokenPromise:
        t_8 = '?'
    _console.log(t_8)
    _console.log(f'calls {_doubler.calls}')
    t_9: str
    try:
        t_9 = yield do_await(_explain(_doubler.ask(4)))
    except _BrokenPromise:
        t_9 = '?'
    _console.log(t_9)
    t_10: str
    try:
        t_10 = yield do_await(_explain(_deep(_doubler)))
    except _BrokenPromise:
        t_10 = '?'
    _console.log(t_10)
    t_11: str
    try:
        t_11 = yield do_await(_explain(_halved(-5)))
    except _BrokenPromise:
        t_11 = '?'
    _console.log(t_11)
    t_12: str
    try:
        t_12 = yield do_await(_explain(_broken()))
    except _BrokenPromise:
        t_12 = '?'
    _console.log(t_12)
    t_13: str
    try:
        t_13 = yield do_await(_explain(_through()))
    except _BrokenPromise:
        t_13 = '?'
    _console.log(t_13)
    t_14: int
    try:
        t_14 = yield do_await(_found(_doubler, 4))
    except _BrokenPromise:
        t_14 = 0
    _console.log(f'found {t_14}')
    t_15: int
    try:
        t_15 = yield do_await(_found(_doubler, 5))
    except _BrokenPromise:
        t_15 = 0
    _console.log(f'found {t_15}')
    t_16: str
    try:
        t_16 = yield do_await(_sorted(_Fixed(9), _doubler))
    except _BrokenPromise:
        t_16 = '?'
    _console.log(t_16)
    t_17: str
    try:
        t_17 = yield do_await(_sorted(_Fixed(1), _doubler))
    except _BrokenPromise:
        t_17 = '?'
    _console.log(t_17)
    t_18: str
    try:
        t_18 = yield do_await(_sorted(_Asked(3), _doubler))
    except _BrokenPromise:
        t_18 = '?'
    _console.log(t_18)
    t_19: str
    try:
        t_19 = yield do_await(_sorted(_Asked(-3), _doubler))
    except _BrokenPromise:
        t_19 = '?'
    _console.log(t_19)
    checker = Checker(_doubler)
    t_20: str
    try:
        t_20 = yield do_await(_explain(checker.check(4)))
    except _BrokenPromise:
        t_20 = '?'
    _console.log(t_20)
    t_21: str
    try:
        t_21 = yield do_await(_explain(checker.check(50)))
    except _BrokenPromise:
        t_21 = '?'
    _console.log(t_21)
    t_22: str
    try:
        t_22 = yield do_await(_explain(checker.check(99)))
    except _BrokenPromise:
        t_22 = '?'
    _console.log(t_22)
    t_23: str
    try:
        t_23 = yield do_await(_tried(_doubler, 5))
    except _BrokenPromise:
        t_23 = '?'
    _console.log(t_23)
    t_24: str
    try:
        t_24 = yield do_await(_tried(_doubler, 1))
    except _BrokenPromise:
        t_24 = '?'
    _console.log(t_24)
    t_25: str
    try:
        t_25 = yield do_await(_tried(_doubler, -1))
    except _BrokenPromise:
        t_25 = '?'
    _console.log(t_25)
    kept: int | None
    try:
        kept = yield do_await(_noted(_doubler, 3))
    except _BrokenPromise:
        kept = None
    lost: int | None
    try:
        lost = yield do_await(_noted(_doubler, -3))
    except _BrokenPromise:
        lost = None
    _console.log(f'{0 if kept is None else kept} {0 if lost is None else lost}')
    _console.log(f'over {_first_over(20)}')
    t_26: _Sequence[int]
    try:
        t_26 = _sure(2)
    except Negative:
        t_26 = ()
    string = f'sure {len(t_26)} '
    t_27: _Sequence[int]
    try:
        t_27 = _sure(-2)
    except Negative:
        t_27 = ()
    _console.log(string + str(len(t_27)))
    gauge = Gauge(0)
    try:
        filled = yield do_await(gauge.fill(_doubler, 6))
    except _BrokenPromise:
        filled = 0
    _console.log(f'gauge {gauge.level} {filled}')


_async_launch(_fn)
