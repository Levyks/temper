# Async functions

An `async` function gives a promise at once, and its body, which may
`await`, runs in a later turn. Its value, or what it returns, completes
the promise, and a bubble that leaves it breaks the promise.

    export interface Port {
      public ask(n: Int): Promise<Int>;
    }

A method may be `async`, whatever it implements, and use `this`:

    export class Doubler() extends Port {
      public var calls: Int = 0;
      public async ask(n: Int): Promise<Int> {
        calls += 1;
        if (n < 0) { bubble() }
        n * 2
      }
    }

    export async let askTwice(port: Port, n: Int): Promise<Int> {
      let first = await port.ask(n);
      await port.ask(first)
    }

Every branch returns, some before any `await`:

    async let describe(port: Port, n: Int): Promise<String> {
      if (n == 0) { return "zero"; }
      let r = await port.ask(n) orelse -1;
      if (r < 0) {
        return "failed";
      } else {
        return "got ${r}";
      }
    }

One branch returns, and another gives the value:

    sealed interface Source {}
    class Fixed(public n: Int) extends Source {}
    class Asked(public n: Int) extends Source {}

    async let read(source: Source, port: Port): Promise<Int> {
      when (source) {
        is Asked -> do { return await port.ask(source.n); }
        is Fixed -> source.n;
      }
    }

An `await` in a loop, and a generic function:

    async let total(port: Port): Promise<Int> {
      var sum = 0;
      for (var i = 0; i < 4; i += 1) {
        if (i == 2) { continue; }
        let one = await port.ask(i);
        sum += one;
      }
      sum
    }

    async let later<T extends AnyValue>(x: T): Promise<T> { x }

One block awaits them all, so what's logged is in order on every
backend:

    let doubler = new Doubler();
    async { (): GeneratorResult<Empty> extends GeneratorFn =>
      console.log("twice ${await askTwice(doubler, 3) orelse -1}");
      console.log("fails ${await askTwice(doubler, -3) orelse -1}");
      console.log(await describe(doubler, 0) orelse "?");
      console.log(await describe(doubler, 1) orelse "?");
      console.log(await describe(doubler, -1) orelse "?");
      console.log("asked ${await read(new Asked(5), doubler) orelse -1}");
      console.log("fixed ${await read(new Fixed(5), doubler) orelse -1}");
      console.log("total ${await total(doubler) orelse -1}");
      console.log(await later("later") orelse "?");
      console.log("calls ${doubler.calls}");
    }

```log
twice 12
fails -1
zero
got 2
failed
asked 10
fixed 5
total 8
later
calls 9
```
