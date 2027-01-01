/// An exception of the host's own, with a cause, as `dart:io`'s have one.
final class HostIoFailed implements Exception {
  HostIoFailed(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message ($cause)';
}

int hostFails(int n) =>
    throw HostIoFailed('host io failed', HostIoFailed('disk full'));

Future<int> hostBroken() => Future.error(HostIoFailed('host promise broken'));
