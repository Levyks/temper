// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/net.dart' as net;

final String url = 'http://127.0.0.1:${28461}/missing';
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
      final temper.NetResponse resp =
          await temper.settled(net.NetRequest(url).send());
      print('status ${resp.status}');
      String body;
      final String? subject = await temper.settled(resp.bodyContent);
      body = subject == null ? 'missing' : subject;
      print('body $body');
    } on temper.BrokenPromise {
      print('broken promise');
    }
    try {
      await temper.settled(net.NetRequest('http://127.0.0.1:1/').send());
      print('port 1 answered');
    } on temper.BrokenPromise catch (e) {
      print('no response from port 1: ${temper.errorMessage(e)}');
    }
  });
}
