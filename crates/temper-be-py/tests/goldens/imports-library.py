from collections.abc import Callable as _Callable, Sequence as _Sequence
from modules import (
    Again as _Again,
    Applies as _Applies,
    On as _On,
    Plainly as _Plainly,
    Steps as _Steps,
    sum_ as _sum_,
    via_again as _via_again,
    via_applies as _via_applies,
    via_on as _via_on,
    via_plainly as _via_plainly,
    via_steps as _via_steps,
)
from modules.core import Ratio as _Ratio, ratio_of as _ratio_of
from modules.helpers import (
    Rule as _Rule,
    Tank as _Tank,
    applied as _applied,
    base as _base,
    filled as _filled,
    rule_of as _rule_of,
    twice as _twice,
)
from modules.state import Spot as _Spot
from renamed import (
    Builtins as _Builtins,
    Checked as _Checked,
    lambda_ as _lambda_,
    native as _native,
)
from temper_core import (
    LoggingConsole as _LoggingConsole,
    boolean_to_string as _boolean_to_string,
    int_add as _int_add,
    int_mul as _int_mul,
    int_sub as _int_sub,
    list_get as _list_get,
)

__all__ = ('both', 'via_rule', 'Joined', 'Chained', 'Plain', 'OnlySteps')


def both(n: int, /) -> int:
    return _int_add(_int_add(_sum_(n), _twice(n)), _base)


def via_rule(rule: _Rule, /) -> int:
    return _applied(rule, 1)


class Joined(_Applies, _On[_Callable[[str], str]]):
    __slots__ = ('_s',)
    _s: str

    def __init__(self, /, s: str) -> None:
        self._s = s

    @property
    def s(self, /) -> str:
        return self._s

    def apply(self, f: _Callable[[str], str], /) -> str:
        return f'{f(self._s)}j'


class Chained(_Again, _Applies):
    __slots__ = ('_s',)
    _s: str

    def __init__(self, /, s: str) -> None:
        self._s = s

    @property
    def s(self, /) -> str:
        return self._s

    def apply(self, f: _Callable[[str], str], /) -> str:
        return f'{f(self._s)}c'


class Plain(_Plainly):
    __slots__ = ('_s',)
    _s: str

    def __init__(self, /, s: str) -> None:
        self._s = s

    @property
    def s(self, /) -> str:
        return self._s

    def apply(self, f: _Callable[[str], str], /) -> str:
        return f'{f(self._s)}p'


class OnlySteps(_Steps):
    __slots__ = ('_s',)
    _s: str

    def __init__(self, /, s: str) -> None:
        self._s = s

    @property
    def s(self, /) -> str:
        return self._s

    def apply(self, f: _Callable[[str], str], /) -> str:
        return f'{f(self._s)}o'


class _Barrel(_Tank):
    __slots__ = ('_name', '_size', '_level')
    _name: str
    _size: int
    _level: int

    def __init__(self, /, name: str, size: int, level: int) -> None:
        self._name = name
        self._size = size
        self._level = level

    @property
    def name(self, /) -> str:
        return self._name

    @property
    def size(self, /) -> int:
        return self._size

    @property
    def level(self, /) -> int:
        return self._level

    @level.setter
    def level(self, value: int, /) -> None:
        self._level = value

    def drain(self, /) -> int:
        self._level = _int_sub(self._level, 1)
        return self._level


class _Drum(_Tank):
    __slots__ = ('_held',)
    _held: int

    def __init__(self, /) -> None:
        self._held = 0

    @property
    def name(self, /) -> str:
        return 'd'

    @property
    def size(self, /) -> int:
        return 5

    @property
    def level(self, /) -> int:
        return self._held

    @level.setter
    def level(self, new_level: int, /) -> None:
        self._held = new_level

    def drain(self, /) -> int:
        return 0


_console: _LoggingConsole = _LoggingConsole(__name__)
_console.log(f'both {both(2)}')
_third: _Ratio = _Ratio(1, 3)
_value = f'ratio {_boolean_to_string(_third == _Ratio(3, 9))} '
_string = f'{_value}{_boolean_to_string(False if (_left := _ratio_of(2, 6)) is None else _left == _third)} '
_console.log(_string + _boolean_to_string(False if (_left2 := _ratio_of(1, 0)) is None else _left2 == _third))
_ruled_by: int = via_rule(lambda x: _int_mul(x, 5))
_console.log(f'viaRule {_ruled_by}')
_added: _Rule = _rule_of(2)
_rules: _Sequence[_Rule] = (_added, _rule_of(3))
_console.log(f'ruleOf {_added(1)} {_applied(_list_get(_rules, 1), 1)}')
_doubled: _Callable[[str], str] = lambda x: f'{x}d'
_joined: Joined = Joined('b')
_fived: str = _joined.apply(lambda x: f'{x}5')
_console.log(f'joined {_via_applies(_joined)} {_via_on(_joined, _doubled)} {_joined.apply(_doubled)} {_fived}')
_chained: Chained = Chained('c')
_console.log(f'chained {_via_again(_chained)} {_via_applies(_chained)} {_via_on(_chained, _doubled)} {_chained.apply(_doubled)}')
_plain: Plain = Plain('p')
_console.log(f'plainly {_via_plainly(_plain)} {_via_on(_plain, _doubled)} {_plain.apply(_doubled)}')
_only_steps: OnlySteps = OnlySteps('o')
_console.log(f'steps {_via_steps(_only_steps)} {_only_steps.apply(_doubled)}')
_console.log(f"filled {_filled(_Barrel('b', 8, 0))} {_filled(_Drum())}")
_checked: _Checked = _Checked(_lambda_(_native))
_console.log(f'renamed {_checked.delete()} {_checked.local} {_checked.end}')
_b: _Builtins = _Builtins(4)
_console.log(f'builtins {_b.hash} {_b.get(1)} {_b.set(3)} {_b.map(5)} {_b.format()} {_b.int_} {_b.later()}')
_console.log(_b.print())
_spread = _Spot(3, 4)
_far: _Spot = _Spot(9, _spread.y)
_console.log(f'spot far {_far.x} {_far.y}')
