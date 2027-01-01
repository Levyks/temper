//! Temper's Dart backend: tmpl in, Dart out.
//!
//! Works from tmpl alone (notes/tmpl/overview.md, "Boundaries"). Its one
//! variant, [`DART`], writes a pub package for a library: a public file for
//! each module, `lib/helpers.dart`, which exports what the module does from
//! its code, `lib/src/helpers.dart`; a program that runs it; and its tests,
//! for `package:test`. Code follows Dart's own conventions: lower camel
//! case names, `final` and `const`, `=>` bodies, string interpolation,
//! `sealed` and `final` classes, and `dart format`'s layout where it's
//! simple.
//!
//! The pipeline: tmpl's lowerings, the program partitioned by reach
//! ([`temper_tmpl::reach::partition`]: what only tests reach in the tests'
//! files, what nothing does left out), the naming pass
//! ([`temper_tmpl::naming::assign`]) with Dart's rules ([`names::RULES`]),
//! then [`translate`] into Dart's output tree ([`tree`]), with operators
//! spelled by [`ops`] and core's connected declarations by [`connected`],
//! then the printer.
//!
//! Types: `Int32` and `Int64` are both `int`, `Int32`'s results wrapped to
//! 32 bits; core's lists and maps are Dart's own, a `List` or `Map` one
//! that can't be changed; `Pair` is `MapEntry`, `Bytes` a `Uint8List`
//! copied where it crosses an API, `Promise` a `Future`, and std's `Date` a
//! `DateTime`. Generated code runs on the Dart VM and compiled, for a
//! phone or a desktop, or to WebAssembly; compiled to JavaScript, where an
//! `int` is a JavaScript number, an `Int64` is exact only to 2^53.
//!
//! Errors are exceptions, and a panic is a Dart `Error`, which no handler
//! catches. Anything the translation can't write is [`NotYet`].

pub mod connected;
pub mod names;
pub mod ops;
pub mod runtime;
// Not in wasm, which runs no tools.
#[cfg(any(unix, windows))]
pub mod tools;
pub mod translate;
pub mod tree;

use std::fmt;
use temper_tmpl::coroutines::CoroutineStrategy;
use temper_tmpl::naming::{NamingRules, assign_checked};
use temper_tmpl::version::{self, Spelling};
use temper_tmpl::{Features, Profile, Program};

/// A named set of translation choices for Dart.
pub struct Variant {
    /// Its name on the command line: `dart`.
    pub name: &'static str,
    /// What it handles natively, which lowering and validation read.
    pub profile: Profile,
    pub rules: NamingRules,
    /// The Dart SDKs it's for, as pub spells them.
    pub sdk: &'static str,
}

pub static DART: Variant = Variant {
    name: "dart",
    profile: Profile {
        native: Features::SWITCH.with(Features::NEVER),
        // `sync*` and `async`, but where a program's generators can't be
        // ([`lowered`]).
        coroutines: CoroutineStrategy::TranslateToGenerator,
    },
    rules: names::RULES,
    sdk: "^3.5.0",
};

/// Something the translation doesn't cover yet.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NotYet {
    pub what: String,
}

impl fmt::Display for NotYet {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "not yet in the Dart backend: {}", self.what)
    }
}

impl std::error::Error for NotYet {}

pub use temper_tmpl::OutFile;

/// What a library's config may set for this backend, `export let dart:
/// DartConfig = { … };`.
pub const CONFIG: temper_tmpl::ConfigType = temper_tmpl::ConfigType {
    key: "dart",
    class: "DartConfig",
    source: include_str!("config.temper"),
    properties: &[
        temper_tmpl::Property {
            name: "name",
            doc: "The pub package's name, which code that uses the library imports, as `example_geometry`; else the library's name in snake case.",
            kind: temper_tmpl::ConfigKind::String {
                form: "a pub package's name, lowercase words joined by `_`, as `example_geometry`",
                valid: pub_name,
            },
        },
        temper_tmpl::Property {
            name: "dependencies",
            doc: "Pub packages that the library's host code uses, each `\"name:version\"`, as `\"pointycastle:^3.9.1\"`.",
            kind: temper_tmpl::ConfigKind::Strings {
                form: "name:version",
                package: |d| pub_dependency(d).map(|(name, _)| name.to_string()),
            },
        },
    ],
    std: &[("name", "temper_std")],
    names: |library, metadata| vec![translate::package_name(library, metadata)],
    runtime: &["temper_core"],
};

