// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/json.dart' as json;

final class PointJsonAdapter with json.JsonAdapter<Point> {
  void encodeToJson(Point x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Point decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Point.decodeFromJson(t, ic);
}

final class Point {
  final int x;
  final int y;

  const Point(this.x, this.y);

  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('x');
    p.int32Value(x);
    p.objectKey('y');
    p.int32Value(y);
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Point decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Point JSON object'));
    final json.JsonSyntaxTree xTree = obj.propertyValueOrThrow('x');
    final json.JsonNumeric xJson = xTree is json.JsonNumeric
        ? xTree
        : (throw json.JsonShapeException('expected Int for x'));
    int x;
    try {
      x = xJson.asInt32();
    } on temper.ParseException catch (failure) {
      throw temper.withCause(
        json.JsonShapeException('expected Int for x'),
        failure,
      );
    }
    final json.JsonSyntaxTree yTree = obj.propertyValueOrThrow('y');
    final json.JsonNumeric yJson = yTree is json.JsonNumeric
        ? yTree
        : (throw json.JsonShapeException('expected Int for y'));
    int y;
    try {
      y = yJson.asInt32();
    } on temper.ParseException catch (failure2) {
      throw temper.withCause(
        json.JsonShapeException('expected Int for y'),
        failure2,
      );
    }
    return Point(x, y);
  }

  static json.JsonAdapter<Point> jsonAdapter() => PointJsonAdapter();
}

final class RecordJsonAdapter with json.JsonAdapter<Record> {
  void encodeToJson(Record x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Record decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Record.decodeFromJson(t, ic);
}

final class Record {
  final String name;
  final bool active;
  final double score;
  final int big;
  final String? nickname;
  final List<Point> points;

  const Record(
    this.name,
    this.active,
    this.score,
    this.big,
    this.nickname,
    this.points,
  );

  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('name');
    p.stringValue(name);
    p.objectKey('is-active');
    p.booleanValue(active);
    p.objectKey('score');
    p.float64Value(score);
    p.objectKey('big');
    p.int64Value(big);
    p.objectKey('nickname');
    json.OrNullJsonAdapter<String>(json.stringJsonAdapter()).encodeToJson(
      nickname,
      p,
    );
    p.objectKey('points');
    json.listJsonAdapter(Point.jsonAdapter()).encodeToJson(points, p);
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Record decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Record JSON object'));
    final json.JsonSyntaxTree nameTree = obj.propertyValueOrThrow('name');
    final json.JsonString nameJson = nameTree is json.JsonString
        ? nameTree
        : (throw json.JsonShapeException('expected String for name'));
    final String name = nameJson.content;
    final json.JsonSyntaxTree activeTree =
        obj.propertyValueOrThrow('is-active');
    final json.JsonBoolean activeJson = activeTree is json.JsonBoolean
        ? activeTree
        : (throw json.JsonShapeException('expected Boolean for is-active'));
    final bool active = activeJson.content;
    final json.JsonSyntaxTree scoreTree = obj.propertyValueOrThrow('score');
    final json.JsonNumeric scoreJson = scoreTree is json.JsonNumeric
        ? scoreTree
        : (throw json.JsonShapeException('expected Float64 for score'));
    double score;
    try {
      score = scoreJson.asFloat64();
    } on temper.ParseException catch (failure) {
      throw temper.withCause(
        json.JsonShapeException('expected Float64 for score'),
        failure,
      );
    }
    final json.JsonSyntaxTree bigTree = obj.propertyValueOrThrow('big');
    final json.JsonNumeric bigJson = bigTree is json.JsonNumeric
        ? bigTree
        : (throw json.JsonShapeException('expected Int64 for big'));
    int big;
    try {
      big = bigJson.asInt64();
    } on temper.ParseException catch (failure2) {
      throw temper.withCause(
        json.JsonShapeException('expected Int64 for big'),
        failure2,
      );
    }
    final String? nickname = json.OrNullJsonAdapter<String>(
      json.stringJsonAdapter(),
    ).decodeFromJson(
      obj.propertyValueOrThrow('nickname'),
      ic,
    );
    final List<Point> points = json.listJsonAdapter(Point.jsonAdapter()).decodeFromJson(
      obj.propertyValueOrThrow('points'),
      ic,
    );
    return Record(name, active, score, big, nickname, points);
  }

  static json.JsonAdapter<Record> jsonAdapter() => RecordJsonAdapter();
}

final class CircleJsonAdapter with json.JsonAdapter<Circle> {
  void encodeToJson(Circle x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Circle decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Circle.decodeFromJson(t, ic);
}

final class Circle implements Shape {
  final int radius;

  const Circle(this.radius);

  @override
  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('radius');
    p.int32Value(radius);
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Circle decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Circle JSON object'));
    final json.JsonSyntaxTree radiusTree = obj.propertyValueOrThrow('radius');
    final json.JsonNumeric radiusJson = radiusTree is json.JsonNumeric
        ? radiusTree
        : (throw json.JsonShapeException('expected Int for radius'));
    int radius;
    try {
      radius = radiusJson.asInt32();
    } on temper.ParseException catch (failure) {
      throw temper.withCause(
        json.JsonShapeException('expected Int for radius'),
        failure,
      );
    }
    return Circle(radius);
  }

