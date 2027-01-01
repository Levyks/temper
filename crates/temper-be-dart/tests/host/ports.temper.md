# Ports

What host code in Dart, `host.dart`, uses as its own: interfaces that it
implements each way Dart has, a `sealed` interface and an enum that it
switches over, and what it awaits.

    export interface Port {
      public get name(): String;
      public read(count: Int): Int;
      public readTwice(count: Int): Int { read(count) + read(count) }
    }

One that inherits `Port`'s members and adds one:

    export interface Buffered extends Port {
      public flush(): Void;
    }

    export let use(port: Port): String { "${port.name} ${port.read(3)} ${port.readTwice(3)}" }
    export let isPort(x: AnyValue): Boolean { x is Port }

A sealed interface, one member of it its own default:

    export sealed interface Frame {
      public get size(): Int;
      public describe(): String { "${size} bytes" }
    }
    export class Ack() extends Frame {
      public get size(): Int { 0 }
      public describe(): String { "ack" }
    }
    export class Payload(public data: Bytes) extends Frame {
      public get size(): Int { data.length }
    }

    export enum Mode { Idle, Busy }
    export let modeOf(port: Port): Mode { if (port.read(1) == 0) { Mode.Idle } else { Mode.Busy } }

A transport whose host answers later, or fails:

    export interface Transport {
      public send(frame: Bytes): Promise<Bytes>;
    }

    export sealed interface PortsError extends Error {}
    export class Refused(public code: Int) extends PortsError {}

    export let exchange(transport: Transport, text: String): Promise<String> {
      let done = new PromiseBuilder<String>();
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        do {
          let reply = await transport.send(text.toUtf8());
          let said = String.fromUtf8(reply) orelse "not text";
          done.complete(said);
        } catch (e) {
          done.complete("broken: ${e.cause?.message ?? "no cause"}");
        }
      }
      done.promise
    }

    export let check(code: Int): Int throws Refused {
      if (code < 0) { throw new Refused(code) }
      code
    }

A local that a handler gives its value, which Dart no longer knows isn't
null in a function literal, though a check around it says so:

    export let refusal(code: Int): String {
      let refused: Int? = do { check(code); null } catch (e) { e.code };
      if (refused == null) { return "fine"; }
      let said = new ListBuilder<Int>();
      said.add(1);
      said.join("", fn (i: Int): String { "refused ${(refused + i).toString(16)}" })
    }

A value made by top-level code that does more, which runs by itself when
host code first asks for the value:

    let seen = new ListBuilder<Int>();
    seen.add(1);
    seen.add(2);
    export let total: Int = seen[0] + seen[1];
