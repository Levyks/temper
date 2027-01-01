// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import 'extra_class.dart' as extraClass;

final class Person implements extraClass.Stringable {
  final String name;
  final int age;

  const Person(this.name, [int? age]) : age = age ?? -100;

  @override
  String toString() {
    final String ageText =
        temper.listJoin(const <int>[0], '', (int unused) => '$age');
    return 'Person $name of age $ageText';
  }

  bool eq(Person other) {
    if (name == other.name) {
      return age == other.age;
    } else {
      return false;
    }
  }
}

final class Whatever {
  final String blah;

  Whatever(int blech) : blah = '$blech';
}

final class Moreover {
  final int blech;
  final int bling;

  const Moreover([int? blech, int? bling])
      : blech = blech ?? 0,
        bling = bling ?? 0;

  @override
  String toString() => '$blech $bling';
}

void bother() {
  final whatIAm = Moreover(1);
  final moreover = Moreover(2, 3);
  print('Moreover: ${moreover.toString()}');
  final moreover2 = Moreover(4);
  print('Moreover again: ${moreover2.toString()}');
  final moreover3 = Moreover(null, 7);
  print('Moreover yet again: ${moreover3.toString()}');
  final whatever = Whatever(5);
  print('Whatever: ${whatever.blah}');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final person1 = Person('Alice', 50);
  final person2 = Person('Bob', 45);
  final circle1 = extraClass.Circle(2);
  final circle2 = extraClass.Circle(1);
  final List<extraClass.Stringable> things = temper.listOf(
    <extraClass.Stringable>[person1, person2, circle1, circle2],
  );
  temper.listMap(things, (extraClass.Stringable thing) {
    print(thing.toString());
    return 0;
  });
  Whatever(456);
  Whatever(321);
  extraClass.Rectangle(7, 8);
  bother();
  final whatever = Whatever(6);
  print('Whatever again: ${whatever.blah}');
  final personAgain = Person('Carrie', 40);
  final String name = personAgain.name;
  final int someAge = personAgain.age;
  print('name is $name and age is $someAge');
  final personMore = Person(name, 35);
  print(personMore.toString());
  final twin = Person(person1.name, person1.age);
  print('Some are twins: ${person1.eq(twin)}');
  print('All are twins: ${person2.eq(twin)}');
}
