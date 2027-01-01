//! Dart's spelling of the 69 operators on builtin types, indexed by [`Op`]
//! (notes/tmpl/nodes.md, "Ops, and core as declarations").
//!
//! Dart's `int` is 64 bits wide, so `Int64`'s operators are Dart's own, and
//! an `Int32`'s that may leave 32 bits wraps its result,
//! `(a + b).toSigned(32)`. Where Dart compiles to JavaScript, an `int` is a
//! JavaScript number, whose bitwise operators give unsigned results, so
//! `Int32`'s wrap theirs too, but for an `&` with a literal that leaves no
//! sign bit; a product may be past what such a number holds exactly, so
//! it's the runtime's `int32Mul`, and an `Int64`'s bitwise operators are
//! its `int64And` and the like, which are Dart's own but there. Dart's
//! shifts take a count of 64 or more, and throw for a negative one, where
//! Temper's mask it; a literal count is masked here. Division and remainder by a zero divisor panic in the
//! runtime. `Float64`s compare by `compareTo`, which orders NaN and signed
//! zeros as Temper does, and strings by the runtime's `compareStrings`,
//! which orders code points, not UTF-16 units.

use crate::tree::{Bin, Expr, Unary};
use temper_tmpl::ops::{OPS, Op};

/// How an operator is written.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Spelling {
    /// Dart's own binary operator.
    Bin(Bin),
    /// Dart's own, its result wrapped to 32 bits.
    Wrapped(Bin),
    /// `a & b` of `Int32`s.
    And32,
    /// A shift of an `Int32`, its count masked.
    Shift(Bin),
    /// An unsigned right shift of an `Int32`.
    UShr32,
    Unary(Unary),
    /// A prefix operator, its result wrapped to 32 bits.
    WrappedUnary(Unary),
    /// A function of the runtime's, of two operands, or of one.
    Helper(&'static str),
    HelperUnary(&'static str),
    /// Such a call, compared with 0.
    HelperWith(&'static str, Bin),
    /// A method of the left operand.
    Method(&'static str),
    /// Such a call, compared with 0.
    MethodWith(&'static str, Bin),
    /// String concatenation, flattened by the translator.
    Cat,
}

fn compare(op: &str) -> Option<Bin> {
    Some(match op {
        "eq" => Bin::Eq,
        "lt" => Bin::Lt,
        "le" => Bin::Le,
        "gt" => Bin::Gt,
        "ge" => Bin::Ge,
        _ => return None,
    })
}

/// The spelling of each operator, by its name in [`OPS`]; every one has
/// one (a test checks).
pub fn spelling(op: Op) -> Option<Spelling> {
    use Spelling as S;
    let name = op.info().map_or("", |i| i.name);
    let (ty, op) = name.split_once('.').unwrap_or(("", ""));
    Some(match (ty, op) {
        ("Boolean", "not") => S::Unary(Unary::Not),
        ("Boolean" | "String", "eq") => S::Bin(Bin::Eq),
        ("Boolean", "cmp") => S::Helper("compareBools"),
        ("Boolean", _) => S::HelperWith("compareBools", compare(op)?),
        ("String", "cat") => S::Cat,
        ("String", "cmp") => S::Helper("compareStrings"),
        ("String", _) => S::HelperWith("compareStrings", compare(op)?),
        (_, "cmp") => S::Method("compareTo"),
        ("Float64", _) if compare(op).is_some() => S::MethodWith("compareTo", compare(op)?),
        (_, _) if compare(op).is_some() => S::Bin(compare(op)?),
        ("Float64", "pow") => S::Helper("float64Pow"),
        ("Float64", "mod") => S::Method("remainder"),
        ("Float64", "div") => S::Bin(Bin::Div),
        ("Int32", "add") => S::Wrapped(Bin::Add),
        ("Int32", "sub") => S::Wrapped(Bin::Sub),
        ("Int32", "mul") => S::Helper("int32Mul"),
        ("Int32", "div") => S::Helper("int32Div"),
        ("Int64", "div") => S::Helper("int64Div"),
        (_, "mod") => S::Helper("intMod"),
        // By a divisor that can't be zero.
        ("Int32", "divSafe") => S::Wrapped(Bin::IntDiv),
        ("Int64", "divSafe") => S::Bin(Bin::IntDiv),
        (_, "modSafe") => S::Method("remainder"),
        ("Int32", "neg") => S::WrappedUnary(Unary::Neg),
        ("Int32", "bitNot") => S::WrappedUnary(Unary::BitNot),
        ("Int32", "bitAnd") => S::And32,
        ("Int32", "bitOr") => S::Wrapped(Bin::BitOr),
        ("Int32", "bitXor") => S::Wrapped(Bin::BitXor),
        ("Int32", "shl") => S::Shift(Bin::Shl),
        ("Int32", "shr") => S::Shift(Bin::Shr),
        ("Int32", "ushr") => S::UShr32,
        (_, "shl") => S::Helper("int64Shl"),
        (_, "shr") => S::Helper("int64Shr"),
        (_, "ushr") => S::Helper("int64UShr"),
        (_, "add") => S::Bin(Bin::Add),
        (_, "sub") => S::Bin(Bin::Sub),
        (_, "mul") => S::Bin(Bin::Mul),
        (_, "neg") => S::Unary(Unary::Neg),
        (_, "bitAnd") => S::Helper("int64And"),
        (_, "bitOr") => S::Helper("int64Or"),
        (_, "bitXor") => S::Helper("int64Xor"),
        (_, "bitNot") => S::HelperUnary("int64Not"),
        _ => return None,
    })
}

fn wrapped(e: Expr) -> Expr {
    e.method("toSigned", vec![Expr::Int(32)])
}

/// An `Int32`'s shift's count, masked.
fn count(n: Expr) -> Expr {
    match n {
        Expr::Int(n) => Expr::Int(n & 31),
        n => Expr::bin(Bin::BitAnd, n, Expr::Int(31)),
    }
}

/// Writes an operator applied to its translated operands, with `helper`
/// naming a function of the runtime's.
pub fn apply(spelling: Spelling, args: Vec<Expr>, mut helper: impl FnMut(&str) -> Expr) -> Expr {
    let mut args = args.into_iter();
    let mut next = || args.next().unwrap_or(Expr::Null);
    let a = next();
    let zero = |op, e| Expr::bin(op, e, Expr::Int(0));
    match spelling {
        Spelling::Bin(op) => Expr::bin(op, a, next()),
        Spelling::Wrapped(op) => wrapped(Expr::bin(op, a, next())),
        Spelling::And32 => {
            let b = next();
            let clear = |e: &Expr| matches!(e, Expr::Int(n) if *n >= 0);
            let plain = clear(&a) || clear(&b);
            let and = Expr::bin(Bin::BitAnd, a, b);
            if plain { and } else { wrapped(and) }
        }
        Spelling::Shift(op) => wrapped(Expr::bin(op, a, count(next()))),
        Spelling::UShr32 => {
            let unsigned = a.method("toUnsigned", vec![Expr::Int(32)]);
            wrapped(Expr::bin(Bin::Shr, unsigned, count(next())))
        }
        Spelling::Unary(Unary::Not) => a.negated(),
        Spelling::Unary(op) => Expr::Unary(op, Box::new(a)),
        Spelling::WrappedUnary(op) => wrapped(Expr::Unary(op, Box::new(a))),
        Spelling::Helper(name) => helper(name).call(vec![a, next()]),
        Spelling::HelperUnary(name) => helper(name).call(vec![a]),
        Spelling::HelperWith(name, op) => zero(op, helper(name).call(vec![a, next()])),
        Spelling::Method(name) => a.method(name, vec![next()]),
        Spelling::MethodWith(name, op) => zero(op, a.method(name, vec![next()])),
        Spelling::Cat => Expr::bin(Bin::Add, a, next()),
    }
}

/// Every operator's name, if it has no spelling.
pub fn unspelled() -> Vec<&'static str> {
    (0..OPS.len() as u32)
        .filter(|&i| spelling(Op(i)).is_none())
        .map(|i| OPS[i as usize].name)
        .collect()
}
