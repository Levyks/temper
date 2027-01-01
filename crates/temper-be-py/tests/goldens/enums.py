from abc import ABCMeta as _ABCMeta, abstractmethod as _abstractmethod
from collections.abc import Sequence as _Sequence
from enums.link import LinkStep as _LinkStep
from temper_core import (
    LoggingConsole as _LoggingConsole,
    boolean_to_string as _boolean_to_string,
    list_get as _list_get,
    list_join as _list_join,
)
from typing import ClassVar as _ClassVar

__all__ = ('Described', 'Level')


class Described(metaclass=_ABCMeta):
    __slots__ = ()

    @_abstractmethod
    def describe(self, /) -> str:
        ...


class Level(Described):
    __slots__ = ('_ordinal', '_name')
    _ordinal: int
    _name: str
    low: _ClassVar['Level']
    middle: _ClassVar['Level']
    high: _ClassVar['Level']

    def __init__(self, /, ordinal: int, name: str) -> None:
        self._ordinal = ordinal
        self._name = name

    @property
    def ordinal(self, /) -> int:
        return self._ordinal

    @property
    def name(self, /) -> str:
        return self._name

    def eq(self, other: 'Level', /) -> bool:
        return self._ordinal == other._ordinal

    def __eq__(self, other: object, /) -> bool:
        return isinstance(other, Level) and self.eq(other)

    def next(self, /) -> 'Level':
        subject = self
        if subject == Level.low:
            return Level.middle
        else:
            return Level.high

    def describe(self, /) -> str:
        return f'level {self._name}'


class _Word:
    __slots__ = ('_ordinal', '_name')
    _ordinal: int
    _name: str
    none: _ClassVar['_Word']
    default: _ClassVar['_Word']
    true: _ClassVar['_Word']
    self: _ClassVar['_Word']

    def __init__(self, /, ordinal: int, name: str) -> None:
        self._ordinal = ordinal
        self._name = name

    @property
    def ordinal(self, /) -> int:
        return self._ordinal

    @property
    def name(self, /) -> str:
        return self._name

    def eq(self, other: '_Word', /) -> bool:
        return self._ordinal == other._ordinal

    def __eq__(self, other: object, /) -> bool:
        return isinstance(other, _Word) and self.eq(other)


def _say(d: Described, /) -> str:
    return d.describe()


def _act(a: _LinkStep, /) -> str:
    if a == _LinkStep.wait or a == _LinkStep.send_test:
        return f'keep {a.name}'
    elif a == _LinkStep.close:
        return 'close'
    else:
        raise BaseException('panic')


class _Side:
    __slots__ = ('_ordinal', '_name')
    _ordinal: int
    _name: str
    left: _ClassVar['_Side']
    right: _ClassVar['_Side']

    def __init__(self, /, ordinal: int, name: str) -> None:
        self._ordinal = ordinal
        self._name = name

    @property
    def ordinal(self, /) -> int:
        return self._ordinal

    @property
    def name(self, /) -> str:
        return self._name

    def eq(self, other: '_Side', /) -> bool:
        return self._ordinal == other._ordinal

    def __eq__(self, other: object, /) -> bool:
        return isinstance(other, _Side) and self.eq(other)


def _local() -> str:
    return f'{_Side.left.name} {_Side.right.ordinal}'


class _Gear:
    __slots__ = ('_ordinal', '_name')
    _ordinal: int
    _name: str
    park: _ClassVar['_Gear']
    drive: _ClassVar['_Gear']

    def __init__(self, /, ordinal: int, name: str) -> None:
        self._ordinal = ordinal
        self._name = name

    @property
    def ordinal(self, /) -> int:
        return self._ordinal

    @property
    def name(self, /) -> str:
        return self._name

    def eq(self, other: '_Gear', /) -> bool:
        return self._ordinal == other._ordinal

    def __eq__(self, other: object, /) -> bool:
        return isinstance(other, _Gear) and self.eq(other)


_console: _LoggingConsole = _LoggingConsole(__name__)
Level.low = Level(0, 'Low')
Level.middle = Level(1, 'Middle')
Level.high = Level(2, 'High')
_Word.none = _Word(0, 'None')
_Word.default = _Word(1, 'Default')
_Word.true = _Word(2, 'True')
_Word.self = _Word(3, 'Self')
_Side.left = _Side(0, 'Left')
_Side.right = _Side(1, 'Right')
_Gear.park = _Gear(0, 'Park')
_Gear.drive = _Gear(1, 'Drive')
_levels: _Sequence[Level] = (Level.high, Level.low)
_console.log(_list_join(_levels, ' ', lambda l: f'{l.name}={l.ordinal}'))
_console.log(f'{_boolean_to_string(_list_get(_levels, 1) == Level.low)} {_boolean_to_string(_list_get(_levels, 0) == Level.low)} {_boolean_to_string(_list_get(_levels, 0) != Level.low)}')
_console.log(f'{_say(Level.low)}, {_say(Level.low.next())}, {_say(Level.middle.next())}')
_console.log(f'{_act(_LinkStep.send_test)} {_act(_LinkStep.close)} {_boolean_to_string(_LinkStep.close.ends)} {_boolean_to_string(_LinkStep.wait.ends)}')
_found: _LinkStep | None = _LinkStep.from_code(1)
_missing: _LinkStep | None = _LinkStep.from_code(9)
_console.log(f"{_found.name if _found is not None else '?'} {_boolean_to_string(_missing is None)}")
_console.log(f'{_Word.none.name} {_Word.default.ordinal} {_boolean_to_string(_Word.true == _Word.self)} {_local()}')
_console.log(_boolean_to_string(_Gear.park == _Gear.drive))
