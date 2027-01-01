// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/net.dart' as net;

final String url = 'http://127.0.0.1:${28461}';
bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  temper.launch(() async {
    try {
      final req = net.NetRequest(url);
      req.post('[]', 'application/json');
      final temper.NetResponse resp = await temper.settled(req.send());
      if (resp.status == 200) {
        String body;
        final String? subject = await temper.settled(resp.bodyContent);
        body = subject == null ? 'missing' : subject;
        print('Thanks, server.  I got $body.');
      } else {
        print('HTTP status was not 200: ${resp.status}!');
      }
    } on temper.BrokenPromise {
      print('failed');
    }
  });
}
