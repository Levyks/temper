"""What `await_safe_to_exit` waits for around `follow_promise`, which
std/cancellation's `cancellable` waits with, for `functional.rs`'s
`exit_waits_for_what_still_matters`. Each wait here has a limit, so a
wrong count fails instead of hanging."""

import sys
import threading
from concurrent.futures import Future
from typing import Any

import temper_core as core


def exits(seconds: float) -> bool:
    "Whether await_safe_to_exit returns within some seconds."
    waiting = threading.Thread(target=core.await_safe_to_exit, daemon=True)
    waiting.start()
    waiting.join(seconds)
    return not waiting.is_alive()


def check(what: str, ok: bool) -> None:
    if not ok:
        print("failed:", what, flush=True)
        sys.exit(1)


def settle_elsewhere(p: "Future[int]", value: int) -> None:
    "Settles a promise on a thread of its own, as a host's I/O does."
    thread = threading.Thread(target=core.complete_promise, args=(p, value))
    thread.start()
    thread.join()


# A wait that isn't abandoned counts, and gives the promise's value.
promise: "Future[int]" = core.new_unbound_promise()
result: "Future[int]" = core.new_unbound_promise()
core.follow_promise(promise, result)
check("an unsettled wait counts", not exits(0.3))
settle_elsewhere(promise, 1)
check("it gives the value", result.result(timeout=10) == 1)
check("a settled wait is done", exits(10))

# An abandoned one doesn't, nor does its promise.
promise = core.new_unbound_promise()
result = core.new_unbound_promise()
core.follow_promise(promise, result)
core.break_promise(result)
check("an abandoned wait lets go", exits(10))

# Its promise settling late isn't taken off the count again, so what's
# started since still counts.
other: "Future[int]" = core.new_unbound_promise()
settle_elsewhere(promise, 2)
check("a late settle takes nothing off", not exits(0.3))
settle_elsewhere(other, 3)
check("the other promise settles", exits(10))

# A block that awaits an abandoned promise counts itself, and resumes.
promise = core.new_unbound_promise()
result = core.new_unbound_promise()
got = []


def block(do_await: Any) -> Any:
    got.append((yield do_await(promise)))


core.async_launch(core.adapt_generator_factory(block))
core.follow_promise(promise, result)
core.break_promise(result)
check("another block's wait counts", not exits(0.3))
settle_elsewhere(promise, 4)
check("that block ends", exits(10))
check("it got the value", got == [4])

# Many at once, settled and abandoned by threads that race.
pairs = [(core.new_unbound_promise(), core.new_unbound_promise()) for _ in range(500)]
for p, r in pairs:
    core.follow_promise(p, r)
threads = [
    threading.Thread(target=lambda: [core.complete_promise(p, 5) for p, _ in pairs]),
    threading.Thread(target=lambda: [core.break_promise(r) for _, r in pairs]),
]
for thread in threads:
    thread.start()
for thread in threads:
    thread.join()
check("races end", exits(10))
last: "Future[int]" = core.new_unbound_promise()
check("races leave the count right", not exits(0.3))
core.complete_promise(last, 6)
check("all is done", exits(10))
print("ok")
