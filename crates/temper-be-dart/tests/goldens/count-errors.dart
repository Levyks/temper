// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class CountException extends temper.TemperException {}

final class BadCount extends CountException {
  final String text;

  BadCount(this.text);

  @override
  String get message => 'bad count (text: $text)';
}

/// Throws a [BadCount].
int parseCount(String text) {
  if (text == 'zero') {
    return 0;
  } else if (text == 'two') {
    return 2;
  } else {
    throw BadCount(text);
  }
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
