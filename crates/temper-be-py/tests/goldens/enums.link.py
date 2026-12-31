from typing import ClassVar as _ClassVar

__all__ = ('LinkStep',)


class LinkStep:
    __slots__ = ('_ordinal', '_name')
    _ordinal: int
    _name: str
    wait: _ClassVar['LinkStep']
    send_test: _ClassVar['LinkStep']
    close: _ClassVar['LinkStep']

    def __init__(self, /, ordinal: int, name: str) -> None:
        self._ordinal = ordinal
        self._name = name

    @property
    def ordinal(self, /) -> int:
        return self._ordinal

    @property
    def name(self, /) -> str:
        return self._name

    def eq(self, other: 'LinkStep', /) -> bool:
        return self._ordinal == other._ordinal

    def __eq__(self, other: object, /) -> bool:
        return isinstance(other, LinkStep) and self.eq(other)

    @property
    def ends(self, /) -> bool:
        return self == LinkStep.close

    @staticmethod
    def from_code(code: int, /) -> 'LinkStep | None':
        if code == 0:
            return LinkStep.wait
        elif code == 1:
            return LinkStep.send_test
        elif code == 2:
            return LinkStep.close
        else:
            return None


LinkStep.wait = LinkStep(0, 'Wait')
LinkStep.send_test = LinkStep(1, 'SendTest')
LinkStep.close = LinkStep(2, 'Close')
