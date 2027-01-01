import 'errors.dart';

// String indices are UTF-16 offsets, as Dart's own.

/// The code point at [i], or null past either end.
int? _codeAt(String s, int i) {
  if (i < 0 || i >= s.length) return null;
  final unit = s.codeUnitAt(i);
  if (unit & 0xFC00 == 0xD800 && i + 1 < s.length) {
    final next = s.codeUnitAt(i + 1);
    if (next & 0xFC00 == 0xDC00) {
      return 0x10000 + ((unit & 0x3FF) << 10) + (next & 0x3FF);
    }
  }
  return unit;
}

/// Compares strings by code point, where Dart's `compareTo` compares
/// UTF-16 units: -1, 0, or 1.
int compareStrings(String a, String b) {
  final shorter = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < shorter; i++) {
    final x = a.codeUnitAt(i);
    final y = b.codeUnitAt(i);
    if (x != y) {
      // A surrogate is part of a code point past every other unit's.
      final high = x & 0xF800 == 0xD800;
      if (high != (y & 0xF800 == 0xD800)) return high ? 1 : -1;
      return x < y ? -1 : 1;
    }
  }
  return a.length.compareTo(b.length);
}

int _scalar(int code) =>
    code < 0 || code > 0x10FFFF || (code >= 0xD800 && code <= 0xDFFF)
        ? throw InvalidCodePoint()
        : code;

String stringFromCodePoint(int code) => String.fromCharCode(_scalar(code));

String stringFromCodePoints(List<int> codes) {
  codes.forEach(_scalar);
  return String.fromCharCodes(codes);
}

/// The code point at [index]; panics at the end or past it.
int stringGet(String s, int index) =>
    _codeAt(s, index) ?? indexOutOfBounds(index, s.length);

bool stringHasIndex(String s, int index) => index < s.length;

int stringCountBetween(String s, int begin, int end) {
  var count = 0;
  for (var i = begin < 0 ? 0 : begin; i < end;) {
    final code = _codeAt(s, i);
    if (code == null) break;
    count++;
    i += code >= 0x10000 ? 2 : 1;
  }
  return count;
}

bool stringHasAtLeast(String s, int begin, int end, int minCount) {
  final from = begin.clamp(0, s.length);
  final to = end.clamp(from, s.length);
  final units = to - from;
  if (units < minCount) return false;
  if (units >= minCount * 2) return true;
  var count = 0;
  for (var i = from; i < to && count < minCount; count++) {
    i += _codeAt(s, i)! >= 0x10000 ? 2 : 1;
  }
  return count >= minCount;
}

int stringNext(String s, int index) {
  final code = _codeAt(s, index);
  final at = index.clamp(0, s.length);
  return code == null ? at : at + (code >= 0x10000 ? 2 : 1);
}

int stringPrev(String s, int index) {
  final at = index.clamp(0, s.length);
  if (at == 0) return 0;
  return at > 1 && _codeAt(s, at - 2)! >= 0x10000 ? at - 2 : at - 1;
}

int stringStep(String s, int index, int by) {
  var at = index;
  for (var n = by.abs(); n > 0; n--) {
    final next = by > 0 ? stringNext(s, at) : stringPrev(s, at);
    if (next == at) break;
    at = next;
  }
  return at;
}

/// The string between two indices, which the string's bounds clamp.
String stringSlice(String s, int begin, int end) {
  final from = begin.clamp(0, s.length);
  return s.substring(from, end.clamp(from, s.length));
}

/// Where [target] first is from [start], or -1.
int stringIndexOf(String s, String target, [int? start]) {
  final from = start ?? 0;
  return from > s.length ? -1 : s.indexOf(target, from < 0 ? 0 : from);
}

/// The parts between each [separator], or for an empty one, the code
/// points.
List<String> stringSplit(String s, String separator) =>
    List<String>.unmodifiable(
      separator.isEmpty ? s.runes.map(String.fromCharCode) : s.split(separator),
    );

int _parseInt(String s, int? radix, String message) {
  final base = radix ?? 10;
  final n = base < 2 || base > 36 ? null : int.tryParse(s.trim(), radix: base);
  return n ?? (throw ParseException(message));
}

int stringToInt32(String s, [int? radix]) {
  final n = _parseInt(s, radix, 'invalid Int32');
  return n == n.toSigned(32) ? n : throw ParseException('invalid Int32');
}

int stringToInt64(String s, [int? radix]) =>
    _parseInt(s, radix, 'invalid Int64');

final RegExp _float64 = RegExp(
  r'^-?(?:\d+(?:\.\d+)?(?:[eE][-+]?\d+)?|Infinity)$|^NaN$',
);

double stringToFloat64(String s) {
  final text = s.trim();
  if (!_float64.hasMatch(text)) throw ParseException('invalid Float64');
  return double.parse(text);
}

/// Checks that an index is one, as Temper's `as StringIndex` does.
int requireStringIndex(int index) =>
    index >= 0 ? index : panic('Expected StringIndex, not $index');

int requireNoStringIndex(int index) =>
    index < 0 ? index : panic('Expected NoStringIndex, not $index');

void appendCodePoint(StringBuffer to, int code) =>
    to.writeCharCode(_scalar(code));

void appendBetween(StringBuffer to, String s, int begin, int end) =>
    to.write(stringSlice(s, begin, end));
