//! The connection tables: how core's connected declarations and types are
//! written, by qname, with Kotlin's strings as keys (notes/tmpl/names.md,
//! "Connected declarations"): a member or function of Dart's own where
//! one means the same, else the runtime's, `package:temper_core`.

use crate::NotYet;
use crate::translate::Translator;
use crate::tree::{Bin, Expr, Hole};
use temper_tmpl::{Node, NodeId, TypeData};

/// Custom output: from the call's argument nodes, a method's receiver
/// first, and `Omitted` for an argument left out.
pub type Hook = fn(&mut Translator<'_>, &[NodeId]) -> Result<Expr, NotYet>;

/// How a connected declaration is written.
#[derive(Clone, Copy)]
pub enum Connection {
    /// A function of the runtime's, given the arguments, a method's
    /// receiver first: `temper.listGet(xs, 0)`.
    Helper(&'static str),
    /// A function of `dart:math`'s.
    Math(&'static str),
    /// A function of a std module's support code, beside it in std
    /// ([`crate::STD_SUPPORT`]).
    Support(&'static str),
    /// A method of the receiver, given the rest.
    Method(&'static str),
    /// A property of the receiver.
    Getter(&'static str),
    /// Custom output.
    Translate(Hook),
}

use Connection::*;

/// `Bytes` is a `Uint8List`, which host code can change, so it's copied
/// where it crosses an API.
pub const BOUNDARY: &[temper_tmpl::boundary::HostMutable] = &[temper_tmpl::boundary::HostMutable {
    ty: "core.type Bytes",
    copy_in: "core.bytesFromHost()",
    copy_out: Some("core.bytesToHost()"),
}];

/// Sorted by qname.
#[rustfmt::skip]
pub const TABLE: &[(&str, Connection)] = &[
    ("core.adaptGeneratorFn()", Translate(adapt_generator_fn)),
    ("core.async()", Translate(async_block)),
    ("core.awakeUpon()", Helper("awakeUpon")),
    ("core.bytesFromHost()", Helper("bytesCopy")),
    ("core.bytesToHost()", Helper("bytesCopy")),
    ("core.doneResult()", Translate(done_result)),
    ("core.empty()", Translate(empty)),
    ("core.fromValidUtf8()", Helper("fromValidUtf8")),
    ("core.getConsole()", Translate(get_console)),
    ("core.getPromiseResultSync()", Helper("promiseResult")),
    ("core.listedFilter()", Helper("listFilter")),
    ("core.listedJoin()", Helper("listJoin")),
    ("core.listedMap()", Helper("listMap")),
    ("core.listedReduce()", Helper("listReduce")),
    ("core.listedReduceFrom()", Helper("listReduceFrom")),
    ("core.listedReduceFromIndex()", Helper("listReduceFromIndex")),
    ("core.listedSorted()", Helper("listSorted")),
    ("core.mappedForEach()", Helper("mapForEach")),
    ("core.mappedToListWith()", Helper("mapToListWith")),
    ("core.safeAdaptGeneratorFn()", Translate(adapt_generator_fn)),
    ("core.type Boolean.toString()", Translate(text)),
    ("core.type Bytes.concat()", Helper("bytesConcat")),
    ("core.type Bytes.eq()", Helper("bytesEqual")),
    ("core.type Bytes.get length()", Getter("length")),
    ("core.type Bytes.get()", Helper("bytesGetU8")),
    ("core.type Bytes.getF32Be()", Helper("bytesGetF32Be")),
    ("core.type Bytes.getF32Le()", Helper("bytesGetF32Le")),
    ("core.type Bytes.getF64Be()", Helper("bytesGetF64Be")),
    ("core.type Bytes.getF64Le()", Helper("bytesGetF64Le")),
    ("core.type Bytes.getI16Be()", Helper("bytesGetI16Be")),
    ("core.type Bytes.getI16Le()", Helper("bytesGetI16Le")),
    ("core.type Bytes.getI32Be()", Helper("bytesGetI32Be")),
    ("core.type Bytes.getI32Le()", Helper("bytesGetI32Le")),
    ("core.type Bytes.getI64Be()", Helper("bytesGetI64Be")),
    ("core.type Bytes.getI64Le()", Helper("bytesGetI64Le")),
    ("core.type Bytes.getI8()", Helper("bytesGetI8")),
    ("core.type Bytes.getU16Be()", Helper("bytesGetU16Be")),
    ("core.type Bytes.getU16Le()", Helper("bytesGetU16Le")),
    ("core.type Bytes.getU32Be()", Helper("bytesGetU32Be")),
    ("core.type Bytes.getU32Le()", Helper("bytesGetU32Le")),
    ("core.type Bytes.getU64BitsBe()", Helper("bytesGetI64Be")),
    ("core.type Bytes.getU64BitsLe()", Helper("bytesGetI64Le")),
    ("core.type Bytes.getU8()", Helper("bytesGetU8")),
    ("core.type Bytes.slice()", Helper("bytesSlice")),
    ("core.type BytesBuilder.append()", Method("append")),
    ("core.type BytesBuilder.appendF32Be()", Method("appendF32Be")),
    ("core.type BytesBuilder.appendF32Le()", Method("appendF32Le")),
    ("core.type BytesBuilder.appendF64Be()", Method("appendF64Be")),
    ("core.type BytesBuilder.appendF64Le()", Method("appendF64Le")),
    ("core.type BytesBuilder.appendI16Be()", Method("appendI16Be")),
    ("core.type BytesBuilder.appendI16Le()", Method("appendI16Le")),
    ("core.type BytesBuilder.appendI32Be()", Method("appendI32Be")),
    ("core.type BytesBuilder.appendI32Le()", Method("appendI32Le")),
    ("core.type BytesBuilder.appendI64Be()", Method("appendI64Be")),
    ("core.type BytesBuilder.appendI64Le()", Method("appendI64Le")),
    ("core.type BytesBuilder.appendI8()", Method("appendI8")),
    ("core.type BytesBuilder.appendU16Be()", Method("appendU16Be")),
    ("core.type BytesBuilder.appendU16Le()", Method("appendU16Le")),
    ("core.type BytesBuilder.appendU32Be()", Method("appendU32Be")),
    ("core.type BytesBuilder.appendU32Le()", Method("appendU32Le")),
    ("core.type BytesBuilder.appendU64BitsBe()", Method("appendI64Be")),
    ("core.type BytesBuilder.appendU64BitsLe()", Method("appendI64Le")),
    ("core.type BytesBuilder.appendU8()", Method("appendU8")),
    ("core.type BytesBuilder.appendUtf8()", Method("appendUtf8")),
    ("core.type BytesBuilder.constructor()", Translate(new_of_type)),
    ("core.type BytesBuilder.get length()", Getter("length")),
    ("core.type BytesBuilder.setF32Be()", Method("setF32Be")),
    ("core.type BytesBuilder.setF32Le()", Method("setF32Le")),
    ("core.type BytesBuilder.setF64Be()", Method("setF64Be")),
    ("core.type BytesBuilder.setF64Le()", Method("setF64Le")),
    ("core.type BytesBuilder.setI16Be()", Method("setI16Be")),
    ("core.type BytesBuilder.setI16Le()", Method("setI16Le")),
    ("core.type BytesBuilder.setI32Be()", Method("setI32Be")),
    ("core.type BytesBuilder.setI32Le()", Method("setI32Le")),
    ("core.type BytesBuilder.setI64Be()", Method("setI64Be")),
    ("core.type BytesBuilder.setI64Le()", Method("setI64Le")),
    ("core.type BytesBuilder.setI8()", Method("setI8")),
    ("core.type BytesBuilder.setU16Be()", Method("setU16Be")),
    ("core.type BytesBuilder.setU16Le()", Method("setU16Le")),
    ("core.type BytesBuilder.setU32Be()", Method("setU32Be")),
    ("core.type BytesBuilder.setU32Le()", Method("setU32Le")),
    ("core.type BytesBuilder.setU64BitsBe()", Method("setI64Be")),
    ("core.type BytesBuilder.setU64BitsLe()", Method("setI64Le")),
    ("core.type BytesBuilder.setU8()", Method("setU8")),
    ("core.type BytesBuilder.toBytes()", Method("toBytes")),
    ("core.type Console.log()", Translate(console_log)),
    ("core.type Error.get cause()", Helper("errorCause")),
    ("core.type Error.get message()", Helper("errorMessage")),
    ("core.type Float64.abs()", Method("abs")),
    ("core.type Float64.acos()", Math("acos")),
    ("core.type Float64.asin()", Math("asin")),
    ("core.type Float64.atan()", Math("atan")),
    ("core.type Float64.atan2()", Math("atan2")),
    ("core.type Float64.ceil()", Method("ceilToDouble")),
    ("core.type Float64.cos()", Math("cos")),
    ("core.type Float64.cosh()", Helper("float64Cosh")),
    ("core.type Float64.e", Translate(math_e)),
    ("core.type Float64.exp()", Math("exp")),
    ("core.type Float64.expm1()", Helper("float64Expm1")),
    ("core.type Float64.floor()", Method("floorToDouble")),
    ("core.type Float64.fromBits()", Helper("float64FromBits")),
    ("core.type Float64.fromFloat32Bits()", Helper("float64FromFloat32Bits")),
    ("core.type Float64.log()", Math("log")),
    ("core.type Float64.log10()", Helper("float64Log10")),
    ("core.type Float64.log1p()", Helper("float64Log1p")),
    ("core.type Float64.max()", Math("max")),
    ("core.type Float64.min()", Math("min")),
    ("core.type Float64.near()", Helper("float64Near")),
    ("core.type Float64.pi", Translate(math_pi)),
    ("core.type Float64.round()", Helper("float64Round")),
    ("core.type Float64.roundToFloat32()", Helper("float64RoundToFloat32")),
    ("core.type Float64.sign()", Getter("sign")),
    ("core.type Float64.sin()", Math("sin")),
    ("core.type Float64.sinh()", Helper("float64Sinh")),
    ("core.type Float64.sqrt()", Math("sqrt")),
    ("core.type Float64.tan()", Math("tan")),
    ("core.type Float64.tanh()", Helper("float64Tanh")),
    ("core.type Float64.toBits()", Helper("float64ToBits")),
    ("core.type Float64.toFloat32Bits()", Helper("float64ToFloat32Bits")),
    ("core.type Float64.toInt32()", Helper("float64ToInt32")),
    ("core.type Float64.toInt32Unsafe()", Helper("float64ToInt32Unsafe")),
    ("core.type Float64.toInt64()", Helper("float64ToInt64")),
    ("core.type Float64.toInt64Unsafe()", Helper("float64ToInt64Unsafe")),
    ("core.type Float64.toString()", Helper("float64ToString")),
    ("core.type Generator.next()", Method("next")),
    ("core.type Int32.get signum()", Getter("sign")),
    ("core.type Int32.max()", Math("max")),
    ("core.type Int32.min()", Math("min")),
    ("core.type Int32.toFloat64()", Method("toDouble")),
    ("core.type Int32.toInt64()", Translate(same)),
    ("core.type Int32.toString()", Translate(int_to_string)),
    ("core.type Int64.max()", Math("max")),
    ("core.type Int64.min()", Math("min")),
    ("core.type Int64.toFloat64()", Helper("int64ToFloat64")),
    ("core.type Int64.toFloat64Unsafe()", Method("toDouble")),
    ("core.type Int64.toInt32()", Helper("int64ToInt32")),
    ("core.type Int64.toInt32Unsafe()", Translate(to_int32)),
    ("core.type Int64.toString()", Translate(int_to_string)),
    ("core.type List.get length()", Getter("length")),
    ("core.type List.get()", Helper("listGet")),
    ("core.type List.toList()", Translate(same)),
    ("core.type List.toListBuilder()", Translate(list_of)),
    ("core.type ListBuilder.add()", Translate(list_add)),
    ("core.type ListBuilder.addAll()", Helper("listAddAll")),
    ("core.type ListBuilder.clear()", Method("clear")),
    ("core.type ListBuilder.constructor()", Translate(new_list)),
    ("core.type ListBuilder.get length()", Getter("length")),
    ("core.type ListBuilder.removeLast()", Helper("listRemoveLast")),
    ("core.type ListBuilder.reverse()", Helper("listReverse")),
    ("core.type ListBuilder.set()", Helper("listSet")),
    ("core.type ListBuilder.sort()", Helper("listSort")),
    ("core.type ListBuilder.splice()", Helper("listSplice")),
    ("core.type ListBuilder.toList()", Translate(to_list)),
    ("core.type ListBuilder.toListBuilder()", Translate(list_of)),
    ("core.type Listed.get isEmpty()", Getter("isEmpty")),
    ("core.type Listed.get length()", Getter("length")),
    ("core.type Listed.get()", Helper("listGet")),
    ("core.type Listed.getOr()", Translate(list_get_or)),
    ("core.type Listed.slice()", Helper("listSlice")),
    ("core.type Listed.toList()", Translate(to_list)),
    ("core.type Listed.toListBuilder()", Translate(list_of)),
    ("core.type Map.constructor()", Translate(map_of)),
    ("core.type MapBuilder.clear()", Method("clear")),
    ("core.type MapBuilder.constructor()", Translate(new_map)),
    ("core.type MapBuilder.remove()", Helper("mapRemove")),
    ("core.type MapBuilder.set()", Translate(set_index)),
    ("core.type Mapped.get length()", Getter("length")),
    ("core.type Mapped.get()", Helper("mapGet")),
    ("core.type Mapped.getOr()", Translate(map_get_or)),
    ("core.type Mapped.has()", Method("containsKey")),
    ("core.type Mapped.keys()", Helper("mapKeys")),
    ("core.type Mapped.toList()", Helper("mapToList")),
    ("core.type Mapped.toMap()", Translate(to_map)),
    ("core.type Mapped.toMapBuilder()", Translate(to_map_builder)),
    ("core.type Mapped.values()", Helper("mapValues")),
    ("core.type Pair.constructor()", Translate(new_of_type)),
    ("core.type PromiseBuilder.breakPromise()", Method("breakPromise")),
    ("core.type PromiseBuilder.breakWith()", Method("breakWith")),
    ("core.type PromiseBuilder.complete()", Method("complete")),
    ("core.type PromiseBuilder.constructor()", Translate(new_of_type)),
    ("core.type PromiseBuilder.get promise()", Getter("promise")),
    ("core.type SafeGenerator.nextSafe()", Method("next")),
    ("core.type String.begin", Translate(zero)),
    ("core.type String.countBetween()", Helper("stringCountBetween")),
    ("core.type String.fromCodePoint()", Helper("stringFromCodePoint")),
    ("core.type String.fromCodePoints()", Helper("stringFromCodePoints")),
    ("core.type String.fromUtf8()", Helper("stringFromUtf8")),
    ("core.type String.fromUtf8Lossy()", Helper("stringFromUtf8Lossy")),
    ("core.type String.get end()", Getter("length")),
    ("core.type String.get isEmpty()", Getter("isEmpty")),
    ("core.type String.get()", Helper("stringGet")),
    ("core.type String.hasAtLeast()", Helper("stringHasAtLeast")),
    ("core.type String.hasIndex()", Helper("stringHasIndex")),
    ("core.type String.indexOf()", Helper("stringIndexOf")),
    ("core.type String.next()", Helper("stringNext")),
    ("core.type String.prev()", Helper("stringPrev")),
    ("core.type String.slice()", Helper("stringSlice")),
    ("core.type String.split()", Helper("stringSplit")),
    ("core.type String.step()", Helper("stringStep")),
    ("core.type String.toFloat64()", Helper("stringToFloat64")),
    ("core.type String.toInt32()", Helper("stringToInt32")),
    ("core.type String.toInt64()", Helper("stringToInt64")),
    ("core.type String.toString()", Translate(same)),
    ("core.type String.toUtf8()", Helper("stringToUtf8")),
    ("core.type StringBuilder.append()", Method("write")),
    ("core.type StringBuilder.appendBetween()", Helper("appendBetween")),
    ("core.type StringBuilder.appendCodePoint()", Helper("appendCodePoint")),
    ("core.type StringBuilder.clear()", Method("clear")),
    ("core.type StringBuilder.constructor()", Translate(new_of_type)),
    ("core.type StringBuilder.get end()", Getter("length")),
    ("core.type StringBuilder.toString()", Method("toString")),
    ("core.type StringIndex.none", Translate(minus_one)),
    ("core.type StringIndexOption.compareTo()", Method("compareTo")),
    ("core.type StringIndexOption.eq()", Translate(equals)),
    ("core.type ValueResult.constructor()", Translate(new_of_type)),
    ("std/collections.type BitVector.constructor()", Translate(new_of_type)),
    ("std/collections.type BitVector.get()", Translate(index)),
    ("std/collections.type BitVector.set()", Translate(set_index)),
    ("std/collections.type Queue.add()", Method("add")),
    ("std/collections.type Queue.constructor()", Translate(new_of_type)),
    ("std/collections.type Queue.get isEmpty()", Getter("isEmpty")),
    ("std/collections.type Queue.removeFirst()", Helper("queueRemoveFirst")),
    ("std/net.sendRequest()", Helper("sendRequest")),
    ("std/net.type NetResponse.get bodyContent()", Getter("bodyContent")),
    ("std/net.type NetResponse.get contentType()", Getter("contentType")),
    ("std/net.type NetResponse.get status()", Getter("status")),
    ("std/regex.type Regex.compiledFind()", Support("find")),
    ("std/regex.type Regex.compiledFound()", Support("found")),
    ("std/regex.type Regex.compiledReplace()", Support("replace")),
    ("std/regex.type Regex.compiledSplit()", Support("split")),
    ("std/regex.type RegexFormatter.pushCaptureName()", Support("pushCaptureName")),
    ("std/regex.type RegexFormatter.pushCodeTo()", Support("pushCodeTo")),
    ("std/regex.type RegexFormatter.regexCompileFormatted()", Support("compileFormatted")),
    ("std/temporal.type Date.constructor()", Support("date")),
    ("std/temporal.type Date.day", Getter("day")),
    ("std/temporal.type Date.fromIsoString()", Support("fromIsoString")),
    ("std/temporal.type Date.get dayOfWeek()", Getter("weekday")),
    ("std/temporal.type Date.month", Getter("month")),
    ("std/temporal.type Date.toString()", Support("toIsoString")),
    ("std/temporal.type Date.today()", Support("today")),
    ("std/temporal.type Date.year", Getter("year")),
    ("std/temporal.type Date.yearsBetween()", Support("yearsBetween")),
    ("std/testing.type Test.bail()", Translate(test_bail)),
    ("std/testing.type Test.panics()", Translate(test_panics)),
];

/// Where a connected type's name comes from.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum From {
    /// `dart:core`, or one of its libraries by this name.
    Dart(&'static str),
    Runtime,
}

/// A connected type: its name in Dart, and where that is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TypeConnection {
    pub name: &'static str,
    pub from: From,
}

const fn dart(name: &'static str, library: &'static str) -> TypeConnection {
    TypeConnection {
        name,
        from: From::Dart(library),
    }
}

const fn runtime(name: &'static str) -> TypeConnection {
    TypeConnection {
        name,
        from: From::Runtime,
    }
}

/// Sorted by qname.
pub const TYPES: &[(&str, TypeConnection)] = &[
    ("core.type Bytes", dart("Uint8List", "typed_data")),
    ("core.type BytesBuilder", runtime("BytesBuilder")),
    ("core.type Console", runtime("Console")),
    ("core.type DoneResult", runtime("DoneResult")),
    ("core.type Empty", runtime("Empty")),
    // Any error that Temper code may handle.
    ("core.type Error", dart("Exception", "core")),
    ("core.type Generator", runtime("Generator")),
    ("core.type GeneratorResult", runtime("GeneratorResult")),
    ("core.type List", dart("List", "core")),
    ("core.type ListBuilder", dart("List", "core")),
    ("core.type Listed", dart("List", "core")),
    ("core.type Map", dart("Map", "core")),
    ("core.type MapBuilder", dart("Map", "core")),
    ("core.type Mapped", dart("Map", "core")),
    ("core.type NoStringIndex", dart("int", "core")),
    ("core.type Pair", dart("MapEntry", "core")),
    ("core.type Promise", dart("Future", "core")),
    ("core.type PromiseBuilder", runtime("PromiseBuilder")),
    ("core.type SafeGenerator", runtime("Generator")),
    ("core.type StringBuilder", dart("StringBuffer", "core")),
    ("core.type StringIndex", dart("int", "core")),
    ("core.type StringIndexOption", dart("int", "core")),
    ("core.type ValueResult", runtime("ValueResult")),
    ("std/collections.type BitVector", runtime("BitVector")),
    ("std/collections.type Queue", dart("Queue", "collection")),
    ("std/net.type NetResponse", runtime("NetResponse")),
    ("std/temporal.type Date", dart("DateTime", "core")),
];

/// std's connected keys this backend connects, sorted; its other std
/// `@connected` members use their Temper bodies. Which std keys a backend
/// connects is its own (notes/tmpl/open-questions.md, 48).
#[rustfmt::skip]
pub const STD: &[&str] = &[
    "std/collections.type BitVector",
    "std/collections.type BitVector.constructor()",
    "std/collections.type BitVector.get()",
    "std/collections.type BitVector.set()",
    "std/collections.type Queue",
    "std/collections.type Queue.add()",
    "std/collections.type Queue.constructor()",
    "std/collections.type Queue.get isEmpty()",
    "std/collections.type Queue.removeFirst()",
    "std/net.sendRequest()",
    "std/net.type NetResponse",
    "std/net.type NetResponse.get bodyContent()",
    "std/net.type NetResponse.get contentType()",
    "std/net.type NetResponse.get status()",
    "std/regex.type Regex.compiledFind()",
    "std/regex.type Regex.compiledFound()",
    "std/regex.type Regex.compiledReplace()",
    "std/regex.type Regex.compiledSplit()",
    "std/regex.type RegexFormatter.pushCaptureName()",
    "std/regex.type RegexFormatter.pushCodeTo()",
    "std/regex.type RegexFormatter.regexCompileFormatted()",
    "std/temporal.type Date",
    "std/temporal.type Date.constructor()",
    "std/temporal.type Date.day",
    "std/temporal.type Date.fromIsoString()",
    "std/temporal.type Date.get dayOfWeek()",
    "std/temporal.type Date.month",
    "std/temporal.type Date.toString()",
    "std/temporal.type Date.today()",
    "std/temporal.type Date.year",
    "std/temporal.type Date.yearsBetween()",
    "std/testing.type Test.bail()",
    "std/testing.type Test.panics()",
];

/// Whether this backend connects a std declaration, by its key
/// (`temper_tmpl::qname::std_key`).
pub fn connects_std(key: &str) -> bool {
    STD.binary_search(&key).is_ok()
}

/// The connection for a declaration's qname.
pub fn lookup(qname: &str) -> Option<Connection> {
    (TABLE.binary_search_by_key(&qname, |(k, _)| k).ok()).map(|i| TABLE[i].1)
}

/// The connection for a type's qname.
pub fn lookup_type(qname: &str) -> Option<TypeConnection> {
    (TYPES.binary_search_by_key(&qname, |(k, _)| k).ok()).map(|i| TYPES[i].1)
}

type R = Result<Expr, NotYet>;

fn wrong<T>(what: &str) -> Result<T, NotYet> {
    Err(NotYet {
        what: format!("{what} with other arguments than its own"),
    })
}

fn one(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    match args {
        [x] => t.expr(*x),
        _ => wrong("a member"),
    }
}

/// The receiver itself: `List.toList()`.
fn same(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    one(t, args)
}

/// `xs[i]`.
fn index(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[x, i] = args else {
        return wrong("`get`");
    };
    Ok(Expr::Index(Box::new(t.expr(x)?), Box::new(t.expr(i)?)))
}

/// `x[i] = v`.
fn set_index(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[x, i, v] = args else {
        return wrong("`set`");
    };
    let (x, i, v) = (t.expr(x)?, t.expr(i)?, t.expr(v)?);
    Ok(Expr::SetIndex(Box::new(x), Box::new(i), Box::new(v)))
}

fn equals(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[a, b] = args else {
        return wrong("`eq`");
    };
    Ok(Expr::bin(Bin::Eq, t.expr(a)?, t.expr(b)?))
}

fn zero(_: &mut Translator<'_>, _: &[NodeId]) -> R {
    Ok(Expr::Int(0))
}

fn minus_one(_: &mut Translator<'_>, _: &[NodeId]) -> R {
    Ok(Expr::Int(-1))
}

fn math_e(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    Ok(t.math("e"))
}

fn math_pi(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    Ok(t.math("pi"))
}

fn empty(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    Ok(t.temper("empty"))
}

/// `'$x'`, which the translator joins to what's around it.
fn text(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    Ok(Expr::Interpolated(vec![Hole::Expr(one(t, args)?)]))
}

/// `'$n'`, or with a radix, the runtime's `intToString`.
fn int_to_string(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    match *args {
        [n] => text(t, &[n]),
        [n, r] if matches!(t.node(r), Node::Omitted {}) => text(t, &[n]),
        [n, r] => {
            let args = vec![t.expr(n)?, t.expr(r)?];
            Ok(t.temper("intToString").call(args))
        }
        _ => wrong("`toString`"),
    }
}

fn to_int32(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    Ok(one(t, args)?.method("toSigned", vec![Expr::Int(32)]))
}

/// A console by name, or the default one.
fn get_console(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let args = t.args(args)?;
    Ok(t.temper("Console").call(args))
}

/// `print(s)` to the default console, which tmpl reads from a name that
/// the translator leaves out ([`Translator::is_default_console`]).
fn console_log(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[console, text] = args else {
        return wrong("`log`");
    };
    let text = t.expr(text)?;
    if t.is_default_console(console) {
        return Ok(t.core("print").call(vec![text]));
    }
    Ok(t.expr(console)?.method("log", vec![text]))
}

/// `temper.launch(() async { … })`, its block's body in place; or a
/// generator that's a state machine.
fn async_block(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[block] = args else {
        return wrong("`async`");
    };
    if let Some(body) = t.async_literal(block)? {
        return Ok(t.temper("launch").call(vec![body]));
    }
    let factory = t.expr(block)?;
    Ok(t.temper("launchGenerator").call(vec![factory]))
}

fn adapt_generator_fn(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let ty = t.call_type()?;
    let step = one(t, args)?;
    Ok(Expr::name(ty).method("stepping", vec![step]))
}

fn done_result(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    let ty = t.call_type()?;
    Ok(Expr::name(ty).call(Vec::new()))
}

/// `T(args)`, its type the call's.
fn new_of_type(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let ty = t.call_type()?;
    let args = t.args(args)?;
    Ok(Expr::name(ty).call(args))
}

/// `<T>[]`.
fn new_list(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    let item = t.call_type_args()?;
    Ok(Expr::name(format!("<{item}>[]")))
}

/// `List<T>.of(xs)`, which can grow.
fn list_of(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    of_type(t, args, "of")
}

/// `List<T>.unmodifiable(xs)`.
fn to_list(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    of_type(t, args, "unmodifiable")
}

fn to_map(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    of_type(t, args, "unmodifiable")
}

fn to_map_builder(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    of_type(t, args, "of")
}

fn of_type(t: &mut Translator<'_>, args: &[NodeId], constructor: &str) -> R {
    let ty = t.call_type()?;
    let from = one(t, args)?;
    Ok(Expr::name(ty).method(constructor, vec![from]))
}

/// `<K, V>{}`, which keeps its keys' order, as Temper's do.
fn new_map(t: &mut Translator<'_>, _: &[NodeId]) -> R {
    let args = t.call_type_args()?;
    Ok(Expr::name(format!("<{args}>{{}}")))
}

fn map_of(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let types = t.call_type_args()?;
    let entries = one(t, args)?;
    let Expr::Name(f) = t.temper_name("mapOf") else {
        return wrong("a map");
    };
    Ok(Expr::name(format!("{f}<{types}>")).call(vec![entries]))
}

/// `xs.add(x)`, or with a place, the runtime's, which panics out of
/// bounds.
fn list_add(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let mut exprs = t.args(args)?;
    if exprs.len() == 2 {
        let x = exprs.remove(1);
        return Ok(exprs.remove(0).method("add", vec![x]));
    }
    Ok(t.temper("listAddAt").call(exprs))
}

fn list_get_or(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    get_or(t, args, "listGetOr")
}

fn map_get_or(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    get_or(t, args, "mapGetOr")
}

/// `getOr`, its type arguments given where the fallback may be null but
/// the values aren't, which Dart would take from the receiver.
fn get_or(t: &mut Translator<'_>, args: &[NodeId], helper: &str) -> R {
    let &[receiver, _, fallback] = args else {
        return wrong("`getOr`");
    };
    let p = t.program();
    let types = p.types.args(p.nodes.ty(receiver)).to_vec();
    let nullable = |ty| matches!(p.types.get(ty), TypeData::Nullable(_));
    let wanted = p.nodes.ty(fallback);
    let widened = nullable(wanted) && !types.last().is_some_and(|&t| nullable(t));
    let exprs = t.args(args)?;
    if !widened {
        return Ok(t.temper(helper).call(exprs));
    }
    let mut texts = Vec::new();
    for &ty in &types[..types.len().saturating_sub(1)] {
        texts.push(t.ty(ty)?);
    }
    texts.push(t.ty(wanted)?);
    let Expr::Name(f) = t.temper_name(helper) else {
        return wrong("`getOr`");
    };
    Ok(Expr::name(format!("{f}<{}>", texts.join(", "))).call(exprs))
}

/// Throws the test's failures, which no handler catches.
fn test_bail(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let messages = one(t, args)?.method("messagesCombined", Vec::new());
    let message = Expr::bin(Bin::Coalesce, messages, Expr::Str(String::new()));
    let failed = t.temper("TestFailed").call(vec![message]);
    Ok(Expr::Throw(Box::new(failed)))
}

fn test_panics(t: &mut Translator<'_>, args: &[NodeId]) -> R {
    let &[_, block] = args else {
        return wrong("`panics`");
    };
    let block = t.expr(block)?;
    Ok(t.temper("blockPanics").call(vec![block]))
}
