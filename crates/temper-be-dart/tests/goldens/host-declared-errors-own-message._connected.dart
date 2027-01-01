// `NotFound` is the library's own error class, from its main module, as the
// Dart backend names it.
import 'host_declared_errors_own_message.dart';

int hostLookup(String key) => key == 'a' ? 1 : throw NotFound(key);
