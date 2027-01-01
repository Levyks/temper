import 'dart:collection';

/// What a [Generator]'s step gives: a [ValueResult] for a value, or a
/// [DoneResult] once it's done.
sealed class GeneratorResult<T> {
  const GeneratorResult();
}

/// A value that a [Generator]'s step gave.
final class ValueResult<T> extends GeneratorResult<T> {
  const ValueResult(this.value);

  final T value;
}

/// What a [Generator] gives once it's done.
final class DoneResult<T> extends GeneratorResult<T> {
  const DoneResult();
}

/// The value of a `yield` without one.
final class Empty {
  const Empty._();

  @override
  String toString() => '(empty)';
}

/// The one [Empty].
const Empty empty = Empty._();

/// A computation that runs a step at a time. It's an [Iterable] of the
/// values it gives, whose every iterator steps this same computation, so
/// a `for` loop takes what's left of it.
final class Generator<T> with IterableMixin<T> {
  /// A generator that runs [body], usually a `sync*` function, which
  /// starts at the first step.
  Generator(Iterable<T> Function() body) : _step = _steps(body);

  /// A generator each of whose steps is a call of [step].
  Generator.stepping(GeneratorResult<T> Function() step) : _step = step;

  static GeneratorResult<T> Function() _steps<T>(
    Iterable<T> Function() body,
  ) {
    Iterator<T>? values;
    return () {
      final from = values ??= body().iterator;
      return from.moveNext() ? ValueResult(from.current) : DoneResult<T>();
    };
  }

  final GeneratorResult<T> Function() _step;
  bool _done = false;

  /// Whether another step would do nothing.
  bool get done => _done;

  /// Runs until the next value, or the end. A step that throws leaves
  /// the generator done, as does one that steps its own generator.
  GeneratorResult<T> next() {
    if (_done) return DoneResult<T>();
    _done = true;
    final result = _step();
    _done = result is DoneResult<T>;
    return result;
  }

  /// Ends the generator: later steps do nothing.
  void close() => _done = true;

  @override
  Iterator<T> get iterator => _GeneratorIterator(this);
}

final class _GeneratorIterator<T> implements Iterator<T> {
  _GeneratorIterator(this._generator);

  final Generator<T> _generator;
  GeneratorResult<T> _last = const DoneResult<Never>() as GeneratorResult<T>;

  @override
  T get current => switch (_last) {
        ValueResult(:final value) => value,
        DoneResult() => throw StateError('No element'),
      };

  @override
  bool moveNext() {
    _last = _generator.next();
    return _last is ValueResult<T>;
  }
}
