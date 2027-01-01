// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Ping {
  final Pong peer;
  int n;
  int most;

  Ping(this.peer)
      : n = 0,
        most = 0;

  int ping() {
    peer.pong(this);
    return n;
  }

  int pass() => peer.bump(this, n);

  bool record() {
    n = (n + 1).toSigned(32);
    if (n > most) {
      most = n;
    }
    return n > (most - 1).toSigned(32);
  }

  int around() => ((n + peer.bump(this, 10)).toSigned(32) + n).toSigned(32);
}

final class Pong {
  void pong(Ping a) {
    a.n = (a.n + 1).toSigned(32);
  }

  int bump(Ping a, int by) {
    a.n = (a.n + by).toSigned(32);
    return a.n;
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final p = Ping(Pong());
  print('ping=${p.ping()}');
  print('pass=${p.pass()}');
  print('record=${p.record()} most=${p.most}');
  print('around=${p.around()} n=${p.n}');
}