/// Whether a name is one that pub takes for a package: a Dart identifier
/// in lowercase, and no reserved word.
pub fn pub_name(name: &str) -> bool {
    name.starts_with(|c: char| c.is_ascii_lowercase() || c == '_')
        && (name.chars()).all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_')
        && !names::KEYWORDS.contains(&name)
}

/// A package that a config's `dependencies` lists, as `"name:version"`:
/// its name, and a version, `1.4.1` or `1.0.0-beta.2+b`, maybe with `^`
/// for those compatible with it.
pub fn pub_dependency(text: &str) -> Option<(&str, &str)> {
    match temper_tmpl::dependency_parts(text, ":", 2)?.as_slice() {
        &[name, version]
            if pub_name(name)
                && (version.strip_prefix('^').unwrap_or(version))
                    .parse::<Semantic>()
                    .is_ok() =>
        {
            Some((name, version))
        }
        _ => None,
    }
}

/// A version in full, `1.2.3`, with any pre-release and build.
struct Semantic;

impl std::str::FromStr for Semantic {
    type Err = ();

    fn from_str(text: &str) -> Result<Semantic, ()> {
        let numbers = text.split(['-', '+']).next().unwrap_or_default();
        let digits = |n: &str| !n.is_empty() && n.chars().all(|c| c.is_ascii_digit());
        let whole = numbers.split('.').count() == 3 && numbers.split('.').all(digits);
        match whole && temper_tmpl::spelled(text, ".+-") {
            true => Ok(Semantic),
            false => Err(()),
        }
    }
}

/// This backend, as tools list it ([`temper_tmpl::Backend`]).
pub const BACKEND: temper_tmpl::Backend = temper_tmpl::Backend {
    name: "dart",
    comment: "//",
    runtime: if cfg!(target_family = "wasm") {
        &[]
    } else {
        runtime::FILES
    },
    runtime_version: &runtime::VERSION,
    rules: &DART.rules,
    translate: |p, _| translate(p, &DART).map_err(|e| e.to_string()),
    config: &CONFIG,
    default: true,
    #[cfg(any(unix, windows))]
    tools: Some(&tools::TOOLS),
    #[cfg(not(any(unix, windows)))]
    tools: None,
};

/// std's modules with support code in Dart: each module's path, and the
/// file beside its own in `lib/src`, whose functions its connected members
/// call ([`connected::Connection::Support`]); and whether other libraries'
/// code calls them too, so that the module exports them.
pub const STD_SUPPORT: &[(&str, &str, bool)] = &[
    (
        "regex",
        include_str!("../runtime/std/regex_support.dart"),
        false,
    ),
    (
        "temporal",
        include_str!("../runtime/std/temporal_support.dart"),
        true,
    ),
];

/// The program after the shared lowerings that the profile picks, its
/// generators Dart's own, or where one isn't an `async` block but awaits,
/// which neither `sync*` nor `async` can be, all state machines.
fn lowered(p: &Program, variant: &Variant) -> Result<Option<Program>, NotYet> {
    let lower = |profile: &Profile| profile.lower(p).map_err(|what| NotYet { what });
    let own = lower(&variant.profile)?;
    if !translate::needs_machines(own.as_ref().unwrap_or(p)) {
        return Ok(own);
    }
    lower(&Profile {
        coroutines: CoroutineStrategy::TranslateToRegularFunction,
        ..variant.profile.clone()
    })
}

