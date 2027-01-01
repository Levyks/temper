// What a Dart program does with generated libraries: `functional.rs`'s
// `hosts` runs it, and `analyzes` checks it.
import 'dart:typed_data';

import 'package:async_turns/async_turns.dart' as turns;
import 'package:bytes_host/bytes_host.dart' as held;
import 'package:ports/ports.dart';
import 'package:temper_core/temper_core.dart' as temper;

// An interface, each way Dart has: a superclass and a mixin give their
// default members; `implements` takes none.
class Extending extends Port {
  @override
  String get name => 'extends';
  @override
  int read(int count) => count;
}

class Mixing with Port {
  // A field does for a getter.
  @override
  final String name = 'with';
  @override
  int read(int count) => count * 2;
}

class Implementing implements Port {
  @override
  String get name => 'implements';
  @override
  int read(int count) => 0;
  @override
  int readTwice(int count) => -1;
}

// `Buffered` only declares what it inherits, so its default comes from the
// interface that has it.
class Buffer with Port, Buffered {
  int flushed = 0;
  @override
  String get name => 'buffer';
  @override
  int read(int count) => count * 10;
  @override
  void flush() => flushed++;
}

// Exhaustive, so without a default.
String shown(Frame frame) => switch (frame) {
      Ack() => 'ack',
      Payload(:final data) => 'payload of ${data.length}',
    };

// An enum's cases are constants.
String moded(Mode mode) => switch (mode) {
      Mode.Idle => 'idle',
      Mode.Busy => 'busy',
      _ => 'other',
    };

class Echo implements Transport {
  @override
  Future<Uint8List> send(Uint8List frame) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    return Uint8List.fromList(frame.reversed.toList());
  }
}

class Down implements Transport {
  @override
  Future<Uint8List> send(Uint8List frame) async =>
      throw const FormatException('line down');
}

String hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Future<void> main() async {
  for (final port in [Extending(), Mixing(), Implementing(), Buffer()]) {
    print('${use(port)} ${isPort(port)} ${moded(modeOf(port))}');
  }
  print('${shown(Ack())}, ${Ack().describe()}');
  final payload = Payload(Uint8List(3));
  print('${shown(payload)}, ${payload.describe()}');

  print(await exchange(Echo(), 'abc'));
  print(await exchange(Down(), 'abc'));

  try {
    check(-3);
  } on PortsException catch (e) {
    print('$e; ${e.message}; ${switch (e) { Refused(:final code) => code }}');
  }
  try {
    temper.listGet(const <int>[], 0);
  } on Exception {
    print('a panic is no exception');
  } on temper.Panic catch (e) {
    print('panic: ${e.message}');
  }

  print('${refusal(-26)}, ${refusal(1)}');

  // Top-level code that no one asked to run.
  print('total $total');

  // Bytes are copied where they cross.
  final given = Uint8List.fromList([1, 2, 3]);
  held.keep(given);
  given[0] = 9;
  held.held()[1] = 9;
  print('kept ${held.heldHex()}');
  final box = held.Box(given);
  given[0] = 1;
  box.bytes[0] = 7;
  print('box ${box.hex()}');

  // Promises are futures, and generators iterables.
  final steps = <int>[];
  for (final _ in turns.ticks(3, steps.add)) {
    steps.add(-1);
  }
  print('later ${await turns.later(21)}, steps $steps');
  print('fibonacci ${turns.fibonacci().take(8).join(' ')}');
  print('sorted ${turns.orderedBy([2, 3, 1], (a, b) => b - a)}');
  print('guarded ${turns.guarded((n) => throw turns.Odd(n), 1)}');
}
