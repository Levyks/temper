// Times the generated `bytes` benchmarks against hand-written Dart doing
// the same work, for temper-be-dart's `bytes_benchmarks` test, which puts
// the generated packages beside this file. Each round runs every workload
// once each way, alternating which goes first, so background load hits
// both alike; it prints each round's milliseconds, then each workload's
// median per side and their ratio.
import 'dart:convert';
import 'dart:typed_data';

import 'package:bytesbench/bytesbench.dart' as temper;

const rounds = 9;
const size = 1 << 20;
const records = size ~/ 7;
const f32s = size ~/ 4;

int handSumI32Le(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  var sum = 0;
  for (var i = 0; i + 3 < bytes.length; i += 4) {
    sum = (sum + view.getInt32(i, Endian.little)).toSigned(32);
  }
  return sum;
}

int handSumU32Le(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  var sum = 0;
  for (var i = 0; i + 3 < bytes.length; i += 4) {
    sum += view.getUint32(i, Endian.little);
  }
  return sum;
}

double handSumF64Le(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  var sum = 0.0;
  for (var i = 0; i + 7 < bytes.length; i += 8) {
    sum += view.getFloat64(i, Endian.little);
  }
  return sum;
}

int handSumI64Le(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  var sum = 0;
  for (var i = 0; i + 7 < bytes.length; i += 8) {
    sum += view.getInt64(i, Endian.little);
  }
  return sum;
}

int handAppendUtf8s(String s, int times) {
  final out = BytesBuilder(copy: false);
  for (var i = 0; i < times; i++) {
    out.add(utf8.encode(s));
  }
  return out.takeBytes().length;
}

int handBuildRecords(int count) {
  final out = Uint8List(count * 7);
  final view = ByteData.sublistView(out);
  var at = 0;
  for (var i = 0; i < count; i++) {
    out[at] = i;
    view.setUint16(at + 1, i);
    view.setInt32(at + 3, i, Endian.little);
    at += 7;
  }
  return out.length;
}

int handBuildF32s(int count) {
  final out = Uint8List(count * 4);
  final view = ByteData.sublistView(out);
  for (var i = 0; i < count; i++) {
    view.setFloat32(i * 4, i * 0.1, Endian.little);
  }
  return out.length;
}

int handUtf8RoundTrips(String s, int times) {
  var total = 0;
  for (var i = 0; i < times; i++) {
    total += utf8.encode(utf8.decode(utf8.encode(s))).length;
  }
  return total;
}

(double, Object?) timed(Object? Function() work) {
  final watch = Stopwatch()..start();
  final value = work();
  return (watch.elapsedMicroseconds / 1000, value);
}

double median(List<double> times) => ([...times]..sort())[times.length ~/ 2];

String shown(List<double> times) =>
    times.map((t) => t.toStringAsFixed(2)).join(' ');

void main() {
  final input = Uint8List.fromList([
    for (var i = 0; i < size; i++) (i * 31 + 7) & 0xff,
  ]);
  final text = 'Temper é€\u{1f600} ' * 4096;
  final valid = utf8.encode('Temper é€\u{1f600} ' * 61680);
  // Every fourth byte 0xFF, which no UTF-8 has, so each is one U+FFFD in
  // every decoder.
  final invalid = Uint8List.fromList([
    for (var i = 0; i < size; i++) i % 4 == 3 ? 0xff : 0x41 + i % 26,
  ]);
  // Halves, so every f64 is finite and the sums agree.
  final halves = Uint8List(size);
  final view = ByteData.sublistView(halves);
  for (var i = 0; i + 7 < size; i += 8) {
    view.setFloat64(i, (i ~/ 8) * 0.5, Endian.little);
  }
  const lossy = Utf8Decoder(allowMalformed: true);

  final workloads = <(String, Object? Function(), Object? Function())>[
    (
      'typed reads, i32',
      () => temper.sumI32Le(input),
      () => handSumI32Le(input)
    ),
    (
      'typed reads, u32 as int64',
      () => temper.sumU32Le(input),
      () => handSumU32Le(input)
    ),
    // Both sides are Temper's: `Int64` bits against `Int` bits.
    (
      'CRC-32, Int64 against Int',
      () => temper.crc32Int64(input),
      () => temper.crc32Int(input)
    ),
    (
      'largest u32, Int64 against Int',
      () => temper.maxU32Int64(input),
      () => temper.maxU32Int(input)
    ),
    (
      'typed reads, f64',
      () => temper.sumF64Le(halves),
      () => handSumF64Le(halves)
    ),
    (
      'typed reads, i64',
      () => temper.sumI64Le(input),
      () => handSumI64Le(input)
    ),
    (
      'utf-8 appends',
      () => temper.appendUtf8s(text, 64),
      () => handAppendUtf8s(text, 64)
    ),
    (
      'an export that only reads 1 MiB',
      () => temper.lengthOf(input),
      () => input.length
    ),
    (
      'an export that stores 1 MiB',
      () => temper.storeLength(input),
      () => input.length
    ),
    (
      'builder appends',
      () => temper.buildRecords(records).length,
      () => handBuildRecords(records)
    ),
    (
      'f32 appends',
      () => temper.buildFloats(f32s).length,
      () => handBuildF32s(f32s)
    ),
    (
      'utf-8 round trips',
      () => temper.utf8RoundTrips(text, 64),
      () => handUtf8RoundTrips(text, 64)
    ),
    (
      'lossy decode, 1 MiB valid',
      () => temper.decodeLossy(valid),
      () => lossy.convert(valid)
    ),
    (
      'lossy decode, 1 MiB 25% invalid',
      () => temper.decodeLossy(invalid),
      () => lossy.convert(invalid)
    ),
    (
      'base64 round trip, 1 MiB',
      () => temper.base64RoundTrip(input),
      () => base64.decode(base64.encode(input)).length
    ),
  ];

  for (final (name, ours, hand) in workloads) {
    // Once each to warm up, and to check that both give the same value.
    final (_, a) = timed(ours);
    final (_, b) = timed(hand);
    if (a != b) {
      throw StateError('$name: Temper gave $a, hand-written $b');
    }
    final ourTimes = <double>[], handTimes = <double>[];
    for (var round = 0; round < rounds; round++) {
      if (round.isEven) {
        ourTimes.add(timed(ours).$1);
        handTimes.add(timed(hand).$1);
      } else {
        handTimes.add(timed(hand).$1);
        ourTimes.add(timed(ours).$1);
      }
    }
    final t = median(ourTimes), h = median(handTimes);
    print('$name: temper ms ${shown(ourTimes)}');
    print('$name: hand ms ${shown(handTimes)}');
    print('$name: median temper ${t.toStringAsFixed(2)} '
        'hand ${h.toStringAsFixed(2)} ratio ${(t / h).toStringAsFixed(2)}');
  }
}
