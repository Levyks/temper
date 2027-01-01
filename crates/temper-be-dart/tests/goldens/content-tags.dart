// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Mark {
  final String label;

  const Mark(this.label);
}

final class Buffer {
  final StringBuffer _sb;

  Buffer() : _sb = StringBuffer();

  void append(String x) {
    _sb.write(x);
  }

  void mark(Mark m) {
    _sb.write('{${m.label}}');
  }

  @override
  String toString() => _sb.toString();
}

abstract mixin class Effect {
  void enactOn(Buffer c);
}

final class AppendParseEffect implements Effect {
  final String text;

  const AppendParseEffect(this.text);

  @override
  void enactOn(Buffer c) {
    c.append(text);
  }
}

final class EventParseEffect implements Effect {
  final Mark event;

  const EventParseEffect(this.event);

  @override
  void enactOn(Buffer c) {
    c.mark(event);
  }
}

final class After {
  final List<Effect> effects;
  final bool stateAfter;

  const After(this.effects, this.stateAfter);
}

final class Propagator {
  final String quote;

  const Propagator(this.quote);
}

typedef Callout = void Function(String problem, bool isError);
typedef SameState = bool Function(bool a, bool b);

void ignore(String problem, bool isError) {
  if (isError) {
    print(problem);
  }
}

After propagateOver(
  Propagator p,
  bool before,
  String? known,
  SameState same,
  Callout callout,
) {
  $init();
  if (known == null) {
    return After(const <Effect>[], before);
  }
  if (known == '!') {
    return After(
      temper.listOf(<Effect>[EventParseEffect(Mark('bang'))]),
      before,
    );
  }
  final int angles = temper.stringSplit(known, '<').length;
  if (angles > 1) {
    callout('angle bracket in fixed text', false);
  }
  if (!same(before, before)) {
    callout('states differ from themselves', true);
  }
  final int quotes =
      (temper.stringSplit(known, p.quote).length - 1).toSigned(32);
  return After(
    temper.listOf(<Effect>[AppendParseEffect(known)]),
    quotes.remainder(2) == 1 ? !before : before,
  );
}

abstract mixin class Escaper {
  String applyString(String x);
}

final class TextEscaper implements Escaper {
  static final TextEscaper instance = TextEscaper();

  @override
  String applyString(String x) => '[$x]';
}

final class QuoteEscaper implements Escaper {
  static final QuoteEscaper instance = QuoteEscaper();

  @override
  String applyString(String x) => '($x)';
}

final class Both implements Escaper {
  final Escaper first;
  final Escaper second;

  const Both(this.first, this.second);

  @override
  String applyString(String x) => second.applyString(first.applyString(x));
}

final class Picker {
  final bool strict;

  const Picker(this.strict);

  Escaper escaperFor(bool inQuote, Callout callout) {
    if (strict && inQuote) {
      callout('a value in quotes', false);
    }
    if (inQuote) {
      return Both(TextEscaper.instance, QuoteEscaper.instance);
    } else {
      return TextEscaper.instance;
    }
  }
}

abstract mixin class ContextualAutoescapingAccumulator {
  String get accumulated;
}

final class Quoting implements ContextualAutoescapingAccumulator {
  bool _inQuote;
  final Buffer _collector;

  Quoting()
      : _inQuote = false,
        _collector = Buffer();

  static Buffer newCollector() => Buffer();

  static bool initialState() => false;

  static Propagator propagator() => Propagator('\'');

  static Picker picker() => Picker(false);

  static SameState sameStatePredicate() => (bool a, bool b) => a == b;

  static bool mergeStates(bool a, bool b, Callout callout) {
    if (a != b) {
      callout('branches end in different contexts', true);
    }
    return a;
  }

  static void checkEndState(bool inQuote, Callout callout) {
    if (inQuote) {
      callout('ends inside quotes', true);
    }
  }

  static String fromCollector(Buffer c) => c.toString();

  static void enact(Mark m, Buffer c) {
    c.mark(m);
  }

  void appendSafe(String x) {
    final After after = propagateOver(
      Quoting.propagator(),
      _inQuote,
      x,
      Quoting.sameStatePredicate(),
      ignore,
    );
    _inQuote = after.stateAfter;
    final List<Effect> list = after.effects;
    final int length = list.length;
    var i = 0;
    while (i < length) {
      final Effect e = temper.listGet(list, i);
      i = (i + 1).toSigned(32);
      e.enactOn(_collector);
    }
  }

  void append(String x) {
    final String escaped =
        Quoting.picker().escaperFor(_inQuote, ignore).applyString(x);
    _collector.append(escaped);
  }

  @override
  String get accumulated => _collector.toString();
}

String greet(String name, String who) {
  final Buffer collector = Quoting.newCollector();
  collector.append('say \'hi ');
  collector.append(
    QuoteEscaper.instance.applyString(TextEscaper.instance.applyString(name)),
  );
  collector.append('\' to ');
  collector.append(TextEscaper.instance.applyString(who));
  Quoting.enact(Mark('bang'), collector);
  return Quoting.fromCollector(collector);
}

String branch(bool c, String x) {
  final Buffer collector = Quoting.newCollector();
  collector.append(TextEscaper.instance.applyString(x));
  if (c) {
    collector.append('\'\'');
  }
  collector.append(' \'');
  collector.append(
    QuoteEscaper.instance.applyString(TextEscaper.instance.applyString(x)),
  );
  collector.append('\'');
  return Quoting.fromCollector(collector);
}

String each(List<String> xs) {
  final Buffer collector = Quoting.newCollector();
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final String x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    collector.append('\'');
    collector.append(
      QuoteEscaper.instance.applyString(TextEscaper.instance.applyString(x)),
    );
    collector.append('\' ');
    collector.append(TextEscaper.instance.applyString(x));
    collector.append(';');
  }
  return Quoting.fromCollector(collector);
}

String counted(int n, String x) {
  final Buffer collector = Quoting.newCollector();
  var i = 0;
  while (i < n) {
    i = (i + 1).toSigned(32);
    if (i == 2) {
      continue;
    }
    collector.append('\'');
    collector.append(
      QuoteEscaper.instance.applyString(TextEscaper.instance.applyString(x)),
    );
    collector.append('\'');
    if (i == 4) {
      break;
    }
    collector.append(TextEscaper.instance.applyString(x));
    collector.append(',');
  }
  return Quoting.fromCollector(collector);
}

String attribute(bool c, String x) {
  final Buffer collector = Quoting.newCollector();
  collector.append('a=\'');
  if (c) {
    return 'none';
  }
  collector.append(
    QuoteEscaper.instance.applyString(TextEscaper.instance.applyString(x)),
  );
  collector.append('\'');
  return Quoting.fromCollector(collector);
}

String opened(List<String> xs) {
  final accumulator = Quoting();
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final String x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    accumulator.appendSafe('\'');
    accumulator.append(x);
  }
  return accumulator.accumulated;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(greet('Ann', 'Bob'));
  print(branch(true, 'a'));
  print(branch(false, 'b'));
  print(each(const <String>['c', 'd']));
  print(counted(5, 'e'));
  print('${attribute(false, 'f')} ${attribute(true, 'f')}');
  print(opened(const <String>['g', 'h', 'i']));
}
