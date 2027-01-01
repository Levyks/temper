// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/regex.dart' as regex;

late final regex.Regex _commaItemStartRegex;

regex.Regex get commaItemStartRegex {
  $init();
  return _commaItemStartRegex;
}

String bulletizeList(String text) {
  $init();
  final String replaced =
      commaItemStartRegex.replace(text, (regex.Match match) => '\n- ');
  return temper.stringSlice(
    replaced,
    temper.stringNext(replaced, 0),
    replaced.length,
  );
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _commaItemStartRegex = regex.Sequence(
    temper.listOf(
      <regex.RegexNode>[
        regex.Or(
          temper.listOf(<regex.RegexNode>[regex.Begin, regex.CodePoints(',')]),
        ),
        regex.Repeat(regex.Space, 0, null, false),
      ],
    ),
  ).compiled();
  print(bulletizeList('apples, bananas, cherries'));
}
