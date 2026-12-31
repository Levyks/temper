import {
  bytesBuilderAppendU8,
  bytesBuilderConstructor,
  bytesBuilderToBytes,
  bytesEq,
  bytesSlice,
  divInt64,
  listedGet,
  listedJoin,
  modInt64,
  panic,
  stringToUtf8,
} from "@temperlang/core";
import {
  BinaryError,
  BytesReader,
  Truncated,
  appendUleb128,
  appendZigzag,
  compareUnsigned,
  compareUnsigned32,
  divUnsigned,
  divUnsigned32,
  fromBase64,
  fromBase64Url,
  fromHex,
  remUnsigned,
  remUnsigned32,
  toBase64,
  toBase64Url,
  toHex,
  toUnsigned64,
  toUnsignedString,
  toUnsignedString32,
  zigzagDecode,
  zigzagEncode,
} from "@temperlang/std/binary";

/**
 * @param {readonly number[]} values
 * @returns {Uint8Array}
 */
function bytesOf(values) {
  const b = bytesBuilderConstructor();
  const length = values.length;
  let i = 0;
  while (i < length) {
    const v = listedGet(/** @type {number[]} */ (values), i);
    i = (i + 1) | 0;
    bytesBuilderAppendU8(b, v);
  }
  return bytesBuilderToBytes(b);
}

/**
 * @param {string} text
 * @returns {string}
 */
function hexError(text) {
  try {
    return toHex(fromHex(text));
  } catch (e) {
    if (!(e instanceof BinaryError)) throw e;
    return /** @type {Error} */ (/** @type {unknown} */ (e)).message;
  }
}

/**
 * @param {string} text
 * @returns {string}
 */
function base64Error(text) {
  try {
    return toHex(fromBase64(text));
  } catch (e) {
    if (!(e instanceof BinaryError)) throw e;
    return /** @type {Error} */ (/** @type {unknown} */ (e)).message;
  }
}