  static json.JsonAdapter<Circle> jsonAdapter() => CircleJsonAdapter();
}

final class RectJsonAdapter with json.JsonAdapter<Rect> {
  void encodeToJson(Rect x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Rect decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Rect.decodeFromJson(t, ic);
}

final class Rect implements Shape {
  final int width;
  final int height;

  const Rect(this.width, this.height);

  @override
  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('width');
    p.int32Value(width);
    p.objectKey('height');
    p.int32Value(height);
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Rect decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Rect JSON object'));
    final json.JsonSyntaxTree widthTree = obj.propertyValueOrThrow('width');
    final json.JsonNumeric widthJson = widthTree is json.JsonNumeric
        ? widthTree
        : (throw json.JsonShapeException('expected Int for width'));
    int width;
    try {
      width = widthJson.asInt32();
    } on temper.ParseException catch (failure) {
      throw temper.withCause(
        json.JsonShapeException('expected Int for width'),
        failure,
      );
    }
    final json.JsonSyntaxTree heightTree = obj.propertyValueOrThrow('height');
    final json.JsonNumeric heightJson = heightTree is json.JsonNumeric
        ? heightTree
        : (throw json.JsonShapeException('expected Int for height'));
    int height;
    try {
      height = heightJson.asInt32();
    } on temper.ParseException catch (failure2) {
      throw temper.withCause(
        json.JsonShapeException('expected Int for height'),
        failure2,
      );
    }
    return Rect(width, height);
  }

  static json.JsonAdapter<Rect> jsonAdapter() => RectJsonAdapter();
}

final class ShapeJsonAdapter with json.JsonAdapter<Shape> {
  void encodeToJson(Shape x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Shape decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Shape.decodeFromJson(t, ic);
}

sealed class Shape {
  void encodeToJson(json.JsonProducer p);

  /// Throws a [json.JsonException].
  static Shape decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Shape JSON object'));
    final json.JsonSyntaxTree? valueForRadius =
        obj.propertyValueOrNull('radius');
    if (valueForRadius != null) {
      return Circle.jsonAdapter().decodeFromJson(obj, ic);
    }
    if (valueForRadius == null) {
      return Rect.jsonAdapter().decodeFromJson(obj, ic);
    }
    throw json.JsonShapeException('expected one of Shape\'s JSON shapes');
  }

  static json.JsonAdapter<Shape> jsonAdapter() => ShapeJsonAdapter();
}

final class HelloJsonAdapter with json.JsonAdapter<Hello> {
  void encodeToJson(Hello x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Hello decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Hello.decodeFromJson(t, ic);
}

final class Hello implements Message {
  final String text;

  const Hello(this.text);

  @override
  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('text');
    p.stringValue(text);
    p.objectKey('kind');
    p.stringValue('hello');
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Hello decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Hello JSON object'));
    final json.JsonSyntaxTree textTree = obj.propertyValueOrThrow('text');
    final json.JsonString textJson = textTree is json.JsonString
        ? textTree
        : (throw json.JsonShapeException('expected String for text'));
    final String text = textJson.content;
    return Hello(text);
  }

  static json.JsonAdapter<Hello> jsonAdapter() => HelloJsonAdapter();
}

final class ByeJsonAdapter with json.JsonAdapter<Bye> {
  void encodeToJson(Bye x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Bye decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Bye.decodeFromJson(t, ic);
}

final class Bye implements Message {
  final String text;

  const Bye(this.text);

  @override
  void encodeToJson(json.JsonProducer p) {
    p.startObject();
    p.objectKey('text');
    p.stringValue(text);
    p.objectKey('kind');
    p.stringValue('bye');
    p.endObject();
  }

  /// Throws a [json.JsonException].
  static Bye decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Bye JSON object'));
    final json.JsonSyntaxTree textTree = obj.propertyValueOrThrow('text');
    final json.JsonString textJson = textTree is json.JsonString
        ? textTree
        : (throw json.JsonShapeException('expected String for text'));
    final String text = textJson.content;
    return Bye(text);
  }

  static json.JsonAdapter<Bye> jsonAdapter() => ByeJsonAdapter();
}

final class MessageJsonAdapter with json.JsonAdapter<Message> {
  void encodeToJson(Message x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Message decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Message.decodeFromJson(t, ic);
}

sealed class Message {
  void encodeToJson(json.JsonProducer p);

  /// Throws a [json.JsonException].
  static Message decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    final json.JsonObject obj = t is json.JsonObject
        ? t
        : (throw json.JsonShapeException('expected Message JSON object'));
    final json.JsonSyntaxTree? valueForKind = obj.propertyValueOrNull('kind');
    if (valueForKind != null && valueForKind is json.JsonString) {
      final String subject = (valueForKind as json.JsonString).content;
      if (subject == 'hello') {
        return Hello.jsonAdapter().decodeFromJson(obj, ic);
      } else if (subject == 'bye') {
        return Bye.jsonAdapter().decodeFromJson(obj, ic);
      }
    }
    throw json.JsonShapeException('expected one of Message\'s JSON shapes');
  }

