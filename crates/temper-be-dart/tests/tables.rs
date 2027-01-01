//! The Dart variant's tables: every operator spelled, every connection
//! keyed by a connected declaration of core or one of std's this backend
//! connects, every type connection by a type of core, and every function
//! of the runtime's that any of them calls one that it has.

use std::fs;
use std::path::PathBuf;
use temper_be_dart::connected::{self, Connection, From};
use temper_be_dart::ops::{self, Spelling};
use temper_tmpl::ops::{OPS, Op};
use temper_tmpl::{DeclKind, Facts, Program, QNames, text};

#[test]
fn every_operator_is_spelled() {
    assert_eq!(ops::unspelled(), Vec::<&str>::new());
}

/// temper-tmpl's core fixture, checked against core there.
fn core() -> Program {
    let path =
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../temper-tmpl/tests/fixtures/core.tmpl");
    text::read(&fs::read_to_string(path).unwrap()).unwrap()
}

fn qnames_of(p: &Program, keep: impl Fn(temper_tmpl::DeclId) -> bool) -> Vec<String> {
    let qnames = QNames::derive(p);
    (p.decls.ids())
        .filter(|&d| p.decls.contains(d) && keep(d))
        .filter_map(|d| qnames.get(d).map(|q| q.to_string()))
        .collect()
}

/// Sorted and unique, for lookup, and each of core's keys one of `known`,
/// each of std's one that the backend's std table lists.
fn check(keys: &[&str], known: &[String]) {
    assert!(keys.is_sorted_by(|a, b| a < b), "sorted and unique");
    for key in keys {
        match key.starts_with("std/") {
            true => assert!(connected::connects_std(key), "{key} isn't in STD"),
            false => assert!(known.iter().any(|q| q == key), "{key} isn't in core"),
        }
    }
}

#[test]
fn connections_name_connected_declarations() {
    let p = core();
    let keys: Vec<&str> = connected::TABLE.iter().map(|(k, _)| *k).collect();
    let connected = |d| p.decls.get(d).facts.contains(Facts::CONNECTED);
    check(&keys, &qnames_of(&p, connected));
    let keys: Vec<&str> = connected::TYPES.iter().map(|(k, _)| *k).collect();
    let types = |d| matches!(p.decls.get(d).kind, DeclKind::Class | DeclKind::Interface);
    check(&keys, &qnames_of(&p, types));
    assert!(connected::STD.is_sorted());
}

#[test]
fn helpers_are_the_runtimes() {
    let (mut runtime, mut support) = (String::new(), String::new());
    for (path, text) in temper_be_dart::runtime::FILES {
        if path.ends_with(".dart") {
            runtime.push_str(text);
        }
    }
    for (_, text, _) in temper_be_dart::STD_SUPPORT {
        support.push_str(text);
    }
    let has = |text: &str, name: &str| {
        [" ", "\n"].iter().any(|before| {
            ["(", "<", " ", " {"]
                .iter()
                .any(|after| text.contains(&format!("{before}{name}{after}")))
        })
    };
    let mut helpers = vec![
        "cast",
        "launch",
        "listOf",
        "panic",
        "runProgram",
        "runTest",
        "settled",
    ];
    for i in 0..OPS.len() as u32 {
        if let Some(Spelling::Helper(f) | Spelling::HelperUnary(f) | Spelling::HelperWith(f, _)) =
            ops::spelling(Op(i))
        {
            helpers.push(f);
        }
    }
    for (_, connection) in connected::TABLE {
        match connection {
            Connection::Helper(f) => helpers.push(f),
            Connection::Support(f) => assert!(has(&support, f), "{f} isn't in std's support"),
            _ => {}
        }
    }
    for (_, ty) in connected::TYPES {
        if ty.from == From::Runtime {
            helpers.push(ty.name);
        }
    }
    for helper in helpers {
        assert!(has(&runtime, helper), "{helper} isn't in temper_core");
    }
}