/// Translates a library into a pub package:
///
/// ```text
/// hello-world/pubspec.yaml               the package, hello_world
/// hello-world/pubspec_overrides.yaml     where the packages it uses are here
/// hello-world/lib/hello_world.dart       what its root module exports
/// hello-world/lib/src/hello_world.dart   its root module
/// hello-world/lib/helpers.dart           what another module exports
/// hello-world/lib/src/helpers.dart       that module, `helpers`
/// hello-world/lib/src/_connected.dart    host code, copied
/// hello-world/bin/hello_world.dart       a program that runs it
/// hello-world/test/hello_world_test.dart the root module's tests
/// ```
pub fn translate(p: &Program, variant: &Variant) -> Result<Vec<OutFile>, NotYet> {
    let bodied = temper_tmpl::core_bodies::apply(p, |q| connected::lookup(q).is_some());
    let p = bodied.as_ref().unwrap_or(p);
    let copied = temper_tmpl::boundary::lower(p, connected::BOUNDARY);
    let p = copied.as_ref().unwrap_or(p);
    let lowered = lowered(p, variant)?;
    let p = lowered.as_ref().unwrap_or(p);
    // Operands that run before a handler or a block's value, which Dart
    // writes as statements before, held first (`temper_tmpl::spill`).
    let spilled = temper_tmpl::spill::spill(p);
    let p = spilled.as_ref().unwrap_or(p);
    let parted = temper_tmpl::reach::partition(p, connected::connects_std);
    let p = &parted;
    let names = assign_checked(p, &variant.rules).map_err(|what| NotYet { what })?;
    let p = &temper_tmpl::blocks::denest(parted, &names, names::BLOCKS);
    let library = &p.library.name;
    let package = translate::package_of(p, library);
    let whole = translate::Whole::of(p, &names);
    let mut files = Vec::new();
    let mut tested = false;
    for module in &p.modules {
        let file = translate::module_file(p, module.decl);
        let mut translator = translate::Translator::new(p, &names, &whole);
        let parts = translator.module(module)?;
        let support = (STD_SUPPORT.iter()).find(|(m, ..)| library == "std" && module.path == *m);
        let src = match file.matches('/').count() {
            0 => "src/".to_string(),
            deep => format!("{}src/", "../".repeat(deep)),
        };
        let mut exports = vec![format!(
            "export '{src}{file}.dart' show {};",
            parts.exports.join(", ")
        )];
        if support.is_some_and(|(.., public)| *public) {
            exports.push(format!("export '{src}{file}_support.dart';"));
        }
        if library == "std" && module.path == "net" {
            exports.push("export 'package:temper_core/temper_core.dart' show NetResponse;".into());
        }
        files.push(OutFile {
            path: format!("{library}/lib/{file}.dart"),
            text: tree::file(&tree::File {
                directives: exports,
                ..tree::File::default()
            }),
        });
        files.push(OutFile {
            path: format!("{library}/lib/src/{file}.dart"),
            text: tree::file(&parts.file),
        });
        if let Some((_, text, _)) = support {
            files.push(OutFile {
                path: format!("{library}/lib/src/{file}_support.dart"),
                text: text.to_string(),
            });
        }
        if let Some(tests) = &parts.tests {
            tested = true;
            files.push(OutFile {
                path: format!("{library}/test/{file}_test.dart"),
                text: tree::file(tests),
            });
        }
    }
    files.extend(translate::host_files(p));
    files.push(OutFile {
        path: format!("{library}/bin/{package}.dart"),
        text: program(p, &package),
    });
    let mut all = vec![
        OutFile {
            path: format!("{library}/pubspec.yaml"),
            text: pubspec(p, &package, tested, variant),
        },
        OutFile {
            path: format!("{library}/pubspec_overrides.yaml"),
            text: overrides(p),
        },
    ];
    all.extend(files);
    Ok(all)
}

/// The program: the root module's top-level code, or without a root
/// module, every module's.
fn program(p: &Program, package: &str) -> String {
    let root = p.modules.iter().any(|m| m.path.is_empty());
    let modules: Vec<String> = (p.modules.iter())
        .filter(|m| !root || m.path.is_empty())
        .map(|m| translate::module_file(p, m.decl))
        .collect();
    let mut out = String::new();
    let mut imports: Vec<String> = (modules.iter().enumerate())
        .map(|(i, file)| {
            format!(
                "import 'package:{package}/{file}.dart' as {};\n",
                alias(modules.len(), i)
            )
        })
        .collect();
    imports.push("import 'package:temper_core/temper_core.dart' as temper;\n".into());
    imports.sort();
    out.push_str(&imports.concat());
    out.push_str("\nvoid main() {\n");
    match modules.len() {
        1 => out.push_str("  temper.runProgram(program.$init);\n"),
        n => {
            out.push_str("  temper.runProgram(() {\n");
            for i in 0..n {
                out.push_str(&format!("    {}.$init();\n", alias(n, i)));
            }
            out.push_str("  });\n");
        }
    }
    out.push_str("}\n");
    out
}

fn alias(count: usize, i: usize) -> String {
    match count {
        1 => "program".into(),
        _ => format!("module{}", i + 1),
    }
}