  static json.JsonAdapter<Message> jsonAdapter() => MessageJsonAdapter();
}

final class CelsiusJsonAdapter with json.JsonAdapter<Celsius> {
  void encodeToJson(Celsius x, json.JsonProducer p) {
    x.encodeToJson(p);
  }

  /// Throws a [json.JsonException].
  Celsius decodeFromJson(json.JsonSyntaxTree t, json.InterchangeContext ic) =>
      Celsius.decodeFromJson(t, ic);
}

final class Celsius {
  final int degrees;

  const Celsius(this.degrees);

  void encodeToJson(json.JsonProducer p) {
    p.int32Value(degrees);
  }

  /// Throws a [json.JsonException].
  static Celsius decodeFromJson(
    json.JsonSyntaxTree t,
    json.InterchangeContext ic,
  ) {
    int t1;
    try {
      t1 = temper.cast<json.JsonNumeric>(t).asInt32();
    } on temper.ParseException catch (failure) {
      throw temper.withCause(
        json.JsonShapeException('expected degrees'),
        failure,
      );
    }
    return Celsius(t1);
  }

  static json.JsonAdapter<Celsius> jsonAdapter() => CelsiusJsonAdapter();
}

String encode<T>(json.JsonAdapter<T> adapter, T value) {
  final p = json.JsonTextProducer();
  adapter.encodeToJson(value, p);
  try {
    return p.toJsonString();
  } on json.JsonSyntaxException {
    return 'bad JSON';
  }
}

/// Throws a [json.JsonException].
T decode<T>(json.JsonAdapter<T> adapter, String text) {
  return adapter.decodeFromJson(
    json.parseJson(text),
    json.NullInterchangeContext.instance,
  );
}

void roundTrip<T>(json.JsonAdapter<T> adapter, T value) {
  final String text = encode(adapter, value);
  T back;
  try {
    back = decode(adapter, text);
  } on json.JsonException catch (failure) {
    temper.panic('panic', failure);
  }
  final String again = encode(adapter, back);
  print(again == text ? text : '$text became $again');
}

int shadowsImport() {
  var t = 0;
  final parseJson2 = 2;
  t = (t + parseJson2).toSigned(32);
  json.JsonSyntaxTree tree;
  try {
    tree = json.parseJson('3');
  } on json.JsonSyntaxException catch (failure) {
    temper.panic('panic', failure);
  }
  final json.JsonNumeric numeric = temper.cast<json.JsonNumeric>(tree);
  int t2;
  try {
    t2 = numeric.asInt32();
  } on temper.ParseException {
    t2 = -1;
  }
  return (t + t2).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  roundTrip(Point.jsonAdapter(), Point(1, -2));
  roundTrip(
    Record.jsonAdapter(),
    Record(
      'Ada',
      true,
      1.5,
      123456789012,
      null,
      temper.listOf(<Point>[Point(3, 4)]),
    ),
  );
  final List<Shape> shapes = temper.listOf(<Shape>[Circle(2), Rect(3, 4)]);
  roundTrip(json.listJsonAdapter(Shape.jsonAdapter()), shapes);
  final List<Message> messages =
      temper.listOf(<Message>[Hello('hi'), Bye('so long')]);
  roundTrip(json.listJsonAdapter(Message.jsonAdapter()), messages);
  roundTrip(Celsius.jsonAdapter(), Celsius(21));
  Shape shape;
  try {
    shape = decode(Shape.jsonAdapter(), '{"height": 6, "width": 5}');
  } on json.JsonException catch (failure) {
    temper.panic('panic', failure);
  }
  if (shape is Rect) {
    print('rect ${shape.width}x${shape.height}');
  } else {
    print('not a rect');
  }
  Record record;
  try {
    record = decode(
      Record.jsonAdapter(),
      '{"name": "Bo", "is-active": false, "score": 2, "big": 7, "nickname": "B", "points": []}',
    );
  } on json.JsonException catch (failure2) {
    temper.panic('panic', failure2);
  }
  final string = '${record.name} ${record.active} ';
  final String? subject1 = record.nickname;
  print(
    '$string${subject1 == null ? 'none' : subject1} ${record.points.length}',
  );
  String t3;
  try {
    decode(Point.jsonAdapter(), '{"x": 1}');
    t3 = 'decoded';
  } on json.JsonException catch (e) {
    t3 = temper.errorMessage(e);
  }
  print(t3);
  String t4;
  try {
    decode(Message.jsonAdapter(), '{"kind": "what", "text": "?"}');
    t4 = 'decoded';
  } on json.JsonException catch (e2) {
    t4 = temper.errorMessage(e2);
  }
  print(t4);
  print('shadows ${shadowsImport()}');
}
