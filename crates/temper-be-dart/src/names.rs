//! Dart's `NamingRules`, for the first variant (notes/tmpl/names.md,
//! "`NamingRules`"): names keep their case, as Temper's own style is
//! Dart's (`halfAndHalf`, `HalfDone`); reserved words take a trailing
//! `_`; and an error type says `Exception` for `Error` (RFC 164), since a
//! Dart `Error` is a bug that no one should catch.
//!
//! The names the translator prints (`List`, `print`, import prefixes)
//! aren't reserved, as that would rename exports: where the program has
//! a name that would hide one, the translator reaches it through a
//! prefixed import. Also package and file names, in Dart's snake case.

use temper_tmpl::DeclKind;
use temper_tmpl::naming::{Case, NamingRules};

/// Dart's reserved words, and those reserved in an `async` or `sync*`
/// body. Built-in identifiers (`get`, `static`, `late`) are names like
/// any other where Temper's go, but for types ([`TYPE_KEYWORDS`]).
pub const KEYWORDS: &[&str] = &[
    "assert", "await", "break", "case", "catch", "class", "const", "continue", "default", "do",
    "else", "enum", "extends", "false", "final", "finally", "for", "if", "in", "is", "new", "null",
    "rethrow", "return", "super", "switch", "this", "throw", "true", "try", "var", "void", "while",
    "with", "yield",
];

/// Names that mean something else where a local or function of the name
/// would be: a wildcard, from Dart 3.7.
const SPECIAL: &[&str] = &["_"];

/// What a type can't be named: Dart's built-in identifiers.
pub const TYPE_KEYWORDS: &[&str] = &[
    "Function",
    "abstract",
    "as",
    "covariant",
    "deferred",
    "dynamic",
    "export",
    "extension",
    "external",
    "factory",
    "get",
    "implements",
    "import",
    "interface",
    "late",
    "library",
    "mixin",
    "operator",
    "part",
    "required",
    "set",
    "static",
    "typedef",
];

/// `Object`'s members, which mean something else there. A plain
/// `toString()` overrides `Object`'s, as it means the same.
const OBJECT: &[&str] = &["hashCode", "noSuchMethod", "runtimeType"];

fn case(_: DeclKind, _: bool) -> Case {
    Case::Keep
}

fn identifier(c: char, first: bool) -> bool {
    c == '_' || c.is_ascii_alphabetic() || (!first && c.is_ascii_digit())
}

/// The first variant's rules.
pub const RULES: NamingRules = NamingRules {
    reserved: &[KEYWORDS, SPECIAL],
    member_reserved: &[KEYWORDS, OBJECT],
    local_reserved: None,
    case,
    private_prefix: "",
    escape_suffix: "_",
    raw_keywords: &[],
    raw_prefix: "",
    identifier,
    block_scoped: true,
    same_type_shares: false,
    hoists_block_values: false,
    init_literals_avoid_module: false,
    members_prefixed: false,
    fields_apart: false,
    types_apart: false,
    modules_share_names: false,
    error_suffix: Some(("Error", "Exception")),
    // `TemperException`'s own.
    error_member_reserved: &["cause"],
};

/// How blocks denest after naming (`temper_tmpl::blocks`).
pub const BLOCKS: temper_tmpl::blocks::Rules = temper_tmpl::blocks::Rules::UniqueNames;

/// An error class's name, as [`RULES`]' `error_suffix` makes it from its
/// Temper name: `ParseException` for `ParseError`.
pub fn error_class(name: &str) -> String {
    match (RULES.error_suffix).and_then(|(from, to)| Some((name.strip_suffix(from)?, to))) {
        Some((stem, to)) => format!("{stem}{to}"),
        None => name.to_string(),
    }
}

/// A package's, file's, or directory's name from a library's or a part of
/// a module's path: lowercase words joined by `_`, as pub requires of a
/// package (`hello-world` is `hello_world`), never a reserved word.
pub fn snake(name: &str) -> String {
    let mut out = String::new();
    let mut lower = false;
    for c in name.chars() {
        if c.is_ascii_alphanumeric() {
            if c.is_ascii_uppercase() && lower {
                out.push('_');
            }
            lower = c.is_ascii_lowercase() || c.is_ascii_digit();
            out.push(c.to_ascii_lowercase());
        } else {
            lower = false;
            match c {
                '-' | '_' | ' ' | '.' => out.push('_'),
                c => out.push_str(&format!("u{:x}", c as u32)),
            }
        }
    }
    if out.is_empty() || out.starts_with(|c: char| c.is_ascii_digit()) {
        out.insert(0, '_');
    }
    if KEYWORDS.contains(&out.as_str()) {
        out.push('_');
    }
    out
}

/// An import's prefix from a file's name: `deepHelpers` for
/// `deep_helpers`.
pub fn prefix(file: &str) -> String {
    let mut out = String::new();
    for word in file.split('_').filter(|w| !w.is_empty()) {
        match out.is_empty() {
            true => out.push_str(word),
            false => {
                out.push_str(&word[..1].to_ascii_uppercase());
                out.push_str(&word[1..]);
            }
        }
    }
    if out.is_empty() || out.starts_with(|c: char| c.is_ascii_digit()) {
        out.insert_str(0, "lib");
    }
    if KEYWORDS.contains(&out.as_str()) || TYPE_KEYWORDS.contains(&out.as_str()) {
        out.push('_');
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn file_names() {
        for (name, file, pre) in [
            ("hello-world", "hello_world", "helloWorld"),
            ("HTMLParser", "htmlparser", "htmlparser"),
            ("fooBar", "foo_bar", "fooBar"),
            ("2d", "_2d", "lib2d"),
            ("class", "class_", "class_"),
            ("a.b", "a_b", "aB"),
            ("import", "import", "import_"),
        ] {
            assert_eq!(snake(name), file);
            assert_eq!(prefix(&snake(name)), pre);
        }
    }

    #[test]
    fn sorted() {
        for words in [KEYWORDS, TYPE_KEYWORDS, OBJECT] {
            assert!(words.is_sorted(), "{words:?}");
        }
    }
}
