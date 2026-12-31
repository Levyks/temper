# `std/cancellation`: asking async work to stop

```temper
let { CancelSource, CancelToken, cancellable } = import("std/cancellation");
```

Cancellation is cooperative. A `CancelSource` says when work should stop,
and whoever holds its token looks at it, or is called back, and stops in
its own way. Nothing is interrupted.

```temper
let { CancelSource, cancellable } = import("std/cancellation");

let source = new CancelSource();
let reply = new PromiseBuilder<Int>(); // Nothing ever completes it.

async { (): GeneratorResult<Empty> extends GeneratorFn =>
  let n = await cancellable(reply.promise, source.token) orelse -1;
  console.log("${n} ${source.token.isCancelled}"); //!outputs "-1 true"
}
async { (): GeneratorResult<Empty> extends GeneratorFn =>
  source.cancel();
}
// ✅
```

| Member | What it does |
|---|---|
| `new CancelSource()` | A source whose token isn't cancelled yet |
| `CancelSource.token` | Its token, to pass to the work |
| `CancelSource.cancel()` | Cancels the token, calling its callbacks in order; again, does nothing |
| `CancelToken.isCancelled` | Whether it was cancelled; once true, it stays true |
| `CancelToken.onCancel(f)` | Calls `f` once, on cancellation, or at once if already cancelled; gives a `CancelRegistration` |
| `CancelToken.check()` | Bubbles if cancelled |
| `CancelRegistration.remove()` | Forgets the callback, if it wasn't called yet |
| `cancellable(promise, token)` | A promise that settles as `promise` does, or breaks on cancellation, whichever is first |

`cancellable` ends only the wait: the work that would settle the promise
goes on, so pass that work the token too, if it takes one. It needn't
settle its promise: Python and C# programs, which wait for all async work
before they exit, wait for it only until the token is cancelled, unless
another block still awaits it. A broken promise doesn't say why, but
`token.isCancelled` does.

`CancelToken` is an interface, so host code can implement it over its
language's own, as an `AbortSignal` or a `CancellationToken`. As with
any Temper object that changes, call `cancel()` from Temper code, or from
the thread that runs it. std has no clock yet, so for a timeout, have a
host timer do that.

Source: [cancellation.temper.md](../../lib/std/cancellation/cancellation.temper.md).
