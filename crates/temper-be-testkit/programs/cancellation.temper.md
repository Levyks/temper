# Cancellation

std's `cancellation`: a token's callbacks, in order, once each, and not
those removed; `check`; and `cancellable`, whose promise settles first by
its value or by cancellation. What it waited for settles in the end, as
Python waits for every block before it exits.

    let { CancelSource, CancelToken, Cancelled, cancellable } = import("std/cancellation");

    let source = new CancelSource();
    let token = source.token;
    console.log("cancelled ${token.isCancelled}");
    token.onCancel { console.log("one"); };
    let gone = token.onCancel { console.log("not shown"); };
    token.onCancel {
      console.log("three ${token.isCancelled}");
      token.onCancel { console.log("nested, at once"); };
    };
    gone.remove();
    gone.remove();

    let checked(token: CancelToken): String {
      do {
        token.check();
        "goes on"
      } catch (e) { "stops: ${e.message}" }
    }
    console.log(checked(token));

Why the wait ended, cancelled or not:

    sealed interface PortError extends Error {}
    class PortLost(public port: Int) extends PortError {}

    async let lost(): Promise<Int> { throw new PortLost(3) }

    async let why(p: Promise<Int>): Promise<String> {
      do { "gave ${await p}" } catch (e) {
        let cause = e.cause;
        when (cause) {
          is Cancelled -> "was cancelled";
          is PortLost -> "lost port ${cause.port}";
          else -> "no reason";
        }
      }
    }

    let quick = new PromiseBuilder<Int>();
    let slow = new PromiseBuilder<Int>();
    let stuck = new PromiseBuilder<Int>();
    let other = new CancelSource();
    async { (): GeneratorResult<Empty> extends GeneratorFn =>
      console.log("quick ${await cancellable(quick.promise, other.token) orelse -1}");
      console.log("stuck ${await cancellable(stuck.promise, token) orelse -1}");
      console.log("slow ${await cancellable(slow.promise, token) orelse -1}");
      console.log(await why(cancellable(slow.promise, token)) orelse "?");
      console.log(await why(cancellable(lost(), other.token)) orelse "?");
    }
    async { (): GeneratorResult<Empty> extends GeneratorFn =>
      quick.complete(1);
      let got = await quick.promise orelse 0;
      console.log("got ${got}");
      source.cancel();
      source.cancel();
      console.log(checked(token));
      token.onCancel { console.log("late, at once"); };
      slow.complete(9);
      stuck.complete(9);
    }

```log
cancelled false
goes on
got 1
one
three true
nested, at once
stops: cancelled
late, at once
quick 1
stuck -1
slow -1
was cancelled
lost port 3
```
