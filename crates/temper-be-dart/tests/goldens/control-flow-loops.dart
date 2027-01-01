// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var i = 0;
  while (i < 5) {
    if (i == 1 || i == 3) {
      i = (i + 1).toSigned(32);
      continue;
    }
    print('$i');
    i = (i + 1).toSigned(32);
  }
  var i2 = 0;
  while (i2 < 5) {
    if (i2 == 3) {
      break;
    }
    print('$i2');
    i2 = (i2 + 1).toSigned(32);
  }
  var n = 0;
  var i3 = 0;
  outer:
  while (i3 < 4) {
    var str = 'row $i3 =';
    var j = 0;
    while (true) {
      final int t = n;
      n = (t + 1).toSigned(32);
      str = '$str $t';
      if (i3 <= j) {
        print(str);
        i3 = (i3 + 1).toSigned(32);
        continue outer;
      }
      j = (j + 1).toSigned(32);
    }
  }
  var prime = 1;
  var i4 = 0;
  outer2:
  while (i4 < 25) {
    var j2 = 0;
    outer3:
    while (j2 < 25) {
      var k = 0;
      while (k < 25) {
        prime = (prime + 1).toSigned(32);
        if (prime != 2 && prime.remainder(2) == 0) {
          i4 = (i4 + 1).toSigned(32);
          continue outer2;
        }
        if (prime != 3 && prime.remainder(3) == 0) {
          j2 = (j2 + 1).toSigned(32);
          continue outer3;
        }
        if (prime != 5 && prime.remainder(5) == 0) {
          k = (k + 1).toSigned(32);
          continue;
        }
        if (prime != 7 && prime.remainder(7) == 0) {
          k = (k + 1).toSigned(32);
          continue;
        }
        print('$prime');
        k = (k + 1).toSigned(32);
      }
      j2 = (j2 + 1).toSigned(32);
    }
    i4 = (i4 + 1).toSigned(32);
  }
  var val = 0;
  var i5 = 0;
  outer4:
  while (i5 < 10) {
    var str2 = 'row $i5 =';
    var j3 = 0;
    while (true) {
      final int t2 = val;
      val = (t2 + 1).toSigned(32);
      str2 = '$str2 $t2';
      if (i5 == 4) {
        print('break');
        break outer4;
      }
      if (i5 <= j3) {
        print(str2);
        i5 = (i5 + 1).toSigned(32);
        continue outer4;
      }
      j3 = (j3 + 1).toSigned(32);
    }
  }
}
