// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/json.dart' as json;

String quoteJson(String s) {
  final p = json.JsonTextProducer();
  p.stringValue(s);
  try {
    return p.toJsonString();
  } on json.JsonSyntaxException {
    return '?!';
  }
}

String describeJson(json.JsonSyntaxTree t) {
  if (t is json.JsonObject) {
    final parts = <String>[];
    temper.mapForEach(
      t.properties,
      (String k, List<json.JsonSyntaxTree> vs) => parts.add(
        '${quoteJson(k)}:[${temper.listJoin(vs, ',', (json.JsonSyntaxTree v) => describeJson(v))}]',
      ),
    );
    return '{${temper.listJoin(parts, ',', (String p) => p)}}';
  } else if (t is json.JsonArray) {
    return '[${temper.listJoin(t.elements, ',', (json.JsonSyntaxTree v) => describeJson(v))}]';
  } else if (t is json.JsonString) {
    return '${quoteJson(t.content)}#${temper.stringCountBetween(t.content, 0, t.content.length)}';
  } else if (t is json.JsonInt32) {
    return 'i32 ${t.content}';
  } else if (t is json.JsonInt64) {
    return 'i64 ${t.content}';
  } else if (t is json.JsonFloat64) {
    return 'f64 ${temper.float64ToString(t.content)}';
  } else if (t is json.JsonNumericToken) {
    return 'token ${t.content}';
  } else if (t is json.JsonBoolean) {
    return '${t.content}';
  } else if (t is json.JsonNull) {
    return 'null';
  } else {
    return '?';
  }
}