{
  let n = 0;
  while (n <= 6) {
    const bytes = bytesSlice(stringToUtf8("foobar"), 0, n);
    const base64 = toBase64(bytes);
    /** @type {Uint8Array} */
    let back;
    try {
      back = fromBase64(base64);
    } catch (e$) {
      if (!(e$ instanceof BinaryError)) throw e$;
      back = bytesOf(Object.freeze([238]));
    }
    const digits = toHex(bytes);
    /** @type {Uint8Array} */
    let again;
    try {
      again = fromHex(digits);
    } catch (e$) {
      if (!(e$ instanceof BinaryError)) throw e$;
      again = bytesOf(Object.freeze([238]));
    }
    console.log(`[${base64}] [${digits}] ${bytesEq(back, bytes)} ${bytesEq(again, bytes)}`);
    n = (n + 1) | 0;
  }
}
const foobar = stringToUtf8("foobar");
/** @type {Uint8Array} */
let upper;
try {
  upper = fromHex("666F6F626172");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  upper = bytesOf(Object.freeze([]));
}
console.log(bytesEq(upper, foobar).toString());
/** @type {readonly string[]} */
const list = Object.freeze(["Zm9v YmFy", "Zg=", "Zg===", "Zm9vYg==Zg==", "Zh==", "Zm8_", "Z"]);
const length = list.length;
let i3 = 0;
while (i3 < length) {
  const text = listedGet(/** @type {string[]} */ (list), i3);
  i3 = (i3 + 1) | 0;
  const t$1 = text;
  /** @type {Uint8Array} */
  let t$0;
  try {
    t$0 = fromBase64(text);
  } catch (e$) {
    if (!(e$ instanceof BinaryError)) throw e$;
    t$0 = bytesOf(Object.freeze([]));
  }
  console.log(`${t$1}: ${t$0.length}`);
}
const ff = bytesOf(Object.freeze([255, 254]));
/** @type {Uint8Array} */
let urlDecoded;
try {
  urlDecoded = fromBase64Url("__4");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  urlDecoded = bytesOf(Object.freeze([]));
}
/** @type {Uint8Array} */
let urlPadded;
try {
  urlPadded = fromBase64Url("__4=");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  urlPadded = bytesOf(Object.freeze([]));
}
console.log(`${toBase64(ff)} ${toBase64Url(ff)} ${toHex(urlDecoded)} ${urlPadded.length}`);
/** @type {Uint8Array} */
let odd;
try {
  odd = fromHex("abc");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  odd = bytesOf(Object.freeze([]));
}
/** @type {Uint8Array} */
let spaced;
try {
  spaced = fromHex("ab cd");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  spaced = bytesOf(Object.freeze([]));
}
/** @type {Uint8Array} */
let mixed;
try {
  mixed = fromHex("ABcd");
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  mixed = bytesOf(Object.freeze([]));
}
console.log(`${odd.length} ${spaced.length} ${toHex(mixed)}`);
const out = bytesBuilderConstructor();
appendUleb128(out, 624485n);
appendUleb128(out, 150n);
appendUleb128(out, -1n);
/** @type {readonly bigint[]} */
const list2 = Object.freeze([0n, -1n, 1n, -2n, 2147483647n, -2147483648n]);
const length2 = list2.length;
let i4 = 0;
while (i4 < length2) {
  const v = listedGet(/** @type {bigint[]} */ (list2), i4);
  i4 = (i4 + 1) | 0;
  appendZigzag(out, v);
}
const varints = bytesBuilderToBytes(out);
console.log(toHex(varints));
const reader = new BytesReader(varints);
/** @type {bigint} */
let t$2;
try {
  t$2 = reader.readUleb128();
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  t$2 = -9n;
}
const t$4 = t$2.toString();
/** @type {bigint} */
let t$3;
try {
  t$3 = reader.readUleb128();
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  t$3 = -9n;
}
const t$6 = t$3.toString();
/** @type {bigint} */
let t$5;
try {
  t$5 = reader.readUleb128();
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  t$5 = -9n;
}
console.log(`${t$4} ${t$6} ${toUnsignedString(t$5)} ${reader.position}`);
const zigzags = [""];
let i = 0;
while (i < 6) {
  const t$8 = zigzags;
  /** @type {bigint} */
  let t$7;
  try {
    t$7 = reader.readZigzag();
  } catch (e$) {
    if (!(e$ instanceof BinaryError)) throw e$;
    t$7 = -9n;
  }
  const t$9 = ` ${t$7.toString()}`;
  t$8[0] += t$9;
  i = (i + 1) | 0;
}
console.log(`zigzag:${zigzags[0]} ${reader.remaining}`);
console.log(`${zigzagEncode(2147483647n).toString()} ${zigzagEncode(-2147483648n).toString()} ${zigzagDecode(4294967295n).toString()}`);
const sixtyFiveBits = bytesBuilderConstructor();
let i2 = 0;
while (i2 < 9) {
  bytesBuilderAppendU8(sixtyFiveBits, 128);
  i2 = (i2 + 1) | 0;
}
bytesBuilderAppendU8(sixtyFiveBits, 2);
const tooLong = new BytesReader(bytesBuilderToBytes(sixtyFiveBits));
const truncated = new BytesReader(bytesOf(Object.freeze([1, 229, 142])), 1);
/** @type {bigint} */
let t$10;
try {
  t$10 = tooLong.readUleb128();
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  t$10 = -9n;
}
const t$12 = t$10.toString();
const t$13 = tooLong.position;
/** @type {bigint} */
let t$11;
try {
  t$11 = truncated.readUleb128();
} catch (e$) {
  if (!(e$ instanceof BinaryError)) throw e$;
  t$11 = -9n;
}
console.log(`${t$12} ${t$13} ${t$11.toString()} ${truncated.position}`);
const r = new BytesReader(bytesOf(Object.freeze([1, 2, 3, 4, 5])));
/** @type {number} */
let t$14;
try {
  t$14 = r.readU16Be();
} catch (e$) {
  if (!(e$ instanceof Truncated)) throw e$;
  t$14 = -1;
}
/** @type {number} */
let t$15;
try {
  t$15 = r.readU16Le();
} catch (e$) {
  if (!(e$ instanceof Truncated)) throw e$;
  t$15 = -1;
}
/** @type {number} */
let t$16;
try {
  t$16 = r.readU16Be();
} catch (e$) {
  if (!(e$ instanceof Truncated)) throw e$;
  t$16 = -1;
}
const t$18 = r.position;
const t$19 = r.remaining;
/** @type {Uint8Array} */
let t$17;
try {
  t$17 = r.readBytes(1);
} catch (e$) {
  if (!(e$ instanceof Truncated)) throw e$;
  t$17 = bytesOf(Object.freeze([]));
}
console.log(`${t$14} ${t$15} ${t$16} ${t$18} ${t$19} ${toHex(t$17)} ${r.remaining}`);
const past = new BytesReader(bytesOf(Object.freeze([1])), 5);
/** @type {number} */
let t$20;
try {
  t$20 = past.readU8();
} catch (e$) {
  if (!(e$ instanceof Truncated)) throw e$;
  t$20 = -1;
}
console.log(`${t$20} ${past.position} ${past.remaining}`);
console.log(`abc: ${hexError("abc")}`);
console.log(`ab cd: ${hexError("ab cd")}`);
/** @type {readonly string[]} */
const list3 = Object.freeze(["Zm9v YmFy", "Z", "Zg", "Zg=", "Zg===", "Zm9v=", "Zg==Zg==", "Zh==", "Zm9="]);
const length3 = list3.length;
let i5 = 0;
while (i5 < length3) {
  const text2 = listedGet(/** @type {string[]} */ (list3), i5);
  i5 = (i5 + 1) | 0;
  console.log(`${text2}: ${base64Error(text2)}`);
}
/** @type {string} */
let t$21;
try {
  t$21 = toHex(fromBase64Url("Zg=="));
} catch (e) {
  if (!(e instanceof BinaryError)) throw e;
  t$21 = /** @type {Error} */ (/** @type {unknown} */ (e)).message;
}
console.log(`Zg== as URL: ${t$21}`);
const short = new BytesReader(bytesOf(Object.freeze([1, 2, 3, 128])));
/** @type {number} */
let before;
try {
  before = short.readU8();
} catch (failure) {
  if (!(failure instanceof Truncated)) throw failure;
  before = panic("panic", failure);
}
/** @type {string} */
let reading;
try {
  reading = short.readU32Be().toString();
} catch (e2) {
  if (!(e2 instanceof Truncated)) throw e2;
  reading = `${/** @type {Error} */ (/** @type {unknown} */ (e2)).message}, ${e2.needed} - ${e2.available}`;
}
console.log(`${reading}, at ${short.position}`);
try {
  short.skip(2);
} catch (failure2) {
  if (!(failure2 instanceof Truncated)) throw failure2;
  panic("panic", failure2);
}
/** @type {string} */
let varint;
try {
  varint = short.readUleb128().toString();
} catch (e3) {
  if (!(e3 instanceof BinaryError)) throw e3;
  varint = e3 instanceof Truncated ? `cut short: ${/** @type {Error} */ (/** @type {unknown} */ (/** @type {Truncated} */ (/** @type {unknown} */ (e3)))).message}` : /** @type {Error} */ (/** @type {unknown} */ (e3)).message;
}
console.log(`${varint}, at ${short.position}`);
/** @type {string} */
let t$22;
try {
  t$22 = tooLong.readZigzag().toString();
} catch (e4) {
  if (!(e4 instanceof BinaryError)) throw e4;
  t$22 = /** @type {Error} */ (/** @type {unknown} */ (e4)).message;
}
console.log(`${t$22}, at ${tooLong.position}`);
/** @type {string} */
let t$23;
try {
  t$23 = past.readU8().toString();
} catch (e5) {
  if (!(e5 instanceof Truncated)) throw e5;
  t$23 = /** @type {Error} */ (/** @type {unknown} */ (e5)).message;
}
console.log(t$23);
console.log(`${toUnsignedString(-1n)} ${compareUnsigned(-1n, 1n)} ${compareUnsigned(1n, -1n)} ${compareUnsigned(-2n, -2n)}`);
const tenth = divUnsigned(-1n, 10n);
const lastDigit = remUnsigned(-1n, 10n);
const byHuge = divUnsigned(-1n, -2n);
const smallByHuge = divUnsigned(5n, -2n);
console.log(`${tenth.toString()} ${lastDigit.toString()} ${byHuge.toString()} ${smallByHuge.toString()}`);
/** @type {readonly number[]} */
const edges = Object.freeze([0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, -2147483648, -2147483647, -10, -2, -1]);
let pairs = 0;
let wrong = 0;
const length4 = edges.length;
let i6 = 0;
while (i6 < length4) {
  const a = listedGet(/** @type {number[]} */ (edges), i6);
  i6 = (i6 + 1) | 0;
  const length5 = edges.length;
  let i7 = 0;
  while (i7 < length5) {
    const b = listedGet(/** @type {number[]} */ (edges), i7);
    i7 = (i7 + 1) | 0;
    const wideA = toUnsigned64(a);
    const wideB = toUnsigned64(b);
    const order = wideA < wideB ? -1 : wideA > wideB ? 1 : 0;
    if (compareUnsigned32(a, b) !== order) {
      wrong = (wrong + 1) | 0;
    }
    if (b !== 0) {
      const quotient = divUnsigned32(a, b);
      const rest = remUnsigned32(a, b);
      if (toUnsigned64(quotient) !== divInt64(wideA, wideB)) {
        wrong = (wrong + 1) | 0;
      }
      if (toUnsigned64(rest) !== modInt64(wideA, wideB)) {
        wrong = (wrong + 1) | 0;
      }
    }
    pairs = (pairs + 1) | 0;
  }
}
console.log(`${pairs} pairs, ${wrong} wrong`);
const shown = listedJoin(/** @type {number[]} */ (edges), " ", (n) => toUnsignedString32(n));
console.log(shown);
console.log(`${divUnsigned32(-1, 10)} ${remUnsigned32(-1, 10)} ${divUnsigned32(-1, -2)} ${divUnsigned32(5, -2)} ${toUnsigned64(-2147483648).toString()}`);
