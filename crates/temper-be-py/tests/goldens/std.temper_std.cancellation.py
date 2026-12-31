from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Callable as _Callable
from concurrent.futures import Future as _Future
from temper_core import (
    BrokenPromise as _BrokenPromise,
    MissingKey as _MissingKey,
    TemperFuture as _TemperFuture,
    adapt_generator_factory as _adapt_generator_factory,
    async_launch as _async_launch,
    break_with as _break_with,
    complete_promise as _complete_promise,
    int_add as _int_add,
    list_get as _list_get,
    listed_to_list as _listed_to_list,
    map_builder_remove as _map_builder_remove,
    map_builder_set as _map_builder_set,
    new_unbound_promise as _new_unbound_promise,
)
from typing import (
    Any as _Any,
    Generator as _Generator,
    TypeAlias as _TypeAlias,
    TypeVar as _TypeVar,
)

__all__ = (
    'CancelError',
    'Cancelled',
    'CancelCallback',
    'CancelRegistration',
    'CancelToken',
    'CancelSource',
    'cancellable',
)

_T = _TypeVar('_T')


class CancelError(Exception, metaclass=_ABCMeta):
    __slots__ = ()

    @property
    @_abstractmethod
    def message(self, /) -> str:
        ...

    def __str__(self, /) -> str:
        return self.message


class Cancelled(CancelError):
    __slots__ = ()

    @property
    def message(self, /) -> str:
        return 'cancelled'


CancelCallback: _TypeAlias = _Callable[[], None]


class CancelRegistration(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def remove(self, /) -> None:
        ...


class CancelToken(metaclass=_ABCMeta):
    __slots__ = ()

    @property
    @_abstractmethod
    def is_cancelled(self, /) -> bool:
        ...

    @_abstractmethod
    def on_cancel(self, callback: CancelCallback, /) -> CancelRegistration:
        ...

    def check(self, /) -> None:
        if self.is_cancelled:
            raise Cancelled()


class _SourceRegistration(CancelRegistration):
    __slots__ = ('_token', '_id')
    _token: '_SourceToken'
    _id: int

    def __init__(self, /, token: '_SourceToken', id: int) -> None:
        self._token = token
        self._id = id

    def remove(self, /) -> None:
        self._token.forget(self._id)


class _SourceToken(CancelToken):
    __slots__ = ('_cancelled', '_next_id', '_callbacks')
    _cancelled: bool
    _next_id: int
    _callbacks: dict[int, CancelCallback]

    def __init__(self, /) -> None:
        self._cancelled = False
        self._next_id = 0
        self._callbacks = {}

    @property
    def is_cancelled(self, /) -> bool:
        return self._cancelled

    def on_cancel(self, callback: CancelCallback, /) -> CancelRegistration:
        id = self._next_id
        self._next_id = _int_add(self._next_id, 1)
        if self._cancelled:
            callback()
        else:
            _map_builder_set(self._callbacks, id, callback)
        return _SourceRegistration(self, id)

    def forget(self, id: int, /) -> None:
        try:
            _map_builder_remove(self._callbacks, id)
        except _MissingKey:
            pass

    def cancel(self, /) -> None:
        if self._cancelled:
            return
        self._cancelled = True
        list_ = _listed_to_list(list(self._callbacks.keys()))
        length = len(list_)
        i = 0
        while i < length:
            id = _list_get(list_, i)
            i = _int_add(i, 1)
            callback = self._callbacks.get(id, _no_callback)
            try:
                _map_builder_remove(self._callbacks, id)
            except _MissingKey:
                pass
            callback()


class CancelSource:
    __slots__ = ('_state',)
    _state: _SourceToken

    def __init__(self, /) -> None:
        self._state = _SourceToken()

    @property
    def token(self, /) -> CancelToken:
        return self._state

    def cancel(self, /) -> None:
        self._state.cancel()


def cancellable(promise: _TemperFuture[_T], token: CancelToken, /) -> _TemperFuture[_T]:
    result: _TemperFuture[_T] = _new_unbound_promise()
    settled = False
    def fn() -> None:
        nonlocal settled
        if not settled:
            settled = True
            _break_with(result, Cancelled())
    registration = token.on_cancel(fn)
    @_adapt_generator_factory
    def fn2(do_await: _Callable[[_Future[_Any]], _Any], /) -> _Generator[_Any, _Any, None]:
        nonlocal settled
        try:
            value = yield do_await(promise)
            if not settled:
                settled = True
                _complete_promise(result, value)
        except _BrokenPromise as e:
            if not settled:
                settled = True
                _break_with(result, e)
        registration.remove()
    _async_launch(fn2)
    return result


def _fn() -> None:
    pass


_no_callback: CancelCallback = _fn
