import modules.helpers as _m_modules_helpers
from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Callable as _Callable
from modules.core import (
    Ratio as _Ratio,
    ratio_of as _ratio_of,
    share as _share,
)
from modules.garage import garage as _garage
from modules.garage.marks import is_magic as _is_magic
from modules.helpers import (
    applied as _applied,
    base as _base_,
    bump as _bump,
    int_doubled as _int_doubled,
    twice as _twice,
)
from modules.helpers.deep import greet as _greet
from modules.machine import describe as _describe
from modules.parts.regex import Wheel as _Wheel
from modules.state import Both as _Both, Spot as _Spot, Tag as _Tag
from temper_core import (
    LoggingConsole as _LoggingConsole,
    boolean_to_string as _boolean_to_string,
    int_add as _int_add,
)
from typing import Generic as _Generic, TypeVar as _TypeVar

__all__ = (
    'sum_',
    'ruled',
    'Applies',
    'On',
    'Again',
    'Plainly',
    'Steps',
    'Paired',
    'via_applies',
    'via_steps',
    'via_on',
    'via_again',
    'via_plainly',
)

_T = _TypeVar('_T')


class _Engine:
    __slots__ = ('_name',)
    _name: str

    def __init__(self, /, name: str) -> None:
        self._name = name

    @property
    def name(self, /) -> str:
        return self._name


def sum_(n: int, /) -> int:
    return _int_add(_int_add(_twice(n), _base_), _base)


def ruled(n: int, /) -> int:
    def rule(x: int, /) -> int:
        return _int_add(x, 3)
    return _applied(rule, n)


class Applies(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def apply(self, f: _Callable[[str], str], /) -> str:
        ...


class On(_Generic[_T], metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def apply(self, f: _T, /) -> str:
        ...


class Again(On[_Callable[[str], str]]):
    __slots__ = ()

    @_abstractmethod
    def apply(self, f: _Callable[[str], str], /) -> str:
        ...


class Plainly(On[_Callable[[str], str]]):
    __slots__ = ()


class Steps(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def apply(self, f: _Callable[[str], str], /) -> str:
        ...


class Paired(Steps, On[_Callable[[str], str]]):
    __slots__ = ('_s',)
    _s: str

    def __init__(self, /, s: str) -> None:
        self._s = s

    @property
    def s(self, /) -> str:
        return self._s

    def apply(self, f: _Callable[[str], str], /) -> str:
        return f(self._s)


def via_applies(a: Applies, /) -> str:
    return a.apply(lambda x: f'{x}1')


def via_steps(a: Steps, /) -> str:
    return a.apply(lambda x: f'{x}2')


def via_on(a: On[_T], f: _T, /) -> str:
    return a.apply(f)


def via_again(a: Again, /) -> str:
    return a.apply(lambda x: f'{x}3')


def via_plainly(a: Plainly, /) -> str:
    return a.apply(lambda x: f'{x}4')


_console: _LoggingConsole = _LoggingConsole(__name__)
_bytes: bytes = bytes([1, 2, 3])
_calls: int = _m_modules_helpers.calls
_base: int = 1
_console.log(_greet('modules'))
_console.log(f'sum {sum_(3)}')
_console.log(f'share {_share(7, 2)} {_int_doubled(21)}')
_console.log(f"{_Engine('own').name}, {_describe()}")
_bump()
_bump()
_console.log(f'calls {_calls}')
_console.log(f'calls now {_bump()}')
_console.log(f'ruled {ruled(4)}')
_half: _Ratio = _Ratio(1, 2)
_value = f'{_boolean_to_string(_half == _Ratio(2, 4))} '
_string = f'{_value}{_boolean_to_string(False if (_left := _ratio_of(3, 6)) is None else _left == _half)} '
_left2 = _half
_right: _Ratio | None = _ratio_of(1, 0)
_console.log(_string + _boolean_to_string(not (False if _right is None else _left2 == _right)))
_tripled: _Callable[[str], str] = lambda x: f'{x}t'
_paired: Paired = Paired('a')
_added: str = _paired.apply(lambda x: f'{x}5')
_console.log(f'paired {via_steps(_paired)} {via_on(_paired, _tripled)} {_paired.apply(_tripled)} {_added}')
_spread = _Spot(1, 2)
_moved: _Spot = _Spot(_spread.x, 5)
_spread2 = _Tag('t')
_tag: _Tag = _Tag(_spread2.name, 3)
_spread3 = _Both(None, 'b')
_both: _Both[str | None] = _Both(_spread3.first, 'c')
_names: str = f"{'-' if (_subject := _tag.name) is None else _subject} {'-' if (_subject2 := _both.first) is None else _subject2} {'-' if (_subject3 := _both.second) is None else _subject3}"
_console.log(f'spot {_moved.x} {_moved.y} {_names} {_tag.with_(1)}')
_console.log(_garage())
_console.log(f'{_Wheel().spokes()} {_boolean_to_string(_is_magic(_bytes))}')
