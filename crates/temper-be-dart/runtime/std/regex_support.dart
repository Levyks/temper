import 'regex.dart';

// What std's regexes run on: Dart's own `RegExp`, in its Unicode mode.
//
// Dart doesn't say where a group matched, which Temper's `Group` does. So
// each named group begins by capturing, in a lookahead, the rest of the
// text from there, under its own name and `$`, whose length says where the
// group begins.

const String _tail = r'$';

void pushCaptureName(Object? _, StringBuffer out, String name) =>
    out.write('?<$name>(?=(?<$name$_tail>[\\s\\S]*))');

void pushCodeTo(Object? _, StringBuffer out, int code, bool inSet) =>
    out.write('\\u{${code.toRadixString(16)}}');

Object compileFormatted(Object? _, String formatted) => RegExp(
      // std escapes `&`, which Python needs, but Unicode mode rejects. An
      // odd count of `\` before it has one that escapes it.
      formatted.replaceAllMapped(RegExp(r'\\+&'), (match) {
        final text = match[0]!;
        return text.length.isOdd ? text : text.substring(1);
      }),
      unicode: true,
    );

bool found(Object? _, Object compiled, String text) =>
    (compiled as RegExp).hasMatch(text);

Match? find(
  Object? _,
  Object compiled,
  String text,
  int begin,
  Object? refs,
) {
  if (begin < 0 || begin > text.length) return null;
  final matches = (compiled as RegExp).allMatches(text, begin).iterator;
  return matches.moveNext() ? _match(matches.current, text) : null;
}

Match _match(RegExpMatch match, String text) {
  final groups = <String, Group>{};
  for (final name in match.groupNames) {
    if (name.endsWith(_tail)) continue;
    final value = match.namedGroup(name);
    final tail = match.namedGroup('$name$_tail');
    if (value == null || tail == null) continue;
    final begin = text.length - tail.length;
    groups[name] = Group(name, value, begin, begin + value.length);
  }
  final full = Group('full', match[0]!, match.start, match.end);
  return Match(full, Map<String, Group>.unmodifiable(groups));
}

String replace(
  Object? _,
  Object compiled,
  String text,
  String Function(Match) replacer,
  Object? refs,
) =>
    text.replaceAllMapped(
      compiled as RegExp,
      (match) => replacer(_match(match as RegExpMatch, text)),
    );

List<String> split(Object? _, Object compiled, String text, Object? refs) =>
    List<String>.unmodifiable(text.split(compiled as RegExp));
