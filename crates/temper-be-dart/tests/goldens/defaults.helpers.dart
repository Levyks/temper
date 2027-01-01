// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

String wrap(String text, [String? open, String? close]) {
  open ??= '[';
  close ??= open;
  return '$open$text$close';
}

final class Pad {
  final int left;
  final int right;

  const Pad([int? left, int? right])
      : left = left ?? 1,
        right = right ?? 2;

  String apply(String text, [String? fill]) {
    fill ??= '.';
    String out = text;
    {
      var i = 0;
      while (i < left) {
        out = '$fill$out';
        i = (i + 1).toSigned(32);
      }
    }
    {
      var i = 0;
      while (i < right) {
        out = '$out$fill';
        i = (i + 1).toSigned(32);
      }
    }
    return out;
  }
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
