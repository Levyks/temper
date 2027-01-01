// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/binary.dart' as binary;

String hex(Uint8List b) {
  final out = StringBuffer();
  var i = 0;
  while (i < b.length) {
    final int v = temper.bytesGetU8(b, i);
    if (v < 16) {
      out.write('0');
    }
    out.write(temper.intToString(v, 16));
    i = (i + 1).toSigned(32);
  }
  return out.toString();
}

Uint8List bytesOf(List<int> values) {
  final b = temper.BytesBuilder();
  final int length = values.length;
  var i = 0;
  while (i < length) {
    final int v = temper.listGet(values, i);
    i = (i + 1).toSigned(32);
    b.appendU8(v);
  }
  return b.toBytes();
}

final class Ints {
  late final int a;
  late final int b;
  late final int c;
  late final int d;
  late final int e;
  late final int f;
  late final int g;
  late final int h;

  Ints(int a, int b, int c, int d, int e, int f, int g, int h) {
    if (a < 0 || a > 255) {
      temper.panic('value $a out of range for u8');
    }
    this.a = a;
    if (b < -128 || b > 127) {
      temper.panic('value $b out of range for i8');
    }
    this.b = b;
    if (c < 0 || c > 65535) {
      temper.panic('value $c out of range for u16');
    }
    this.c = c;
    if (d < -32768 || d > 32767) {
      temper.panic('value $d out of range for i16');
    }
    this.d = d;
    this.e = e;
    this.f = f;
    if (g < 0 || g > 4294967295) {
      temper.panic('value $g out of range for u32');
    }
    this.g = g;
    if (h < 0 || h > 4294967295) {
      temper.panic('value $h out of range for u32');
    }
    this.h = h;
  }

  static const int byteSize = 22;

  static void encodeTo(Ints value, temper.BytesBuilder out) {
    out.appendU8(value.a);
    out.appendI8(value.b);
    out.appendU16Be(value.c);
    out.appendI16Le(value.d);
    out.appendI32Be(value.e);
    out.appendI32Le(value.f);
    out.appendU32Be(value.g);
    out.appendU32Le(value.h);
  }

