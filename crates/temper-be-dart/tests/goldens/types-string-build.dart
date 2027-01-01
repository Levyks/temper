// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class StringBuilderOwner {
  final StringBuffer builder;

  const StringBuilderOwner(this.builder);
}

String spaced(StringBuffer b, String s) {
  b.write(' ');
  return s;
}

final class Joiner {
  final StringBuffer parts;
  int _count;

  Joiner(this.parts) : _count = 0;

  String _separated(String s) {
    if (_count > 0) {
      parts.write(', ');
    }
    _count = (_count + 1).toSigned(32);
    return s;
  }

  void add(String s) {
    parts.write(_separated(s));
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final builder = StringBuffer();
  builder.write('Hi ');
  temper.appendCodePoint(builder, 127759);
  final source = 'Wow!! Neato!';
  final int bangIndex = temper.stringStep(source, 0, 3);
  final int spaceIndex = temper.stringStep(source, bangIndex, 2);
  temper.appendBetween(builder, source, bangIndex, spaceIndex);
  final String built = builder.toString();
  builder.write('\n');
  builder.write(built);
  print(builder.toString());
  try {
    temper.appendCodePoint(builder, 1114112);
  } on temper.InvalidCodePoint {
    print('High code blocked.');
  }
  try {
    temper.appendCodePoint(builder, 55296);
  } on temper.InvalidCodePoint catch (e) {
    print('Surrogate blocked: ${temper.errorMessage(e)}.');
  }
  print(builder.toString());
  builder.clear();
  builder.write('Back to square zero.');
  print(builder.toString());
  builder.clear();
  builder.write('a??=b??/c??>d???e');
  final String marks = builder.toString();
  print(marks);
  print('Same: ${marks == 'a??=b??/c??>d???e'}');
  builder.clear();
  builder.write('??');
  try {
    temper.appendCodePoint(builder, 1);
  } on temper.InvalidCodePoint {
    print('No U+1.');
  }
  builder.write('0');
  try {
    temper.appendCodePoint(builder, 8364);
  } on temper.InvalidCodePoint {
    print('No euro.');
  }
  builder.write('1');
  print('Digits after escapes: ${builder.toString() == '??\u{1}0€1'}');
  final owner = StringBuilderOwner(StringBuffer());
  owner.builder.write('Hi from inside.');
  print(owner.builder.toString());
  builder.clear();
  builder.write('a');
  builder.write(spaced(builder, 'b'));
  final cd = 'cd';
  temper.appendBetween(builder, spaced(builder, cd), 0, cd.length);
  print('[${builder.toString()}]');
  final joiner = Joiner(StringBuffer());
  joiner.add('x');
  joiner.add('y');
  joiner.add('z');
  print('[${joiner.parts.toString()}]');
}