String parseOutcome(String s) {
  final p = json.JsonSyntaxTreeProducer();
  json.parseJsonToProducer(s, p);
  final String? error = p.jsonError;
  if (error != null) {
    return 'error: $error';
  }
  try {
    return describeJson(p.toJsonSyntaxTree());
  } on json.JsonSyntaxException {
    return 'MISSING ERROR';
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<String> list =
      const <String>['[]', ' [] ', ' [ ] ', '[1]', 'null'];
  final int length = list.length;
  var i = 0;
  while (i < length) {
    final String s = temper.listGet(list, i);
    i = (i + 1).toSigned(32);
    json.JsonSyntaxTree? jsonValue;
    try {
      jsonValue = json.parseJson(s);
    } on json.JsonSyntaxException {
      jsonValue = null;
    }
    print(
      '`$s` is empty array: ${jsonValue != null && jsonValue is json.JsonArray && (jsonValue as json.JsonArray).elements.isEmpty}',
    );
  }
  final List<String> list2 =
      const <String>['[', ']', '[,]', '[]]', '[1,]', '[1,,2]'];
  final int length2 = list2.length;
  var i2 = 0;
  while (i2 < length2) {
    final String s2 = temper.listGet(list2, i2);
    i2 = (i2 + 1).toSigned(32);
    var failed = false;
    final p = json.JsonSyntaxTreeProducer();
    json.parseJsonToProducer(s2, p);
    try {
      p.toJsonSyntaxTree();
    } on json.JsonSyntaxException {
      failed = true;
    }
    final String? error = p.jsonError;
    print(
      '`$s2` has${failed ? '' : ' no'} error: ${error == null ? 'MISSING ERROR' : error}',
    );
  }
  final List<String> list3 = const <String>['[1,]', '"a"', '7'];
  final int length3 = list3.length;
  var i3 = 0;
  while (i3 < length3) {
    final String s3 = temper.listGet(list3, i3);
    i3 = (i3 + 1).toSigned(32);
    String decoded;
    try {
      final json.JsonSyntaxTree tree = json.parseJson(s3);
      decoded = '${json.int32JsonAdapter().decodeFromJson(tree, json.NullInterchangeContext.instance)}';
    } on json.JsonException catch (e) {
      decoded = temper.errorMessage(e);
    }
    print(decoded);
  }
  String notArray;
  try {
    final json.JsonAdapter<List<int>> jsonAdapter =
        json.listJsonAdapter(json.int32JsonAdapter());
    json.JsonSyntaxTree t1;
    try {
      t1 = json.parseJson('7');
    } on json.JsonSyntaxException catch (failure) {
      temper.panic('panic', failure);
    }
    notArray = '${jsonAdapter.decodeFromJson(t1, json.NullInterchangeContext.instance).length}';
  } on json.JsonException catch (e2) {
    notArray = temper.errorMessage(e2);
  }
  print(notArray);
  final selectCodePoints = '\u{0}\u{1}\u{2}\u{3}\u{4}\u{5}\u{6}\u{7}\u{8}\t\n\u{B}\u{C}\r\u{E}\u{F}\u{10}\u{11}\u{12}\u{13}\u{14}\u{15}\u{16}\u{17}\u{18}\u{19}\u{1A}\u{1B}\u{1C}\u{1D}\u{1E}\u{1F} -𐀀--퟿\u{2028}\u{2029}\u{85}';
  final p2 = json.JsonTextProducer(json.NullInterchangeContext.instance);
  p2.stringValue(selectCodePoints);
  String t2;
  try {
    t2 = p2.toJsonString();
  } on json.JsonSyntaxException {
    t2 = '?!';
  }
  print('string with select code points: $t2');
  final p3 = json.JsonTextProducer(json.NullInterchangeContext.instance);
  p3.startObject();
  final intOrNullAdapter = json.OrNullJsonAdapter<int>(json.int32JsonAdapter());
  int? x = null;
  int? y = 123;
  p3.objectKey('x');
  intOrNullAdapter.encodeToJson(x, p3);
  p3.objectKey('y');
  intOrNullAdapter.encodeToJson(y, p3);
  p3.endObject();
  print(p3.toJsonString());
  final s4 = '{"x":null,"y":123,"z":123456789012}';
  final json.JsonSyntaxTree ast = json.parseJson(s4);
  final json.JsonObject obj = temper.cast<json.JsonObject>(ast);
  final json.JsonSyntaxTree xAst = obj.propertyValueOrThrow('x');
  final json.JsonSyntaxTree yAst = obj.propertyValueOrThrow('y');
  print('for x, got JSON null: ${xAst is json.JsonNull}');
  print('for y, got JSON numeric: ${yAst is json.JsonNumeric}');
  final intOrNullAdapter2 =
      json.OrNullJsonAdapter<int>(json.int32JsonAdapter());
  final int? x2 = intOrNullAdapter2.decodeFromJson(
    xAst,
    json.NullInterchangeContext.instance,
  );
  final int? y2 = intOrNullAdapter2.decodeFromJson(
    yAst,
    json.NullInterchangeContext.instance,
  );
  print('x ?? -1 -> ${x2 == null ? -1 : x2}');
  print('y ?? -1 -> ${y2 == null ? -1 : y2}');
  final json.JsonSyntaxTree zAst = obj.propertyValueOrThrow('z');
  final int64OrNullAdapter =
      json.OrNullJsonAdapter<int>(json.int64JsonAdapter());
  final int? z = int64OrNullAdapter.decodeFromJson(
    zAst,
    json.NullInterchangeContext.instance,
  );
  print('z ?? -1 -> ${z == null ? -1 : z}');
  final normalJson = json.JsonTextProducer();
  json.parseJsonToProducer(
    '{\n  "foo": "bar",\n  "baz": [\n    "boo",\n    { "f": 1, "a": null, "r": 123.0 }\n  ]\n}\n',
    normalJson,
  );
  print('Normalized:');
  print(normalJson.toJsonString());
  final List<String> list4 = const <String>[
    '""',
    '"abc"',
    '"😀é中"',
    '{"😀":"中"}',
    '"/"',
    '"\\/"',
    '"a\\"b"',
    '"\\""',
    '"\\\\"',
    '"a\\\\"',
    '"\\\\a"',
    '"a\\\\b\\/c\\b\\f\\n\\r\\t"',
    '"\\u0041\\u00e9\\u4e2d"',
    '"\\u00E9\\u00e9"',
    '"ab\\u0063"',
    '"\\uD83D\\uDE00"',
    '"\\ud83d\\ude00"',
    '"\\uD83D\\uDE00x"',
    '"x\\uD83D\\uDE00"',
    '["a","b\\n",""]',
    '{"a\\nb":"c\\td"}',
    '{"\\u0041":1}',
    '{"":1,"":""}',
    '"abc" ',
  ];
  final int length4 = list4.length;
  var i4 = 0;
  while (i4 < length4) {
    final String s5 = temper.listGet(list4, i4);
    i4 = (i4 + 1).toSigned(32);
    print('`$s5` -> ${parseOutcome(s5)}');
  }
  final List<String> list5 = const <String>[
    '"abc',
    '"',
    '"a\\',
    '"\\',
    '"\\u',
    '"\\u00"',
    '"\\u004"x',
    '"\\u12"',
    '"\\u12g4"',
    '"a\\x"',
    '"\\U0041"',
    '"\\0"',
    '"abc"def',
    '{"a\\',
    '{"a',
    '{"',
    '{"a":"b',
  ];
  final int length5 = list5.length;
  var i5 = 0;
  while (i5 < length5) {
    final String s6 = temper.listGet(list5, i5);
    i5 = (i5 + 1).toSigned(32);
    print('`$s6` -> ${parseOutcome(s6)}');
  }
  final List<String> list6 = const <String>[
    '["abc, "def"]',
    '{"a:1, "b":2}',
    '{"a":"b, "c":"d"}',
    '"a\\\\\\"b"',
    '["a\\\\", "b"]',
    '{"a\\\\":"\\\\"}',
    '{"a\\"":1}',
    '["x","a\\"b"]',
    '"a"b"',
    '{"a"x"b":1}',
  ];
  final int length6 = list6.length;
  var i6 = 0;
  while (i6 < length6) {
    final String s7 = temper.listGet(list6, i6);
    i6 = (i6 + 1).toSigned(32);
    print('`$s7` -> ${parseOutcome(s7)}');
  }
  final sb = StringBuffer();
  var k = 0;
  while (k < 1000) {
    sb.write('ab');
    k = (k + 1).toSigned(32);
  }
  final String ab = sb.toString();
  final sb2 = StringBuffer();
  var k2 = 0;
  while (k2 < 300) {
    sb2.write('é中😀');
    k2 = (k2 + 1).toSigned(32);
  }
  final String wide = sb2.toString();
  final List<List<String>> longCases = temper.listOf(
    <List<String>>[
      temper.listOf(<String>['plain', '"$ab"', ab]),
      temper.listOf(<String>['escape at the end', '"$ab\\n"', '$ab\n']),
      temper.listOf(<String>['escape at the start', '"\\t$ab"', '\t$ab']),
      temper.listOf(
        <String>['escaped quote between', '"$ab\\"$ab"', '$ab"$ab'],
      ),
      temper.listOf(<String>['non-ASCII', '"$wide"', wide]),
      temper.listOf(
        <String>[
          'non-ASCII and an escape',
          '"$wide\\u00e9$wide"',
          '$wideé$wide',
        ],
      ),
    ],
  );
  final int length7 = longCases.length;
  var i7 = 0;
  while (i7 < length7) {
    final List<String> c = temper.listGet(longCases, i7);
    i7 = (i7 + 1).toSigned(32);
    json.JsonSyntaxTree? tree2;
    try {
      tree2 = json.parseJson(temper.listGet(c, 1));
    } on json.JsonSyntaxException {
      tree2 = null;
    }
    json.JsonSyntaxTree? keyTree;
    try {
      keyTree = json.parseJson('{${temper.listGet(c, 1)}:0}');
    } on json.JsonSyntaxException {
      keyTree = null;
    }
    print(
      'long, ${temper.listGet(c, 0)}: ${tree2 != null && tree2 is json.JsonString && (tree2 as json.JsonString).content == temper.listGet(c, 2)}, as a key: ${keyTree != null && keyTree is json.JsonObject && (keyTree as json.JsonObject).properties.containsKey(temper.listGet(c, 2))}',
    );
  }
  print('long, unclosed: ${parseOutcome('"$ab')}');
  final String badEscape = parseOutcome('"$ab\\x$ab"');
  print('long, bad escape: ${badEscape == 'error: Expected escape sequence'}');
  final List<String> list7 = const <String>[
    '0',
    '-0',
    '7',
    '-7',
    '100',
    '1000000',
    '123456789',
    '-123456789',
    '999999999',
    '-999999999',
    '1000000000',
    '-1000000000',
    '1234567890',
    '2147483647',
    '2147483648',
    '-2147483648',
    '-2147483649',
    '9223372036854775807',
    '-9223372036854775807',
    '9223372036854775808',
    '-9223372036854775809',
    '99999999999999999999',
    '12345678901234567890123',
    '[999999999,1000000000,-1234567890]',
    '[12345678901234567890,2]',
    '{"n":-2147483649}',
    '1.8e308',
    '1e999',
    '-1e999',
    '123456789 ',
    '1234567890 ',
    '[-0,0]',
  ];
  final int length8 = list7.length;
  var i8 = 0;
  while (i8 < length8) {
    final String s8 = temper.listGet(list7, i8);
    i8 = (i8 + 1).toSigned(32);
    print('`$s8` -> ${parseOutcome(s8)}');
  }
  json.JsonSyntaxTree? negativeZero;
  try {
    negativeZero = json.parseJson('-0');
  } on json.JsonSyntaxException {
    negativeZero = null;
  }
  final String negativeZeroFloat = negativeZero != null &&
      negativeZero is json.JsonInt32
      ? temper.float64ToString(
        (negativeZero as json.JsonInt32).content.toDouble(),
      )
      : '?';
  print('`-0` as Float64: $negativeZeroFloat');
  final List<String> floatCases = const <String>[
    '0.5',
    '-0.5',
    '0.0',
    '-0.0',
    '2147483647.0',
    '123456789012.5',
    '9223372036854775807.5',
    '0.0000001',
    '1.25e3',
    '1E-2',
    '1e+2',
    '1e5',
    '0e0',
    '0E+0',
    '-0e-0',
    '1e-400',
    '1.7976931348623157e308',
    '123456789e2',
    '-123456789.5',
    '1234567890e0',
    '-1234567890.5',
  ];
  final List<double> floatValues = const <double>[
    0.5,
    -0.5,
    0.0,
    -0.0,
    2147483647.0,
    123456789012.5,
    9.223372036854776e18,
    1e-7,
    1250.0,
    0.01,
    100.0,
    100000.0,
    0.0,
    0.0,
    -0.0,
    0.0,
    1.7976931348623157e308,
    12345678900.0,
    -123456789.5,
    1234567890.0,
    -1234567890.5,
  ];
  var k3 = 0;
  while (k3 < floatCases.length) {
    final String s9 = temper.listGet(floatCases, k3);
    json.JsonSyntaxTree? tree3;
    try {
      tree3 = json.parseJson(s9);
    } on json.JsonSyntaxException {
      tree3 = null;
    }
    final bool ok = tree3 != null &&
        tree3 is json.JsonFloat64 &&
        temper.float64ToString((tree3 as json.JsonFloat64).content) == temper.float64ToString(
          temper.listGet(floatValues, k3),
        );
    print('`$s9` -> ${ok ? 'f64 as expected' : parseOutcome(s9)}');
    k3 = (k3 + 1).toSigned(32);
  }
  final List<String> list8 = const <String>[
    '01',
    '00',
    '-01',
    '007',
    '0x10',
    '-',
    '- 1',
    '--1',
    '+1',
    '.5',
    '-.5',
    '-a',
    '1.',
    '1.e5',
    '1.5.2',
    '1e',
    '1E',
    '1e+',
    '1.0e-',
    '0.5e+',
    '1ee5',
    '1e5e5',
    '12a',
  ];
  final int length9 = list8.length;
  var i9 = 0;
  while (i9 < length9) {
    final String s10 = temper.listGet(list8, i9);
    i9 = (i9 + 1).toSigned(32);
    print('`$s10` -> ${parseOutcome(s10)}');
  }
  final List<String> list9 = const <String>[
    'true',
    'false',
    'null',
    'tru',
    'nul',
    'fals',
    'nulll',
    'falsey',
    'True',
    'NaN',
    'Infinity',
    '-Infinity',
    'true false',
    '',
    ' ',
    '{}',
    '[]',
    ' { "a" : 1 , "b" : [ true , false , null ] } ',
    '{"a":1,"a":2,"b":3,"a":4}',
    '{"k":{"k":{"k":[]}},"j":{}}',
    '[{"id":1,"name":"x"},{"id":2,"name":"y","tags":["a","b"]}]',
    '{',
    '{"a"',
    '{"a":',
    '{"a":1',
    '{"a":1,',
    '{"a" 1}',
    '{"a":}',
    '{"a":1,}',
    '{"a":1 "b":2}',
    '{,}',
    '{1:2}',
    '[',
    '[1',
    '[1,',
    '[1,2',
    '[1 2]',
    '["a" "b"]',
    '[1]x',
  ];
  final int length10 = list9.length;
  var i10 = 0;
  while (i10 < length10) {
    final String s11 = temper.listGet(list9, i10);
    i10 = (i10 + 1).toSigned(32);
    print('`$s11` -> ${parseOutcome(s11)}');
  }
  print('spaces: ${parseOutcome(' \t\n\r[\t1\n,\r2 ] \n')}');
}