  /// Throws a [binary.LayoutException].
  static Ints decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 22) {
      throw binary.LayoutTruncated(
        'Ints',
        offset,
        22,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int a2 = temper.bytesGetU8(bytes, offset);
    final int b2 = temper.bytesGetI8(bytes, (offset + 1).toSigned(32));
    final int c2 = temper.bytesGetU16Be(bytes, (offset + 2).toSigned(32));
    final int d2 = temper.bytesGetI16Le(bytes, (offset + 4).toSigned(32));
    final int e2 = temper.bytesGetI32Be(bytes, (offset + 6).toSigned(32));
    final int f2 = temper.bytesGetI32Le(bytes, (offset + 10).toSigned(32));
    final int g2 = temper.bytesGetU32Be(bytes, (offset + 14).toSigned(32));
    final int h2 = temper.bytesGetU32Le(bytes, (offset + 18).toSigned(32));
    return Ints(a2, b2, c2, d2, e2, f2, g2, h2);
  }

  /// Throws a [binary.LayoutException].
  static Ints decodeExact(Uint8List bytes) {
    if (bytes.length > 22) {
      throw binary.LayoutExtraBytes('Ints', 22, bytes.length);
    }
    return Ints.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Ints.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Wide {
  final int a;
  final int b;
  late final double c;
  late final double d;
  late final List<double> e;

  Wide(this.a, this.b, double c, double d, List<double> e) {
    final double rounded = temper.float64RoundToFloat32(c);
    if (rounded.compareTo(3.4028234663852886e38) > 0 &&
        c.compareTo(rounded) < 0) {
      temper.panic('value ${temper.float64ToString(c)} out of range for f32');
    }
    if (rounded.compareTo(-3.4028234663852886e38) < 0 &&
        c.compareTo(rounded) > 0) {
      temper.panic('value ${temper.float64ToString(c)} out of range for f32');
    }
    this.c = rounded;
    this.d = d;
    if (e.length != 2) {
      temper.panic('Wide.e needs length 2, not ${e.length}');
    }
    final int length = e.length;
    var i = 0;
    while (i < length) {
      final double e2_2 = temper.listGet(e, i);
      i = (i + 1).toSigned(32);
      final double rounded2 = temper.float64RoundToFloat32(e2_2);
      if (rounded2.compareTo(3.4028234663852886e38) > 0 &&
          e2_2.compareTo(rounded2) < 0) {
        temper.panic(
          'value ${temper.float64ToString(e2_2)} out of range for f32',
        );
      }
      if (rounded2.compareTo(-3.4028234663852886e38) < 0 &&
          e2_2.compareTo(rounded2) > 0) {
        temper.panic(
          'value ${temper.float64ToString(e2_2)} out of range for f32',
        );
      }
    }
    this.e = temper.listMap(e, (double e2) => temper.float64RoundToFloat32(e2));
  }

  static const int byteSize = 36;

  static void encodeTo(Wide value, temper.BytesBuilder out) {
    out.appendI64Le(value.a);
    out.appendI64Le(value.b);
    out.appendF32Le(value.c);
    out.appendF64Be(value.d);
    final List<double> list = value.e;
    final int length = list.length;
    var i = 0;
    while (i < length) {
      final double e2 = temper.listGet(list, i);
      i = (i + 1).toSigned(32);
      out.appendF32Be(e2);
    }
  }

  /// Throws a [binary.LayoutException].
  static Wide decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 36) {
      throw binary.LayoutTruncated(
        'Wide',
        offset,
        36,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int a2 = temper.bytesGetI64Le(bytes, offset);
    final int b2 = temper.bytesGetI64Le(bytes, (offset + 8).toSigned(32));
    final double c2 = temper.bytesGetF32Le(bytes, (offset + 16).toSigned(32));
    final double d2 = temper.bytesGetF64Be(bytes, (offset + 20).toSigned(32));
    final eBuilder = <double>[];
    var i2 = 0;
    while (i2 < 2) {
      final double item = temper.bytesGetF32Be(
        bytes,
        ((offset + 28).toSigned(32) + temper.int32Mul(i2, 4)).toSigned(32),
      );
      eBuilder.add(item);
      i2 = (i2 + 1).toSigned(32);
    }
    final List<double> e2 = List<double>.unmodifiable(eBuilder);
    return Wide(a2, b2, c2, d2, e2);
  }

  /// Throws a [binary.LayoutException].
  static Wide decodeExact(Uint8List bytes) {
    if (bytes.length > 36) {
      throw binary.LayoutExtraBytes('Wide', 36, bytes.length);
    }
    return Wide.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Wide.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Point {
  late final int x;
  late final int y;

  Point(int x, int y) {
    if (x < -32768 || x > 32767) {
      temper.panic('value $x out of range for i16');
    }
    this.x = x;
    if (y < -32768 || y > 32767) {
      temper.panic('value $y out of range for i16');
    }
    this.y = y;
  }

  static const int byteSize = 4;

  static void encodeTo(Point value, temper.BytesBuilder out) {
    out.appendI16Le(value.x);
    out.appendI16Le(value.y);
  }

  /// Throws a [binary.LayoutException].
  static Point decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 4) {
      throw binary.LayoutTruncated(
        'Point',
        offset,
        4,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int x2 = temper.bytesGetI16Le(bytes, offset);
    final int y2 = temper.bytesGetI16Le(bytes, (offset + 2).toSigned(32));
    return Point(x2, y2);
  }

  /// Throws a [binary.LayoutException].
  static Point decodeExact(Uint8List bytes) {
    if (bytes.length > 4) {
      throw binary.LayoutExtraBytes('Point', 4, bytes.length);
    }
    return Point.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Point.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Shape {
  final bool closed;
  late final int id;
  late final Point origin;
  late final List<Point> corners;
  late final Uint8List tag;
  late final List<int> weights;
  late final List<bool> flags;

  Shape(
    this.closed,
    int id,
    Point origin,
    List<Point> corners,
    Uint8List tag,
    List<int> weights,
    List<bool> flags,
  ) {
    if (id < 0 || id > 65535) {
      temper.panic('value $id out of range for u16');
    }
    this.id = id;
    this.origin = origin;
    if (corners.length != 2) {
      temper.panic('Shape.corners needs length 2, not ${corners.length}');
    }
    this.corners = corners;
    if (tag.length != 3) {
      temper.panic('Shape.tag needs length 3, not ${tag.length}');
    }
    this.tag = tag;
    if (weights.length != 3) {
      temper.panic('Shape.weights needs length 3, not ${weights.length}');
    }
    final int length = weights.length;
    var i = 0;
    while (i < length) {
      final int e2 = temper.listGet(weights, i);
      i = (i + 1).toSigned(32);
      if (e2 < 0 || e2 > 65535) {
        temper.panic('value $e2 out of range for u16');
      }
    }
    this.weights = weights;
    if (flags.length != 2) {
      temper.panic('Shape.flags needs length 2, not ${flags.length}');
    }
    this.flags = flags;
  }

  static final int byteSize =
      (18 + temper.int32Mul(Point.byteSize, 3)).toSigned(32);

  static void encodeTo(Shape value, temper.BytesBuilder out) {
    out.appendU8(value.closed ? 1 : 0);
    {
      var i = 0;
      while (i < 2) {
        out.appendU8(0);
        i = (i + 1).toSigned(32);
      }
    }
    out.appendU16Be(value.id);
    out.appendU8(0);
    Point.encodeTo(value.origin, out);
    {
      final List<Point> list = value.corners;
      final int length = list.length;
      var i = 0;
      while (i < length) {
        final Point e = temper.listGet(list, i);
        i = (i + 1).toSigned(32);
        Point.encodeTo(e, out);
      }
    }
    out.append(value.tag);
    {
      final List<int> list = value.weights;
      final int length = list.length;
      var i = 0;
      while (i < length) {
        final int e2 = temper.listGet(list, i);
        i = (i + 1).toSigned(32);
        out.appendU16Le(e2);
      }
    }
    {
      final List<bool> list = value.flags;
      final int length = list.length;
      var i = 0;
      while (i < length) {
        final bool e3 = temper.listGet(list, i);
        i = (i + 1).toSigned(32);
        out.appendU8(e3 ? 1 : 0);
      }
    }
    out.appendU8(0);
  }

  /// Throws a [binary.LayoutException].
  static Shape decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < Shape.byteSize) {
      throw binary.LayoutTruncated(
        'Shape',
        offset,
        Shape.byteSize,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int byte = temper.bytesGetU8(bytes, offset);
    if (byte > 1) {
      throw binary.LayoutBadBoolean('Shape', 'closed', offset);
    }
    final bool closed2 = byte == 1;
    final int id2 = temper.bytesGetU16Be(bytes, (offset + 3).toSigned(32));
    if (temper.bytesGetU8(bytes, (offset + 5).toSigned(32)) != 0) {
      throw binary.LayoutBadPadding(
        'Shape',
        'origin',
        (offset + 5).toSigned(32),
      );
    }
    final Point origin2 = Point.decode(bytes, (offset + 6).toSigned(32));
    final cornersBuilder = <Point>[];
    var i2 = 0;
    while (i2 < 2) {
      final Point item = Point.decode(
        bytes,
        (((offset + 6).toSigned(32) + Point.byteSize).toSigned(32) +
            temper.int32Mul(i2, Point.byteSize)).toSigned(32),
      );
      cornersBuilder.add(item);
      i2 = (i2 + 1).toSigned(32);
    }
    final List<Point> corners2 = List<Point>.unmodifiable(cornersBuilder);
    final Uint8List tag2 = temper.bytesSlice(
      bytes,
      ((offset + 6).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32),
      (((offset + 6).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32) +
          3).toSigned(32),
    );
    final weightsBuilder = <int>[];
    var i3 = 0;
    while (i3 < 3) {
      final int item2 = temper.bytesGetU16Le(
        bytes,
        (((offset + 9).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32) +
            temper.int32Mul(i3, 2)).toSigned(32),
      );
      weightsBuilder.add(item2);
      i3 = (i3 + 1).toSigned(32);
    }
    final List<int> weights2 = List<int>.unmodifiable(weightsBuilder);
    final flagsBuilder = <bool>[];
    var i4 = 0;
    while (i4 < 2) {
      final int byte2 = temper.bytesGetU8(
        bytes,
        (((offset + 15).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32) +
            temper.int32Mul(i4, 1)).toSigned(32),
      );
      if (byte2 > 1) {
        throw binary.LayoutBadBoolean(
          'Shape',
          'flags',
          (((offset + 15).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32) +
              temper.int32Mul(i4, 1)).toSigned(32),
        );
      }
      final bool item3 = byte2 == 1;
      flagsBuilder.add(item3);
      i4 = (i4 + 1).toSigned(32);
    }
    final List<bool> flags2 = List<bool>.unmodifiable(flagsBuilder);
    if (temper.bytesGetU8(
      bytes,
      ((offset + 17).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32),
    ) != 0) {
      throw binary.LayoutBadPadding(
        'Shape',
        null,
        ((offset + 17).toSigned(32) + temper.int32Mul(Point.byteSize, 3)).toSigned(32),
      );
    }
    return Shape(closed2, id2, origin2, corners2, tag2, weights2, flags2);
  }

  /// Throws a [binary.LayoutException].
  static Shape decodeExact(Uint8List bytes) {
    if (bytes.length > Shape.byteSize) {
      throw binary.LayoutExtraBytes('Shape', Shape.byteSize, bytes.length);
    }
    return Shape.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Shape.encodeTo(this, out);
    return out.toBytes();
  }
}

late final Uint8List _shapeBytes;

Uint8List get shapeBytes {
  $init();
  return _shapeBytes;
}

String tryShape(Uint8List b) {
  try {
    return hex(Shape.decode(b, 0).encode());
  } on binary.LayoutException catch (e) {
    return temper.errorMessage(e);
  }
}

Uint8List changed(int at, int value) {
  final b = temper.BytesBuilder();
  b.append(shapeBytes);
  b.setU8(at, value);
  return b.toBytes();
}

final class Marker {
  static const int byteSize = 0;

  static void encodeTo(Marker value, temper.BytesBuilder out) {}

  /// Throws a [binary.LayoutException].
  static Marker decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 0) {
      throw binary.LayoutTruncated(
        'Marker',
        offset,
        0,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    return Marker();
  }

  /// Throws a [binary.LayoutException].
  static Marker decodeExact(Uint8List bytes) {
    if (bytes.length > 0) {
      throw binary.LayoutExtraBytes('Marker', 0, bytes.length);
    }
    return Marker.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Marker.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Switch {
  final bool on;

  const Switch(this.on);

  static const int byteSize = 1;

  static void encodeTo(Switch value, temper.BytesBuilder out) {
    out.appendU8(value.on ? 1 : 0);
  }

  /// Throws a [binary.LayoutException].
  static Switch decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 1) {
      throw binary.LayoutTruncated(
        'Switch',
        offset,
        1,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int byte = temper.bytesGetU8(bytes, offset);
    if (byte > 1) {
      throw binary.LayoutBadBoolean('Switch', 'on', offset);
    }
    final bool on2 = byte == 1;
    return Switch(on2);
  }

  /// Throws a [binary.LayoutException].
  static Switch decodeExact(Uint8List bytes) {
    if (bytes.length > 1) {
      throw binary.LayoutExtraBytes('Switch', 1, bytes.length);
    }
    return Switch.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Switch.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Panel {
  late final int id;
  late final List<Switch> switches;

  Panel(int id, List<Switch> switches) {
    if (id < 0 || id > 255) {
      temper.panic('value $id out of range for u8');
    }
    this.id = id;
    if (switches.length != 2) {
      temper.panic('Panel.switches needs length 2, not ${switches.length}');
    }
    this.switches = switches;
  }

  static final int byteSize =
      (1 + temper.int32Mul(Switch.byteSize, 2)).toSigned(32);

  static void encodeTo(Panel value, temper.BytesBuilder out) {
    out.appendU8(value.id);
    final List<Switch> list = value.switches;
    final int length = list.length;
    var i = 0;
    while (i < length) {
      final Switch e = temper.listGet(list, i);
      i = (i + 1).toSigned(32);
      Switch.encodeTo(e, out);
    }
  }

  /// Throws a [binary.LayoutException].
  static Panel decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < Panel.byteSize) {
      throw binary.LayoutTruncated(
        'Panel',
        offset,
        Panel.byteSize,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int id2 = temper.bytesGetU8(bytes, offset);
    final switchesBuilder = <Switch>[];
    var i2 = 0;
    while (i2 < 2) {
      final Switch item = Switch.decode(
        bytes,
        ((offset + 1).toSigned(32) + temper.int32Mul(i2, Switch.byteSize)).toSigned(32),
      );
      switchesBuilder.add(item);
      i2 = (i2 + 1).toSigned(32);
    }
    final List<Switch> switches2 = List<Switch>.unmodifiable(switchesBuilder);
    return Panel(id2, switches2);
  }

  /// Throws a [binary.LayoutException].
  static Panel decodeExact(Uint8List bytes) {
    if (bytes.length > Panel.byteSize) {
      throw binary.LayoutExtraBytes('Panel', Panel.byteSize, bytes.length);
    }
    return Panel.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Panel.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Ihdr {
  late final int width;
  late final int height;
  late final int bitDepth;
  late final int colorType;
  late final int compressionMethod;
  late final int filterMethod;
  late final int interlaceMethod;

  Ihdr(
    int width,
    int height,
    int bitDepth,
    int colorType,
    int compressionMethod,
    int filterMethod,
    int interlaceMethod,
  ) {
    if (width < 0 || width > 4294967295) {
      temper.panic('value $width out of range for u32');
    }
    this.width = width;
    if (height < 0 || height > 4294967295) {
      temper.panic('value $height out of range for u32');
    }
    this.height = height;
    if (bitDepth < 0 || bitDepth > 255) {
      temper.panic('value $bitDepth out of range for u8');
    }
    this.bitDepth = bitDepth;
    if (colorType < 0 || colorType > 255) {
      temper.panic('value $colorType out of range for u8');
    }
    this.colorType = colorType;
    if (compressionMethod < 0 || compressionMethod > 255) {
      temper.panic('value $compressionMethod out of range for u8');
    }
    this.compressionMethod = compressionMethod;
    if (filterMethod < 0 || filterMethod > 255) {
      temper.panic('value $filterMethod out of range for u8');
    }
    this.filterMethod = filterMethod;
    if (interlaceMethod < 0 || interlaceMethod > 255) {
      temper.panic('value $interlaceMethod out of range for u8');
    }
    this.interlaceMethod = interlaceMethod;
  }

  static const int byteSize = 13;

  static void encodeTo(Ihdr value, temper.BytesBuilder out) {
    out.appendU32Be(value.width);
    out.appendU32Be(value.height);
    out.appendU8(value.bitDepth);
    out.appendU8(value.colorType);
    out.appendU8(value.compressionMethod);
    out.appendU8(value.filterMethod);
    out.appendU8(value.interlaceMethod);
  }

  /// Throws a [binary.LayoutException].
  static Ihdr decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 13) {
      throw binary.LayoutTruncated(
        'Ihdr',
        offset,
        13,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int width2 = temper.bytesGetU32Be(bytes, offset);
    final int height2 = temper.bytesGetU32Be(bytes, (offset + 4).toSigned(32));
    final int bitDepth2 = temper.bytesGetU8(bytes, (offset + 8).toSigned(32));
    final int colorType2 = temper.bytesGetU8(bytes, (offset + 9).toSigned(32));
    final int compressionMethod2 =
        temper.bytesGetU8(bytes, (offset + 10).toSigned(32));
    final int filterMethod2 =
        temper.bytesGetU8(bytes, (offset + 11).toSigned(32));
    final int interlaceMethod2 =
        temper.bytesGetU8(bytes, (offset + 12).toSigned(32));
    return Ihdr(
      width2,
      height2,
      bitDepth2,
      colorType2,
      compressionMethod2,
      filterMethod2,
      interlaceMethod2,
    );
  }

  /// Throws a [binary.LayoutException].
  static Ihdr decodeExact(Uint8List bytes) {
    if (bytes.length > 13) {
      throw binary.LayoutExtraBytes('Ihdr', 13, bytes.length);
    }
    return Ihdr.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Ihdr.encodeTo(this, out);
    return out.toBytes();
  }
}

Uint8List ihdrByHand(Ihdr h) {
  final out = temper.BytesBuilder();
  out.appendU32Be(h.width);
  out.appendU32Be(h.height);
  out.appendU8(h.bitDepth);
  out.appendU8(h.colorType);
  out.appendU8(h.compressionMethod);
  out.appendU8(h.filterMethod);
  out.appendU8(h.interlaceMethod);
  return out.toBytes();
}

final class WasmPreamble {
  late final Uint8List magic;
  late final int version;

  WasmPreamble(Uint8List magic, int version) {
    if (magic.length != 4) {
      temper.panic('WasmPreamble.magic needs length 4, not ${magic.length}');
    }
    this.magic = magic;
    if (version < 0 || version > 4294967295) {
      temper.panic('value $version out of range for u32');
    }
    this.version = version;
  }

  static const int byteSize = 8;

  static void encodeTo(WasmPreamble value, temper.BytesBuilder out) {
    out.append(value.magic);
    out.appendU32Le(value.version);
  }

  /// Throws a [binary.LayoutException].
  static WasmPreamble decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 8) {
      throw binary.LayoutTruncated(
        'WasmPreamble',
        offset,
        8,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final Uint8List magic2 =
        temper.bytesSlice(bytes, offset, (offset + 4).toSigned(32));
    final int version2 = temper.bytesGetU32Le(bytes, (offset + 4).toSigned(32));
    return WasmPreamble(magic2, version2);
  }

  /// Throws a [binary.LayoutException].
  static WasmPreamble decodeExact(Uint8List bytes) {
    if (bytes.length > 8) {
      throw binary.LayoutExtraBytes('WasmPreamble', 8, bytes.length);
    }
    return WasmPreamble.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    WasmPreamble.encodeTo(this, out);
    return out.toBytes();
  }
}

late final Uint8List _wasmMagic;

Uint8List get wasmMagic {
  $init();
  return _wasmMagic;
}

bool isWasm(Uint8List b) {
  if (b.length >= WasmPreamble.byteSize) {
    WasmPreamble t1;
    try {
      t1 = WasmPreamble.decode(b, 0);
    } on binary.LayoutException catch (failure) {
      temper.panic('panic', failure);
    }
    return temper.bytesEqual(t1.magic, wasmMagic);
  } else {
    return false;
  }
}

final class After {
  late final int n;

  After(int n) {
    if (n < 0 || n > 65535) {
      temper.panic('value $n out of range for u16');
    }
    this.n = n;
  }

  static const int byteSize = 2;

  static void encodeTo(After value, temper.BytesBuilder out) {
    out.appendU16Be(value.n);
  }

  /// Throws a [binary.LayoutException].
  static After decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 2) {
      throw binary.LayoutTruncated(
        'After',
        offset,
        2,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int n2 = temper.bytesGetU16Be(bytes, offset);
    return After(n2);
  }

  /// Throws a [binary.LayoutException].
  static After decodeExact(Uint8List bytes) {
    if (bytes.length > 2) {
      throw binary.LayoutExtraBytes('After', 2, bytes.length);
    }
    return After.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    After.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Before {
  late final int tag;
  late final After after;

  Before(int tag, After after) {
    if (tag < 0 || tag > 255) {
      temper.panic('value $tag out of range for u8');
    }
    this.tag = tag;
    this.after = after;
  }

  static final int byteSize = (1 + After.byteSize).toSigned(32);

  static void encodeTo(Before value, temper.BytesBuilder out) {
    out.appendU8(value.tag);
    After.encodeTo(value.after, out);
  }

  /// Throws a [binary.LayoutException].
  static Before decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < Before.byteSize) {
      throw binary.LayoutTruncated(
        'Before',
        offset,
        Before.byteSize,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    final int tag2 = temper.bytesGetU8(bytes, offset);
    final After after2 = After.decode(bytes, (offset + 1).toSigned(32));
    return Before(tag2, after2);
  }

  /// Throws a [binary.LayoutException].
  static Before decodeExact(Uint8List bytes) {
    if (bytes.length > Before.byteSize) {
      throw binary.LayoutExtraBytes('Before', Before.byteSize, bytes.length);
    }
    return Before.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Before.encodeTo(this, out);
    return out.toBytes();
  }
}

final class Padded {
  late final List<bool> flags;

  Padded(List<bool> flags) {
    if (flags.length != 2) {
      temper.panic('Padded.flags needs length 2, not ${flags.length}');
    }
    this.flags = flags;
  }

  static const int byteSize = 7;

  static void encodeTo(Padded value, temper.BytesBuilder out) {
    {
      var i = 0;
      while (i < 3) {
        out.appendU8(0);
        i = (i + 1).toSigned(32);
      }
    }
    {
      final List<bool> list = value.flags;
      final int length = list.length;
      var i = 0;
      while (i < length) {
        final bool e = temper.listGet(list, i);
        i = (i + 1).toSigned(32);
        out.appendU8(e ? 1 : 0);
      }
    }
    {
      var i = 0;
      while (i < 2) {
        out.appendU8(0);
        i = (i + 1).toSigned(32);
      }
    }
  }

  /// Throws a [binary.LayoutException].
  static Padded decode(Uint8List bytes, int offset) {
    if (offset < 0) {
      temper.panic('index $offset out of bounds for length ${bytes.length}');
    }
    if ((bytes.length - offset).toSigned(32) < 7) {
      throw binary.LayoutTruncated(
        'Padded',
        offset,
        7,
        offset < bytes.length ? (bytes.length - offset).toSigned(32) : 0,
      );
    }
    var i2 = 0;
    while (i2 < 3) {
      if (temper.bytesGetU8(bytes, (offset + i2).toSigned(32)) != 0) {
        throw binary.LayoutBadPadding(
          'Padded',
          'flags',
          (offset + i2).toSigned(32),
        );
      }
      i2 = (i2 + 1).toSigned(32);
    }
    final flagsBuilder = <bool>[];
    var i3 = 0;
    while (i3 < 2) {
      final int byte = temper.bytesGetU8(
        bytes,
        ((offset + 3).toSigned(32) + temper.int32Mul(i3, 1)).toSigned(32),
      );
      if (byte > 1) {
        throw binary.LayoutBadBoolean(
          'Padded',
          'flags',
          ((offset + 3).toSigned(32) + temper.int32Mul(i3, 1)).toSigned(32),
        );
      }
      final bool item = byte == 1;
      flagsBuilder.add(item);
      i3 = (i3 + 1).toSigned(32);
    }
    final List<bool> flags2 = List<bool>.unmodifiable(flagsBuilder);
    return Padded(flags2);
  }

  /// Throws a [binary.LayoutException].
  static Padded decodeExact(Uint8List bytes) {
    if (bytes.length > 7) {
      throw binary.LayoutExtraBytes('Padded', 7, bytes.length);
    }
    return Padded.decode(bytes, 0);
  }

  Uint8List encode() {
    final out = temper.BytesBuilder();
    Padded.encodeTo(this, out);
    return out.toBytes();
  }
}

late final Uint8List _paddedBytes;

Uint8List get paddedBytes {
  $init();
  return _paddedBytes;
}

String paddedChanged(int at) {
  final b = temper.BytesBuilder();
  b.append(paddedBytes);
  b.setU8(at, 9);
  try {
    return hex(Padded.decode(b.toBytes(), 0).encode());
  } on binary.LayoutException catch (e) {
    return temper.errorMessage(e);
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
  final ints = Ints(255, -128, 65535, -2, -1, 258, 4294967295, 16909060);
  final Uint8List intBytes = ints.encode();
  print('Ints ${Ints.byteSize}: ${hex(intBytes)}');
  Ints intsBack;
  try {
    intsBack = Ints.decodeExact(intBytes);
  } on binary.LayoutException catch (failure) {
    temper.panic('panic', failure);
  }
  print(
    '${intsBack.a} ${intsBack.b} ${intsBack.c} ${intsBack.d} ${intsBack.e} ${intsBack.f} ${intsBack.g} ${intsBack.h}',
  );
  final two = 2.0;
  final double largest =
      (two - temper.float64Pow(two, -23.0)) * temper.float64Pow(two, 127.0);
  final int int64Min = temper.int64(-2147483648, 1) - 1;
  final wide = Wide(
    int64Min,
    -1,
    0.3333333333333333,
    1.5,
    temper.listOf(<double>[largest + temper.float64Pow(two, 102.0), -0.0]),
  );
  final Uint8List wideBytes = wide.encode();
  print('Wide ${Wide.byteSize}: ${hex(wideBytes)}');
  final double top = temper.listGet(wide.e, 0);
  print(
    '${wide.a} ${wide.b} ${temper.float64ToString(wide.c)} ${wide.c.compareTo(0.3333333333333333) == 0} ${top.compareTo(largest) == 0}',
  );
  Wide wideBack;
  try {
    wideBack = Wide.decodeExact(wideBytes);
  } on binary.LayoutException catch (failure2) {
    temper.panic('panic', failure2);
  }
  print(
    '${wideBack.a == wide.a} ${wideBack.b} ${wideBack.c.compareTo(wide.c) == 0} ${temper.float64ToString(wideBack.d)} ${temper.listGet(wideBack.e, 0).compareTo(temper.listGet(wide.e, 0)) == 0} ${temper.float64ToString(temper.listGet(wideBack.e, 1))}',
  );
  final nans = temper.BytesBuilder();
  nans.appendI64Le(0);
  nans.appendI64Le(0);
  nans.appendU32Le(2143289345);
  nans.appendI64Be(temper.int64(2146435072, 1));
  nans.appendU32Be(2143289345);
  nans.appendU32Be(0);
  final Uint8List nanBytes = nans.toBytes();
  Wide nanWide;
  try {
    nanWide = Wide.decodeExact(nanBytes);
  } on binary.LayoutException catch (failure3) {
    temper.panic('panic', failure3);
  }
  print(
    '${temper.float64ToString(nanWide.c)} ${temper.float64ToString(nanWide.d)} ${temper.float64ToString(temper.listGet(nanWide.e, 0))}',
  );
  print(hex(nanBytes));
  print(hex(nanWide.encode()));
  print(
    hex(
      Wide(
        0,
        0,
        double.nan,
        double.nan,
        temper.listOf(<double>[double.nan, 0.0]),
      ).encode(),
    ),
  );
  final shape = Shape(
    true,
    258,
    Point(-1, 2),
    temper.listOf(<Point>[Point(1, 0), Point(0, -2)]),
    bytesOf(const <int>[65, 66, 67]),
    const <int>[1, 256, 65535],
    const <bool>[false, true],
  );
  _shapeBytes = shape.encode();
  print('Shape ${Shape.byteSize}: ${hex(_shapeBytes)}');
  Shape shapeBack;
  try {
    shapeBack = Shape.decode(_shapeBytes, 0);
  } on binary.LayoutException catch (failure4) {
    temper.panic('panic', failure4);
  }
  print(
    '${shapeBack.closed} ${shapeBack.id} ${shapeBack.origin.x},${shapeBack.origin.y} ${temper.listGet(shapeBack.corners, 1).y} ${hex(shapeBack.tag)} ${temper.listGet(shapeBack.weights, 2)} ${temper.listGet(shapeBack.flags, 1)}',
  );
  print('again: ${temper.bytesEqual(shapeBack.encode(), _shapeBytes)}');
  Point point;
  try {
    point = Point.decode(bytesOf(const <int>[9, 9, 1, 0, 2, 0]), 2);
  } on binary.LayoutException catch (failure5) {
    temper.panic('panic', failure5);
  }
  print('point at 2: ${point.x},${point.y}');
  print('short: ${tryShape(temper.bytesSlice(_shapeBytes, 0, 29))}');
  String t2;
  try {
    Point.decode(intBytes, intBytes.length);
    t2 = 'decoded';
  } on binary.LayoutException catch (e) {
    t2 = temper.errorMessage(e);
  }
  print('at the end: $t2');
  print('bad Boolean: ${tryShape(changed(0, 2))}');
  print('checked padding: ${tryShape(changed(5, 1))}');
  print('checked trailing padding: ${tryShape(changed(29, 1))}');
  print('unchecked padding: ${tryShape(changed(1, 7))}');
  final Uint8List longer = bytesOf(const <int>[1, 2, 3, 4, 5]);
  String t3;
  try {
    Point.decodeExact(longer);
    t3 = 'decoded';
  } on binary.LayoutException catch (e2) {
    t3 = temper.errorMessage(e2);
  }
  print('exact, extra byte: $t3');
  Point t4;
  try {
    t4 = Point.decode(longer, 0);
  } on binary.LayoutException catch (failure6) {
    temper.panic('panic', failure6);
  }
  print('prefix of longer: ${t4.y}');
  final string = 'no bytes, at the end: ${Marker.byteSize} ';
  String t5;
  try {
    Marker.decode(intBytes, intBytes.length);
    t5 = 'decoded';
  } on binary.LayoutException {
    t5 = 'failed';
  }
  print('$string$t5');
  String t6;
  try {
    Panel.decodeExact(bytesOf(const <int>[7, 1, 3]));
    t6 = 'decoded';
  } on binary.LayoutException catch (e3) {
    t6 = temper.errorMessage(e3);
  }
  print('nested: $t6');
  String kind;
  try {
    Point.decode(longer, 3);
    kind = 'decoded';
  } on binary.LayoutException catch (e4) {
    kind = e4 is binary.LayoutTruncated
        ? 'truncated: ${(e4.needed - e4.available).toSigned(32)} more'
        : 'other';
  }
  print(kind);
  final Uint8List chunk =
      bytesOf(const <int>[0, 0, 0, 64, 0, 0, 0, 78, 8, 6, 0, 0, 0]);
  Ihdr ihdr;
  try {
    ihdr = Ihdr.decodeExact(chunk);
  } on binary.LayoutException catch (failure7) {
    temper.panic('panic', failure7);
  }
  print(
    'IHDR ${Ihdr.byteSize}: ${ihdr.width} x ${ihdr.height}, depth ${ihdr.bitDepth}, color type ${ihdr.colorType}, interlace ${ihdr.interlaceMethod}',
  );
  print(
    '${hex(ihdr.encode())} ${temper.bytesEqual(ihdr.encode(), ihdrByHand(ihdr))} ${temper.bytesEqual(ihdr.encode(), chunk)}',
  );
  _wasmMagic = bytesOf(const <int>[0, 97, 115, 109]);
  final Uint8List module =
      bytesOf(const <int>[0, 97, 115, 109, 1, 0, 0, 0, 1, 4]);
  WasmPreamble preamble;
  try {
    preamble = WasmPreamble.decode(module, 0);
  } on binary.LayoutException catch (failure8) {
    temper.panic('panic', failure8);
  }
  print('wasm ${isWasm(module)} ${isWasm(chunk)} version ${preamble.version}');
  print(hex(WasmPreamble(preamble.magic, 1).encode()));
  final before = Before(1, After(2));
  Before beforeBack;
  try {
    beforeBack = Before.decodeExact(before.encode());
  } on binary.LayoutException catch (failure9) {
    temper.panic('panic', failure9);
  }
  print(
    'Before ${Before.byteSize}: ${hex(before.encode())} ${beforeBack.after.n}',
  );
  final padded = Padded(const <bool>[true, false]);
  _paddedBytes = padded.encode();
  print('Padded ${Padded.byteSize}: ${hex(_paddedBytes)}');
  print('wide checked padding: ${paddedChanged(2)}');
  print('bad Boolean in a list: ${paddedChanged(4)}');
  print('unchecked trailing padding: ${paddedChanged(6)}');
  final small = Ihdr(100, 78, 8, 6, 0, 0, 0);
  final wider = Ihdr(
    4294967295,
    small.height,
    small.bitDepth,
    small.colorType,
    small.compressionMethod,
    small.filterMethod,
    small.interlaceMethod,
  );
  print('spread ${small.width} ${wider.width} ${wider.height}');
  final tooWide = Ihdr(
    4294967296,
    small.height,
    small.bitDepth,
    small.colorType,
    small.compressionMethod,
    small.filterMethod,
    small.interlaceMethod,
  );
  print('made ${tooWide.width}');
}
