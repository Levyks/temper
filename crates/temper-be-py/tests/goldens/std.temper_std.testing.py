from collections.abc import (
    Callable as _Callable,
    MutableSequence as _MutableSequence,
    Sequence as _Sequence,
)
from temper_core import block_panics as _block_panics, list_join as _list_join
from typing import NoReturn as _NoReturn, TypeAlias as _TypeAlias

__all__ = ('PanicBlock', 'Test')

PanicBlock: _TypeAlias = _Callable[[], None]


class Test:
    __slots__ = ('_failed_on_assert', '_passing', '_awaiting', '_messages')
    _failed_on_assert: bool
    _passing: bool
    _awaiting: bool
    _messages: _MutableSequence[str]

    def __init__(self, /) -> None:
        self._failed_on_assert = False
        self._passing = True
        self._awaiting = False
        self._messages = []

    def assert_(self, success: bool, message: _Callable[[], str], /) -> None:
        if not success:
            self._passing = False
            self._messages.append(message())

    def fail(self, message: str, /) -> _NoReturn:
        self._passing = False
        self._messages.append(message)
        self._failed_on_assert = True
        raise AssertionError(str(self.messages_combined()))

    def assert_hard(self, success: bool, message: _Callable[[], str], /) -> None:
        if not success:
            self.fail(message())

    def assert_panics(self, block: PanicBlock, message: str | None = None, /) -> None:
        if message is None:
            message = 'expected a panic'
        panicked = _block_panics(block)
        if self._failed_on_assert:
            raise AssertionError(str(self.messages_combined()))
        if not panicked:
            self._passing = False
            self._messages.append(message)

    def soft_fail_to_hard(self, /) -> None:
        self.finish_awaiting()
        if self.has_unhandled_fail:
            self._failed_on_assert = True
            raise AssertionError(str(self.messages_combined()))

    @property
    def passing(self, /) -> bool:
        return self._passing

    def messages(self, /) -> _Sequence[str]:
        return tuple(self._messages)

    @property
    def failed_on_assert(self, /) -> bool:
        return self._failed_on_assert

    @property
    def has_unhandled_fail(self, /) -> bool:
        return not (self._failed_on_assert or self._passing)

    def begin_awaiting(self, /) -> None:
        self._awaiting = True

    def end_awaiting(self, failure: str | None, /) -> None:
        self._awaiting = False
        if failure is not None:
            self._passing = False
            self._messages.append(failure)

    def finish_awaiting(self, /) -> None:
        if self._awaiting and not self._failed_on_assert:
            self._awaiting = False
            self.assert_(False, lambda: 'the test still awaits a promise that nothing settles')

    def messages_combined(self, /) -> str | None:
        if not self._messages:
            return None
        else:
            return _list_join(self._messages, ', ', lambda it: it)
