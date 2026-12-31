# Cancellation

Asking async work to stop. Cancellation is cooperative: a `CancelSource`
says when, and whoever holds its token looks at it, or is called back,
and stops in its own way. Nothing is interrupted.

```temper inert
let { CancelSource, CancelToken, cancellable } = import("std/cancellation");
```

## Cancelled

*Cancelled* says work stopped because it was asked to.

    export sealed interface CancelError extends Error {}
    export class Cancelled extends CancelError {}

## CancelCallback

*CancelCallback* is what a token calls when it's cancelled.

    @fun export interface CancelCallback(): Void;

## CancelToken

*CancelToken* says whether work was asked to stop. Functions that may
take a while take one as a parameter. It's an interface, so host code can
give one made from its language's own kind, as an `AbortSignal` or a
`CancellationToken`.

    export interface CancelToken {
      /** Whether cancellation was asked for. Once true, it stays true. */
      public get isCancelled(): Boolean;

      /**
       * Calls `callback` once, when cancellation is asked for, or at once
       * if it already was. Remove the result once the callback has no more
       * use, so that a long-lived token doesn't keep it.
       */
      public onCancel(callback: CancelCallback): CancelRegistration;

      /** Throws *Cancelled* if cancellation was asked for. */
      public check(): Void throws Cancelled {
        if (isCancelled) { throw new Cancelled(); }
      }
    }

## CancelRegistration

*CancelRegistration* is a callback's place on a token.

    export interface CancelRegistration {
      /**
       * Forgets the callback, if it wasn't called yet. Removing it again
       * does nothing.
       */
      public remove(): Void;
    }

## CancelSource

*CancelSource* asks for cancellation. Whoever starts the work keeps the
source, and passes only its `token` on, so the work can't cancel others.

    export class CancelSource {
      private let state: SourceToken = new SourceToken();

      /** The token that `cancel` cancels: the same one each time. */
      public get token(): CancelToken { state }

      /**
       * Asks for cancellation, calling the token's callbacks before it
       * returns, in the order they were added. Again, it does nothing.
       */
      public cancel(): Void { state.cancel(); }
    }

## cancellable

*cancellable* gives a promise that settles as `promise` does, or breaks
once `token` is cancelled, whichever is first. The
[snippet/type/BrokenPromise] that `await` throws has as its cause a
*Cancelled*, or what broke `promise`.

Only the wait ends: what would have settled `promise` still runs, so give
it the token too, if it takes one. Until `promise` settles, a block keeps
waiting for it, which a host that waits for all async work before it
exits, as Python's `await_safe_to_exit`, waits for too.

    export let cancellable<T extends AnyValue>(
      promise: Promise<T>,
      token: CancelToken,
    ): Promise<T> {
      let result = new PromiseBuilder<T>();
      var settled = false;
      let registration = token.onCancel { (): Void =>
        if (!settled) {
          settled = true;
          result.breakWith(new Cancelled());
        }
      };
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        do {
          let value = await promise;
          if (!settled) {
            settled = true;
            result.complete(value);
          }
        } catch (e) {
          if (!settled) {
            settled = true;
            result.breakWith(e);
          }
        };
        registration.remove();
      }
      result.promise
    }

## Implementation

A source's token, with its callbacks by number, so that one can be
removed without comparing functions.

    class SourceToken extends CancelToken {
      private var cancelled: Boolean = false;
      private var nextId: Int = 0;
      private let callbacks: MapBuilder<Int, CancelCallback> = new MapBuilder<Int, CancelCallback>();

      public get isCancelled(): Boolean { cancelled }

      public onCancel(callback: CancelCallback): CancelRegistration {
        let id = nextId;
        nextId += 1;
        if (cancelled) {
          callback();
        } else {
          callbacks[id] = callback;
        }
        new SourceRegistration(this, id)
      }

      public forget(id: Int): Void {
        callbacks.remove(id) orelse void;
      }

      public cancel(): Void {
        if (cancelled) { return; }
        cancelled = true;
        // Taken first, as a callback may add or remove others. One added
        // now is called at once; one removed now isn't called.
        for (let id of callbacks.keys().toList()) {
          let callback = callbacks.getOr(id, noCallback);
          callbacks.remove(id) orelse void;
          callback();
        }
      }
    }

    let noCallback: CancelCallback = fn { };

    class SourceRegistration(
      private token: SourceToken,
      private id: Int,
    ) extends CancelRegistration {
      public remove(): Void { token.forget(id); }
    }
