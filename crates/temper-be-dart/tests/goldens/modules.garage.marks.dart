// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;

final Uint8List bytes = temper.bytesFromHex('010203');
final Uint8List magic = bytes;

bool isMagic(Uint8List bytes) => temper.bytesEqual(bytes, magic);

/// Does nothing: this module's top-level code only makes values.
void $init() {}
