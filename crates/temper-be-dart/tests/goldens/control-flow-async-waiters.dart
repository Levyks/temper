// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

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
      final b = temper.PromiseBuilder<int>();
      final firstDone = temper.PromiseBuilder<int>();
      final secondDone = temper.PromiseBuilder<int>();
      temper.launch(() async {
        int v;
        try {
          v = await temper.settled(b.promise);
        } on temper.BrokenPromise {
          v = -1;
        }
        firstDone.complete(v);
      });
      temper.launch(() async {
        int v;
        try {
          v = await temper.settled(b.promise);
        } on temper.BrokenPromise {
          v = -1;
        }
        secondDone.complete(v);
      });
      temper.launch(() async {
        b.complete(7);
      });
      final int first = await temper.settled(firstDone.promise);
      final int second = await temper.settled(secondDone.promise);
      print('after complete: first got $first, second got $second');
    } on temper.BrokenPromise catch (failure) {
      temper.panic('panic', failure);
    }
    try {
      final b2 = temper.PromiseBuilder<int>();
      final firstDone2 = temper.PromiseBuilder<int>();
      final secondDone2 = temper.PromiseBuilder<int>();
      temper.launch(() async {
        int v;
        try {
          v = await temper.settled(b2.promise);
        } on temper.BrokenPromise {
          v = -1;
        }
        firstDone2.complete(v);
      });
      temper.launch(() async {
        int v;
        try {
          v = await temper.settled(b2.promise);
        } on temper.BrokenPromise {
          v = -1;
        }
        secondDone2.complete(v);
      });
      temper.launch(() async {
        b2.breakPromise();
      });
      final int first2 = await temper.settled(firstDone2.promise);
      final int second2 = await temper.settled(secondDone2.promise);
      print('after breakPromise: first got $first2, second got $second2');
    } on temper.BrokenPromise catch (failure2) {
      temper.panic('panic', failure2);
    }
  });
}