/// A YAML string, in double quotes, as JSON's are.
fn quoted(text: &str) -> String {
    temper_tmpl::json_string(text)
}

/// The package's `pubspec.yaml`: the config's metadata, the runtime, the
/// libraries it uses, and the packages its host code does; a library that
/// only its tests use, and `package:test`, are for development. A library
/// without a version of its own isn't for publishing.
fn pubspec(p: &Program, package: &str, tested: bool, variant: &Variant) -> String {
    let meta = p.metadata();
    let mut out = format!("name: {package}\n");
    if let Some(text) = meta.get("description") {
        out.push_str(&format!("description: {}\n", quoted(text)));
    }
    match p.library.version.as_str() {
        "0.0.0" | "" => out.push_str("publish_to: none\n"),
        v => {
            let version = temper_tmpl::spell_version(v, Spelling::SemVer);
            out.push_str(&format!("version: {}\n", quoted(&version)));
        }
    }
    for key in ["homepage", "repository"] {
        if let Some(url) = meta.get(key) {
            out.push_str(&format!("{key}: {}\n", quoted(url)));
        }
    }
    out.push_str(&format!("\nenvironment:\n  sdk: {}\n", variant.sdk));
    let tests_only = temper_tmpl::analysis::test_only_libraries(p);
    let runtime = version::current().spell(Spelling::SemVer);
    let mut uses = vec![("temper_core".to_string(), quoted(&runtime))];
    let mut dev = Vec::new();
    for (name, version) in p.dependencies() {
        let version = match version {
            "0.0.0" => "any".to_string(),
            v => quoted(&temper_tmpl::spell_version(v, Spelling::SemVer)),
        };
        let entry = (translate::package_of(p, name), version);
        match tests_only.iter().any(|l| l == name) {
            true => dev.push(entry),
            false => uses.push(entry),
        }
    }
    for listed in CONFIG.strings(p.metadata(), "dependencies") {
        if let Some((name, version)) = pub_dependency(listed) {
            uses.push((name.to_string(), quoted(version)));
        }
    }
    if tested {
        dev.push(("test".into(), quoted(TEST_VERSION)));
    }
    for (title, mut entries) in [("dependencies", uses), ("dev_dependencies", dev)] {
        if entries.is_empty() {
            continue;
        }
        entries.sort();
        out.push_str(&format!("\n{title}:\n"));
        for (name, version) in entries {
            out.push_str(&format!("  {name}: {version}\n"));
        }
    }
    out
}

/// The `package:test` that generated tests use.
pub const TEST_VERSION: &str = "^1.25.0";

/// `pubspec_overrides.yaml`, which pub reads only here, never from a
/// published package: the runtime and the libraries it uses are in the
/// directories beside this one.
fn overrides(p: &Program) -> String {
    let mut entries = vec![("temper_core".to_string(), "temper-core".to_string())];
    for (name, _) in p.dependencies() {
        entries.push((translate::package_of(p, name), name.to_string()));
    }
    // std, which another library may use.
    if p.library.name != "std" && !entries.iter().any(|(_, dir)| dir == "std") {
        let none = temper_tmpl::Metadata::default();
        entries.push((translate::package_name("std", &none), "std".into()));
    }
    entries.sort();
    let mut out = String::from("dependency_overrides:\n");
    for (package, dir) in entries {
        out.push_str(&format!(
            "  {package}:\n    path: {}\n",
            quoted(&format!("../{dir}"))
        ));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pub_spellings() {
        for (text, parts) in [
            ("pointycastle:^3.9.1", ("pointycastle", "^3.9.1")),
            ("a_b2:1.0.0-beta.2+b", ("a_b2", "1.0.0-beta.2+b")),
        ] {
            assert_eq!(pub_dependency(text), Some(parts), "{text}");
        }
        for text in [
            "pointycastle",
            "Pointy:1.0.0",
            "a-b:1.0.0",
            "class:1.0.0",
            "a:1.0",
            "a:1",
            "a:any",
            "a:>=1.0.0 <2.0.0",
            "a:^^1.0.0",
            "a:-1.0.0",
            "a:1.0.0\n  path: ../x",
            "a:{git: x}",
            "a:1.0.0:2",
            "../a:1.0.0",
            "a:1.0.0 #",
        ] {
            assert_eq!(pub_dependency(text), None, "{text}");
        }
    }
}
