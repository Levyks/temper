// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:core' as core;
import 'dart:core';

import 'package:temper_core/temper_core.dart' as temper;

core.int lambda(core.int n) => (n + 1).toSigned(32);

const core.int native = 2;

final class Checked {
  final core.int end;

  const Checked(this.end);

  core.int delete() => temper.int32Mul(end, 2);

  core.int get local => (end + native).toSigned(32);
}

final class Builtins {
  final core.int hash;

  const Builtins(this.hash);

  core.int get(core.int i) => (hash + i).toSigned(32);

  core.int set(core.int i) => temper.int32Mul(i, 2);

  core.int map(core.int i) => (i + 1).toSigned(32);

  String format() => '#$hash';

  core.int get int => temper.int32Mul(hash, 10);

  core.int later() => (int + 1).toSigned(32);

  core.int init() => (hash + 3).toSigned(32);

  String print() => 'print ${init()}';
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
