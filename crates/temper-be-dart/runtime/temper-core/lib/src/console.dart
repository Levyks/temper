/// Where Temper code logs: the host's own [print], which a host may send
/// elsewhere by a zone's `print`.
final class Console {
  const Console([this.name = '']);

  /// The name that `getConsole` was given, if any.
  final String name;

  void log(String message) => print(message);
}
