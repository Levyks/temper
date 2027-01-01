// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class LinkStep {
  final int ordinal;
  final String name;

  const LinkStep._(this.ordinal, this.name);

  static const LinkStep Wait = LinkStep._(0, 'Wait');
  static const LinkStep SendTest = LinkStep._(1, 'SendTest');
  static const LinkStep Close = LinkStep._(2, 'Close');

  bool eq(LinkStep other) => ordinal == other.ordinal;

  bool get ends => eq(LinkStep.Close);

  static LinkStep? fromCode(int code) {
    if (code == 0) {
      return LinkStep.Wait;
    } else if (code == 1) {
      return LinkStep.SendTest;
    } else if (code == 2) {
      return LinkStep.Close;
    } else {
      return null;
    }
  }
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
