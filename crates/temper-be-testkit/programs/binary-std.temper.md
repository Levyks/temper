# Binary std

`std/binary` (RFC 663): its reader, hex, base64, varints, and unsigned
`Int64` and `Int` helpers, against published test vectors: RFC 4648's section 10
for base16 and base64, Wikipedia's LEB128 example (624485 is `E5 8E
26`), and Protocol Buffers' (150 is `96 01`, and its zigzag table).

    let {
      BytesReader, toHex, fromHex, toBase64, fromBase64, toBase64Url,
      fromBase64Url, appendUleb128, appendZigzag, zigzagEncode,
      zigzagDecode, compareUnsigned, divUnsigned, remUnsigned,
      toUnsignedString, toUnsigned64, compareUnsigned32, divUnsigned32,
      remUnsigned32, toUnsignedString32, Truncated,
    } = import("std/binary");

    let bytesOf(values: List<Int>): Bytes {
      let b = new BytesBuilder();
      for (let v of values) { b.appendU8(v); }
      b.toBytes()
    }

RFC 4648's vectors, each a prefix of "foobar".

    for (var n = 0; n <= 6; n += 1) {
      let bytes = "foobar".toUtf8().slice(0, n);
      let base64 = toBase64(bytes);
      let back = fromBase64(base64) orelse bytesOf([0xEE]);
      let digits = toHex(bytes);
      let again = fromHex(digits) orelse bytesOf([0xEE]);
      console.log("[${base64}] [${digits}] ${back == bytes} ${again == bytes}");
    }
    let foobar = "foobar".toUtf8();
    let upper = fromHex("666F6F626172") orelse bytesOf([]);
    console.log("${upper == foobar}");

Strict decoders: whitespace, padding where encoding gives none or too
much, a character outside the alphabet, and leftover bits that aren't
zero each fail; the URL alphabet, unpadded.

    for (let text of ["Zm9v YmFy", "Zg=", "Zg===", "Zm9vYg==Zg==", "Zh==", "Zm8_", "Z"]) {
      console.log("${text}: ${(fromBase64(text) orelse bytesOf([])).length}");
    }
    let ff = bytesOf([0xFF, 0xFE]);
    let urlDecoded = fromBase64Url("__4") orelse bytesOf([]);
    let urlPadded = fromBase64Url("__4=") orelse bytesOf([]);
    console.log("${toBase64(ff)} ${toBase64Url(ff)} ${toHex(urlDecoded)} ${urlPadded.length}");
    let odd = fromHex("abc") orelse bytesOf([]);
    let spaced = fromHex("ab cd") orelse bytesOf([]);
    let mixed = fromHex("ABcd") orelse bytesOf([]);
    console.log("${odd.length} ${spaced.length} ${toHex(mixed)}");

Varints: LEB128 and zigzag, written and read back; a varint past the
end or longer than 64 bits fails, and leaves the reader where it was.

    let out = new BytesBuilder();
    appendUleb128(out, 624485i64);
    appendUleb128(out, 150i64);
    appendUleb128(out, -1i64);
    for (let v of [0i64, -1i64, 1i64, -2i64, 2147483647i64, -2147483648i64]) {
      appendZigzag(out, v);
    }
    let varints = out.toBytes();
    console.log(toHex(varints));
    let reader = new BytesReader(varints);
    console.log(
      "${reader.readUleb128() orelse -9i64} ${reader.readUleb128() orelse -9i64} ${toUnsignedString(reader.readUleb128() orelse -9i64)} ${reader.position}"
    );
    let zigzags = new StringBuilder();
    for (var i = 0; i < 6; i += 1) {
      zigzags.append(" ${reader.readZigzag() orelse -9i64}");
    }
    console.log("zigzag:${zigzags.toString()} ${reader.remaining}");
    console.log("${zigzagEncode(2147483647i64)} ${zigzagEncode(-2147483648i64)} ${zigzagDecode(4294967295i64)}");
    let sixtyFiveBits = new BytesBuilder();
    for (var i = 0; i < 9; i += 1) { sixtyFiveBits.appendU8(0x80); }
    sixtyFiveBits.appendU8(0x02);
    let tooLong = new BytesReader(sixtyFiveBits.toBytes());
    let truncated = new BytesReader(bytesOf([0x01, 0xE5, 0x8E]), 1);
    console.log(
      "${tooLong.readUleb128() orelse -9i64} ${tooLong.position} ${truncated.readUleb128() orelse -9i64} ${truncated.position}"
    );

The reader's typed reads, and a failed read leaving the position as it
was.

    let r = new BytesReader(bytesOf([0x01, 0x02, 0x03, 0x04, 0x05]));
    console.log(
      "${r.readU16Be() orelse -1} ${r.readU16Le() orelse -1} ${r.readU16Be() orelse -1} ${r.position} ${r.remaining} ${toHex(r.readBytes(1) orelse bytesOf([]))} ${r.remaining}"
    );

A reader may start past the end, at an offset read from the input;
every read from there fails, and it has none remaining.

    let past = new BytesReader(bytesOf([0x01]), 5);
    console.log("${past.readU8() orelse -1} ${past.position} ${past.remaining}");

What fails says where, never what the input was: a short read, a digit
without its pair, characters outside the alphabet, padding missing, too
long, or before more digits, bits left over, and varints cut short and
too long. A read that throws leaves the position as it was.

    let hexError(text: String): String {
      do { toHex(fromHex(text)) } catch (e) { e.message }
    }
    let base64Error(text: String): String {
      do { toHex(fromBase64(text)) } catch (e) { e.message }
    }
    console.log("abc: ${hexError("abc")}");
    console.log("ab cd: ${hexError("ab cd")}");
    for (let text of ["Zm9v YmFy", "Z", "Zg", "Zg=", "Zg===", "Zm9v=", "Zg==Zg==", "Zh==", "Zm9="]) {
      console.log("${text}: ${base64Error(text)}");
    }
    console.log("Zg== as URL: ${do { toHex(fromBase64Url("Zg==")) } catch (e) { e.message }}");
    let short = new BytesReader(bytesOf([1, 2, 3, 0x80]));
    let before = short.readU8() orelse panic();
    let reading = do { short.readU32Be().toString() } catch (e) { "${e.message}, ${e.needed} - ${e.available}" };
    console.log("${reading}, at ${short.position}");
    short.skip(2) orelse panic();
    let varint = do { short.readUleb128().toString() } catch (e) {
      when (e) {
        is Truncated -> "cut short: ${e.message}";
        else -> e.message;
      }
    };
    console.log("${varint}, at ${short.position}");
    console.log("${do { tooLong.readZigzag().toString() } catch (e) { e.message }}, at ${tooLong.position}");
    console.log(do { past.readU8().toString() } catch (e) { e.message });

Unsigned `Int64`s, at 0xFFFFFFFFFFFFFFFF, which is -1.

    console.log("${toUnsignedString(-1i64)} ${compareUnsigned(-1i64, 1i64)} ${compareUnsigned(1i64, -1i64)} ${compareUnsigned(-2i64, -2i64)}");
    let tenth = divUnsigned(-1i64, 10i64);
    let lastDigit = remUnsigned(-1i64, 10i64);
    let byHuge = divUnsigned(-1i64, -2i64);
    let smallByHuge = divUnsigned(5i64, -2i64);
    console.log("${tenth} ${lastDigit} ${byHuge} ${smallByHuge}");

Unsigned `Int`s at the edges of 32 bits: every pair's comparison,
quotient, and remainder agrees with the same arithmetic on the values
widened to `Int64`, which holds them all.

    let edges = [0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, -2147483648, -2147483647, -10, -2, -1];
    var pairs = 0;
    var wrong = 0;
    for (let a of edges) {
      for (let b of edges) {
        let wideA = toUnsigned64(a);
        let wideB = toUnsigned64(b);
        let order = if (wideA < wideB) { -1 } else if (wideA > wideB) { 1 } else { 0 };
        if (compareUnsigned32(a, b) != order) { wrong += 1; }
        if (b != 0) {
          let quotient = divUnsigned32(a, b);
          let rest = remUnsigned32(a, b);
          if (toUnsigned64(quotient) != (wideA / wideB)) { wrong += 1; }
          if (toUnsigned64(rest) != (wideA % wideB)) { wrong += 1; }
        }
        pairs += 1;
      }
    }
    console.log("${pairs} pairs, ${wrong} wrong");
    let shown = edges.join(" ") { n => toUnsignedString32(n) };
    console.log(shown);
    console.log("${divUnsigned32(-1, 10)} ${remUnsigned32(-1, 10)} ${divUnsigned32(-1, -2)} ${divUnsigned32(5, -2)} ${toUnsigned64(-2147483648)}");

```log
[] [] true true
[Zg==] [66] true true
[Zm8=] [666f] true true
[Zm9v] [666f6f] true true
[Zm9vYg==] [666f6f62] true true
[Zm9vYmE=] [666f6f6261] true true
[Zm9vYmFy] [666f6f626172] true true
true
Zm9v YmFy: 0
Zg=: 0
Zg===: 0
Zm9vYg==Zg==: 0
Zh==: 0
Zm8_: 0
Z: 0
//4= __4 fffe 0
0 0 abcd
e58e269601ffffffffffffffffff0100010203feffffff0fffffffff0f
624485 150 18446744073709551615 15
zigzag: 0 -1 1 -2 2147483647 -2147483648 0
4294967294 4294967295 -2147483648
-9 0 -9 1
258 1027 -1 4 1 05 0
-1 5 0
abc: truncated (offset: 2, needed: 2, available: 1)
ab cd: bad digit (offset: 2)
Zm9v YmFy: bad digit (offset: 4)
Z: truncated (offset: 0, needed: 2, available: 1)
Zg: bad padding (offset: 2)
Zg=: bad padding (offset: 3)
Zg===: bad padding (offset: 4)
Zm9v=: bad padding (offset: 4)
Zg==Zg==: bad padding (offset: 2)
Zh==: bad padding (offset: 1)
Zm9=: bad padding (offset: 2)
Zg== as URL: bad digit (offset: 2)
truncated (offset: 1, needed: 4, available: 3), 4 - 3, at 1
cut short: truncated (offset: 3, needed: 2, available: 1), at 3
varint too long (offset: 0), at 0
truncated (offset: 5, needed: 1, available: 0)
18446744073709551615 1 -1 0
1844674407370955161 5 1 0
196 pairs, 0 wrong
0 1 2 9 10 65535 65536 2147483646 2147483647 2147483648 2147483649 4294967286 4294967294 4294967295
429496729 5 1 0 2147483648
```
