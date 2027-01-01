// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

List<K> listKeys<K extends Object, V>(Map<K, V> mapped) {
  return temper.listMap(
    temper.mapToList(mapped),
    (MapEntry<K, V> entry) => entry.key,
  );
}

late final Map<int, String> _messages;

Map<int, String> get messages {
  $init();
  return _messages;
}

String messageDefined(int code) => '${messages.containsKey(code)}';

/// Throws a [temper.MissingKey].
String lookUp(int code) => temper.mapGet(messages, code);

String colorToHex(List<bool> color) {
  String c = temper.listJoin(color, '', (bool b) {
    if (b) {
      return 'FF';
    } else {
      return '00';
    }
  });
  return '#$c';
}

late final Map<String, List<bool>> _eightColors;

Map<String, List<bool>> get eightColors {
  $init();
  return _eightColors;
}

void printMap(String name, Map<String, String> map) {
  print('--- $name ---');
  temper.mapForEach(map, (String key, String value) => print('$key = $value'));
}

void printMapBuilder(String name, Map<String, String> map) {
  print('--- $name ---');
  temper.mapForEach(
    Map<String, String>.unmodifiable(map),
    (String key, String value) => print('$key = $value'),
  );
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _messages = temper.mapOf<int, String>(
    temper.listOf(
      <MapEntry<int, String>>[
        MapEntry<int, String>(200, 'OK'),
        MapEntry<int, String>(404, 'Not Found'),
        MapEntry<int, String>(500, 'Internal Server Error'),
      ],
    ),
  );
  final String message = temper.mapGet(_messages, 200);
  print('Message: $message');
  print('Has 200: ${messageDefined(200)}, 302: ${messageDefined(302)}');
  String t1;
  try {
    t1 = temper.mapGet(_messages, 302);
  } on temper.MissingKey {
    t1 = 'Found';
  }
  print('Fallback: $t1');
  final String? subject = temper.mapGetOr<int, String?>(_messages, 302, null);
  print('Or null: ${subject == null ? 'none' : subject}');
  print(
    'Codes: ${temper.listJoin(listKeys<int, String>(_messages), ' ', (int it) => '$it')}',
  );
  print(
    'Again: ${temper.listJoin(temper.mapKeys(_messages), ' ', (int it) => '$it')}',
  );
  print(
    'Messages: ${temper.listJoin(temper.mapValues(_messages), ', ', (String it) => it)}',
  );
  final List<int> groups = temper.mapToListWith(
    _messages,
    (int key, String value) => (key ~/ 100).toSigned(32),
  );
  print('Groups: ${temper.listJoin(groups, ' ', (int it) => '$it')}');
  Map<String, List<String>> neighbors;
  final builder2 = <String, List<String>>{};
  builder2['Honduras'] = const <String>[
    'El Salvador',
    'Guatemala',
    'Nicaragua',
  ];
  print(
    'From builder: ${temper.listJoin(temper.mapGet(builder2, 'Honduras'), ', ', (String it) => it)}',
  );
  print(
    'Key so far: ${temper.listGet(listKeys<String, List<String>>(builder2), 0)}',
  );
  builder2['El Salvador'] = const <String>['Guatemala', 'Honduras'];
  builder2['Nicaragua'] = const <String>['Costa Rica', 'Honduras'];
  builder2['Panama'] = const <String>['Colombia', 'Costa Rica'];
  try {
    temper.mapRemove(builder2, 'Honduras');
  } on temper.MissingKey {
  }
  List<String> was;
  try {
    was = temper.mapRemove(builder2, 'El Salvador');
  } on temper.MissingKey catch (failure) {
    temper.panic('panic', failure);
  }
  print('Was there: ${temper.listJoin(was, ', ', (String it) => it)}');
  String t2;
  try {
    t2 = temper.listGet(temper.mapRemove(builder2, 'El Salvador'), 0);
  } on temper.MissingKey {
    t2 = 'Gone';
  }
  print(t2);
  String t3;
  try {
    temper.mapRemove(builder2, 'Belize');
    t3 = 'removed';
  } on temper.MissingKey catch (e) {
    t3 = temper.errorMessage(e);
  }
  print(t3);
  neighbors = Map<String, List<String>>.unmodifiable(builder2);
  print(
    'From built: ${temper.listJoin(temper.mapGet(neighbors, 'Nicaragua'), ', ', (String it) => it)}',
  );
  String t4;
  try {
    t4 = lookUp(302);
  } on temper.MissingKey catch (e2) {
    t4 = temper.errorMessage(e2);
  }
  print(t4);
  final fromBuilder = <String, int>{};
  int t5;
  try {
    t5 = temper.mapGet(fromBuilder, 'nope');
  } on temper.MissingKey {
    t5 = -1;
  }
  print('$t5');
  final Map<int, int> mapOfNone =
      temper.mapOf<int, int>(const <MapEntry<int, int>>[]);
  final Map<String, String> mapOfOne = temper.mapOf<String, String>(
    temper.listOf(
      <MapEntry<String, String>>[
        MapEntry<String, String>('jack', 'all trades'),
      ],
    ),
  );
  final Map<int, String> mapOfTwo = temper.mapOf<int, String>(
    temper.listOf(
      <MapEntry<int, String>>[
        MapEntry<int, String>(1, 'one'),
        MapEntry<int, String>(2, 'electric boogaloo'),
      ],
    ),
  );
  print('mapOfNone: ${mapOfNone.length}');
  print('mapOfOne: ${mapOfOne.length}');
  print('mapOfTwo: ${mapOfTwo.length}');
  _eightColors = <String, List<bool>>{};
  _eightColors['black'] = const <bool>[false, false, false];
  _eightColors['red'] = const <bool>[true, false, false];
  _eightColors['green'] = const <bool>[false, true, false];
  _eightColors['blue'] = const <bool>[false, false, true];
  _eightColors['yellow'] = const <bool>[true, true, false];
  _eightColors['cyan'] = const <bool>[false, true, true];
  _eightColors['purple'] = const <bool>[true, false, true];
  _eightColors['white'] = const <bool>[true, true, true];
  print('with 3 bits you can draw ${_eightColors.length} colors.');
  temper.mapForEach(
    Map<String, List<bool>>.unmodifiable(_eightColors),
    (String color, List<bool> bits) {
      List<bool> foundByGetOr =
          temper.mapGetOr(_eightColors, color, const <bool>[]);
      if (foundByGetOr.length != 3) {
        print('getOr("$color") failed to find key');
      }
      String want = colorToHex(bits);
      String got = colorToHex(foundByGetOr);
      if (want != got) {
        print('getOr("$color") found $got but wanted $want');
      }
    },
  );
  Map<String, String> map = temper.mapOf<String, String>(
    temper.listOf(
      <MapEntry<String, String>>[
        MapEntry<String, String>('key', 'value'),
        MapEntry<String, String>('other key', 'other value'),
      ],
    ),
  );
  printMap('map', map);
  Map<String, String> builder = Map<String, String>.of(map);
  builder['added key'] = 'added value';
  builder['key'] = 'replaced value';
  printMapBuilder('builder', builder);
  printMap('map (same as above)', map);
  Map<String, String> newMap = Map<String, String>.unmodifiable(builder);
  printMap('builder to map', newMap);
  final Map<String, String> builderAsMapped = builder;
  final Map<String, String> newMapFromMapped =
      Map<String, String>.unmodifiable(builderAsMapped);
  temper.mapRemove(builder, 'other key');
  builder['key'] = 'double replaced value';
  printMap('builder to map (same as above)', newMap);
  printMap('builder to map via mapped (same as above)', newMapFromMapped);
  builder.clear();
  builder['something'] = 'alone';
  printMapBuilder('recently cleared', builder);
  Map<String, String> mayOrMayNotCopyMap =
      Map<String, String>.unmodifiable(map);
  Map<String, String> mapped = map;
  Map<String, String> mayOrMayNotCopyMapped =
      Map<String, String>.unmodifiable(mapped);
  var madeBy = <String, String>{};
  madeBy['temper'] = 'temper systems';
  printMapBuilder('made by', madeBy);
  Map<String, String> madeByAndJokes = Map<String, String>.of(madeBy);
  madeByAndJokes['milk'] = 'milking a cow';
  printMapBuilder('made by (and a joke about milk)', madeByAndJokes);
  printMapBuilder('made by (not changed from a change to a copy)', madeBy);
}
