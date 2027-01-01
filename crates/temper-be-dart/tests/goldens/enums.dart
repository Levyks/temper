// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import 'link.dart' as link;

abstract mixin class Described {
  String describe();
}

final class Level implements Described {
  final int ordinal;
  final String name;

  const Level._(this.ordinal, this.name);

  static const Level Low = Level._(0, 'Low');
  static const Level Middle = Level._(1, 'Middle');
  static const Level High = Level._(2, 'High');

  bool eq(Level other) => ordinal == other.ordinal;

  Level next() {
    final Level subject = this;
    if (subject.eq(Level.Low)) {
      return Level.Middle;
    } else {
      return Level.High;
    }
  }

  @override
  String describe() => 'level $name';
}

final class Word {
  final int ordinal;
  final String name;

  const Word._(this.ordinal, this.name);

  static const Word None = Word._(0, 'None');
  static const Word Default = Word._(1, 'Default');
  static const Word True = Word._(2, 'True');
  static const Word Self = Word._(3, 'Self');

  bool eq(Word other) => ordinal == other.ordinal;
}

String say(Described d) => d.describe();

String act(link.LinkStep a) {
  if (a.eq(link.LinkStep.Wait) || a.eq(link.LinkStep.SendTest)) {
    return 'keep ${a.name}';
  } else if (a.eq(link.LinkStep.Close)) {
    return 'close';
  } else {
    temper.panic();
  }
}

final class Side {
  final int ordinal;
  final String name;

  const Side._(this.ordinal, this.name);

  static const Side Left = Side._(0, 'Left');
  static const Side Right = Side._(1, 'Right');

  bool eq(Side other) => ordinal == other.ordinal;
}

String local() => '${Side.Left.name} ${Side.Right.ordinal}';

final class Gear {
  final int ordinal;
  final String name;

  const Gear._(this.ordinal, this.name);

  static const Gear Park = Gear._(0, 'Park');
  static const Gear Drive = Gear._(1, 'Drive');

  bool eq(Gear other) => ordinal == other.ordinal;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<Level> levels = temper.listOf(<Level>[Level.High, Level.Low]);
  print(temper.listJoin(levels, ' ', (Level l) => '${l.name}=${l.ordinal}'));
  print(
    '${temper.listGet(levels, 1).eq(Level.Low)} ${temper.listGet(levels, 0).eq(Level.Low)} ${!temper.listGet(levels, 0).eq(Level.Low)}',
  );
  print(
    '${say(Level.Low)}, ${say(Level.Low.next())}, ${say(Level.Middle.next())}',
  );
  print(
    '${act(link.LinkStep.SendTest)} ${act(link.LinkStep.Close)} ${link.LinkStep.Close.ends} ${link.LinkStep.Wait.ends}',
  );
  final link.LinkStep? found = link.LinkStep.fromCode(1);
  final link.LinkStep? missing = link.LinkStep.fromCode(9);
  print('${found != null ? found.name : '?'} ${missing == null}');
  print(
    '${Word.None.name} ${Word.Default.ordinal} ${Word.True.eq(Word.Self)} ${local()}',
  );
  print('${Gear.Park.eq(Gear.Drive)}');
}
