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
      final b = temper.PromiseBuilder<String>();
      b.complete('Completed synchronously');
      print(await temper.settled(b.promise));
    } on temper.BrokenPromise catch (failure) {
      temper.panic('panic', failure);
    }
    {
      final b2 = temper.PromiseBuilder<String>();
      b2.breakPromise();
      String t1;
      try {
        t1 = await temper.settled(b2.promise);
      } on temper.BrokenPromise {
        t1 = 'Broken synchronously';
      }
      print(t1);
    }
    {
      final b2 = temper.PromiseBuilder<String>();
      b2.breakPromise();
      String t2;
      try {
        t2 = await temper.settled(b2.promise);
      } on temper.BrokenPromise catch (e) {
        t2 = 'Caught ${temper.errorMessage(e)}';
      }
      print(t2);
    }
    {
      final b2 = temper.PromiseBuilder<String>();
      temper.launch(() async {
        b2.breakPromise();
      });
      String t3;
      try {
        t3 = await temper.settled(b2.promise);
      } on temper.BrokenPromise catch (e) {
        t3 = 'Caught ${temper.errorMessage(e)} later';
      }
      print(t3);
    }
    try {
      final b3 = temper.PromiseBuilder<String>();
      temper.launch(() async {
        b3.complete('Completed asynchronously');
      });
      print(await temper.settled(b3.promise));
    } on temper.BrokenPromise catch (failure2) {
      temper.panic('panic', failure2);
    }
    try {
      final b4 = temper.PromiseBuilder<String>();
      b4.complete('Worth doing twice');
      print(await temper.settled(b4.promise));
      print(await temper.settled(b4.promise));
    } on temper.BrokenPromise catch (failure3) {
      temper.panic('panic', failure3);
    }
    try {
      final a = temper.PromiseBuilder<temper.Empty>();
      final b5 = temper.PromiseBuilder<temper.Empty>();
      temper.launch(() async {
        try {
          await temper.settled(b5.promise);
        } on temper.BrokenPromise catch (failure5) {
          temper.panic('panic', failure5);
        }
        print('After');
        a.complete(temper.empty);
      });
      temper.launch(() async {
        print('Before');
        b5.complete(temper.empty);
      });
      await temper.settled(a.promise);
    } on temper.BrokenPromise catch (failure4) {
      temper.panic('panic', failure4);
    }
    try {
      print('What is your favourite colour?');
      final b6 = temper.PromiseBuilder<String>();
      b6.complete('Blue');
      b6.complete('No, yell...');
      print(await temper.settled(b6.promise));
    } on temper.BrokenPromise {
    }
  });
}
