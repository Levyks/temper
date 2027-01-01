// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/cancellation.dart' as cancellation;

late final cancellation.CancelSource _source;

cancellation.CancelSource get source {
  $init();
  return _source;
}

late final cancellation.CancelToken _token;

cancellation.CancelToken get token {
  $init();
  return _token;
}

String checked(cancellation.CancelToken token) {
  try {
    token.check();
    return 'goes on';
  } on cancellation.Cancelled catch (e) {
    return 'stops: ${temper.errorMessage(e)}';
  }
}

sealed class PortException extends temper.TemperException {}

final class PortLost extends PortException {
  final int port;

  PortLost(this.port);

  @override
  String get message => 'port lost (port: $port)';
}

Future<int> lost() {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      throw PortLost(3);
    } on PortLost catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

Future<String> why(Future<int> p) {
  final done = temper.PromiseBuilder<String>();
  temper.launch(() async {
    String value;
    try {
      value = 'gave ${await temper.settled(p)}';
    } on temper.BrokenPromise catch (e) {
      final Exception? cause = temper.errorCause(e);
      value = cause != null && cause is cancellation.Cancelled
          ? 'was cancelled'
          : cause != null && cause is PortLost
              ? 'lost port ${(cause as PortLost).port}'
              : 'no reason';
    }
    done.complete(value);
  });
  return done.promise;
}

late final temper.PromiseBuilder<int> _quick;

temper.PromiseBuilder<int> get quick {
  $init();
  return _quick;
}

late final temper.PromiseBuilder<int> _slow;

temper.PromiseBuilder<int> get slow {
  $init();
  return _slow;
}

late final temper.PromiseBuilder<int> _stuck;

temper.PromiseBuilder<int> get stuck {
  $init();
  return _stuck;
}

late final cancellation.CancelSource _other;

cancellation.CancelSource get other {
  $init();
  return _other;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _source = cancellation.CancelSource();
  _token = _source.token;
  print('cancelled ${_token.isCancelled}');
  _token.onCancel(() => print('one'));
  final cancellation.CancelRegistration gone =
      _token.onCancel(() => print('not shown'));
  _token.onCancel(() {
    print('three ${_token.isCancelled}');
    _token.onCancel(() => print('nested, at once'));
  });
  gone.remove();
  gone.remove();
  print(checked(_token));
  _quick = temper.PromiseBuilder<int>();
  _slow = temper.PromiseBuilder<int>();
  _stuck = temper.PromiseBuilder<int>();
  _other = cancellation.CancelSource();
  temper.launch(() async {
    int t1;
    try {
      t1 = await temper.settled(
        cancellation.cancellable(_quick.promise, _other.token),
      );
    } on temper.BrokenPromise {
      t1 = -1;
    }
    print('quick $t1');
    int t2;
    try {
      t2 = await temper.settled(
        cancellation.cancellable(_stuck.promise, _token),
      );
    } on temper.BrokenPromise {
      t2 = -1;
    }
    print('stuck $t2');
    int t3;
    try {
      t3 =
          await temper.settled(cancellation.cancellable(_slow.promise, _token));
    } on temper.BrokenPromise {
      t3 = -1;
    }
    print('slow $t3');
    String t4;
    try {
      t4 = await temper.settled(
        why(cancellation.cancellable(_slow.promise, _token)),
      );
    } on temper.BrokenPromise {
      t4 = '?';
    }
    print(t4);
    String t5;
    try {
      t5 = await temper.settled(
        why(cancellation.cancellable(lost(), _other.token)),
      );
    } on temper.BrokenPromise {
      t5 = '?';
    }
    print(t5);
  });
  temper.launch(() async {
    _quick.complete(1);
    int got;
    try {
      got = await temper.settled(_quick.promise);
    } on temper.BrokenPromise {
      got = 0;
    }
    print('got $got');
    _source.cancel();
    _source.cancel();
    print(checked(_token));
    _token.onCancel(() => print('late, at once'));
    _slow.complete(9);
    _stuck.complete(9);
  });
}
