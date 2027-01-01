// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;

String toHex(Uint8List b) {
  final out = StringBuffer();
  var i = 0;
  while (i < b.length) {
    final int v = temper.bytesGetU8(b, i);
    if (v < 16) {
      out.write('0');
    }
    out.write(temper.intToString(v, 16));
    i = (i + 1).toSigned(32);
  }
  return out.toString();
}

late Uint8List _kept;

Uint8List get kept {
  $init();
  return _kept;
}

set kept(Uint8List value) {
  $init();
  _kept = value;
}

void keepInner(Uint8List data) {
  kept = data;
}

void keep(Uint8List data) {
  $init();
  keepInner(temper.bytesCopy(data));
}

void keepMaybeInner(Uint8List? data) {
  if (data != null) {
    kept = data;
  }
}

void keepMaybe(Uint8List? data) {
  $init();
  keepMaybeInner(data == null ? null : temper.bytesCopy(data));
}

Uint8List heldInner() => kept;

Uint8List held() {
  $init();
  return temper.bytesCopy(heldInner());
}

Uint8List? heldIfInner(bool present) {
  if (present) {
    return kept;
  } else {
    return null;
  }
}

Uint8List? heldIf(bool present) {
  $init();
  final Uint8List? value = heldIfInner(present);
  return value == null ? null : temper.bytesCopy(value);
}

String heldHex() {
  $init();
  return toHex(kept);
}

final class Box {
  late final Uint8List _stored;

  Box(Uint8List data) {
    data = temper.bytesCopy(data);
    _stored = data;
  }

  Uint8List get bytesInner => _stored;

  Uint8List get bytes => temper.bytesCopy(bytesInner);

  String hex() => toHex(_stored);
}

Uint8List same(Uint8List data) {
  $init();
  return data;
}

String decoded(Uint8List data) {
  $init();
  String strict;
  try {
    strict = temper.stringFromUtf8(data);
  } on temper.InvalidUtf8 {
    strict = 'invalid';
  }
  return '$strict ${temper.stringFromUtf8Lossy(data)}';
}

late List<Uint8List> _keptList;

List<Uint8List> get keptList {
  $init();
  return _keptList;
}

set keptList(List<Uint8List> value) {
  $init();
  _keptList = value;
}

void keepAllInner(List<Uint8List> parts) {
  keptList = parts;
}

void keepAll(List<Uint8List> parts) {
  $init();
  keepAllInner(
    temper.listMap(parts, (Uint8List element) => temper.bytesCopy(element)),
  );
}

String keptAllHex() {
  $init();
  return temper.listJoin(keptList, ',', (Uint8List b) => toHex(b));
}

final class Packet {
  late final Uint8List _payloadStored;

  Packet(Uint8List payload) {
    payload = temper.bytesCopy(payload);
    _payloadStored = payload;
  }

  Uint8List get payload => temper.bytesCopy(_payloadStored);
}

abstract mixin class Sink {
  void take(Uint8List data);
}

void feed(Sink sink) {
  $init();
  sink.take(temper.bytesCopy(kept));
}

int counted(int one) {
  var n = 0;
  int next() {
    n = (n + 1).toSigned(32);
    return n;
  }
  return (n + temper.int32Div(next(), one)).toSigned(32);
}

sealed class CountException extends temper.TemperException {}

final class TooMany extends CountException {
  @override
  String get message => 'too many';
}

int thrown() {
  var n = 0;
  int next() {
    n = (n + 1).toSigned(32);
    if (n > 9) {
      throw TooMany();
    }
    return n;
  }
  final int int32 = n;
  int t1;
  try {
    t1 = next();
  } on CountException {
    t1 = 0;
  }
  return (int32 + t1).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Uint8List bytes = temper.bytesFromHex('0102');
  _kept = temper.BytesBuilder().toBytes();
  _keptList = const <Uint8List>[];
  keepInner(bytes);
  final box = Box(heldInner());
  final string = '${heldHex()} ${box.hex()} ';
  final Uint8List? subject = heldIfInner(true);
  print('$string${(subject == null ? box.bytesInner : subject).length}');
  print('${counted(1)}');
  print('${thrown()}');
}
