//! The Dart backend on Kotlin Temper's functional tests that tmpl's
//! translation covers, in `temper-funtests`'s `cases/`, and on the shared
//! programs (`crates/temper-be-testkit/programs/`).
//!
//! - `goldens`: each program's generated code, its root module's file as
//!   the golden in `tests/goldens/` named for the test's path
//!   (`algos-fibonacci.dart`), and for a library of more than one module,
//!   or with tests, its other files too. To accept new or changed output,
//!   run with `UPDATE_SNAPSHOTS=1` and review the diff.
//! - `runs`: the programs, compiled together, as starting Dart's VM for
//!   each takes longer than all of them run, each log what the test expects
//!   of `dart`.
//! - `runs_tests`: those that run as tests do by `package:test`, through
//!   what `temper test -b dart` uses.
//! - `analyzes`: every generated file passes `dart analyze`, its warnings
//!   and infos as errors, in Dart's strictest modes.
//! - `runs_as_javascript`: the programs again, compiled to JavaScript, but
//!   those whose output needs what that hasn't ([`NOT_IN_JAVASCRIPT`]).
//!
//! Without Dart, they're skipped, with a message, or fail with
//! `TEMPER_REQUIRE_CHECKERS` set, as in CI.

use std::io::Read;
use std::path::{Path, PathBuf};
use std::process::{Command, Output, Stdio};
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, Instant};
use std::{env, fs};
use temper_be_dart::{DART, OutFile, names, tools, translate};
use temper_be_testkit::{self as kit, Case, Goldens};
use temper_tmpl::Tested;

fn cases() -> Vec<Case> {
    let tests = [
        &kit::CLASSES[..],
        &kit::NULLABLES[..],
        &kit::GENERICS[..],
        &kit::NAMES[..],
        &kit::FUNCTIONS[..],
        &kit::DEFAULTS[..],
        &kit::CORE_TYPES[..],
        &kit::CONNECTED[..],
        &kit::DIVISIONS[..],
        &kit::LOOPS_AND_CLASSES[..],
        &kit::TYPING[..],
        &kit::ANY_VALUES[..],
        &kit::CORE_CHECKS[..],
        &kit::ERRORS[..],
        &kit::TYPE_VALUES[..],
        &kit::ASYNC[..],
        &kit::TESTS[..],
        &kit::WITH_STD[..],
        &kit::NET[..],
    ]
    .concat();
    let mut cases = kit::cases_with("dart", &kit::PROGRAMS, &tests);
    if kit::huge_on() {
        cases.push(kit::huge());
    }
    for case in &mut cases {
        rename_host_code(case);
    }
    cases
}

/// A run of a program in sections (`host-declared-errors-cause`, of
/// `host-declared-errors`), a library of its own, with the program's host
/// code importing that library's module.
fn rename_host_code(case: &mut Case) {
    let Some(program) = case.dir.file_name().and_then(|f| f.to_str()) else {
        return;
    };
    if case.host_files.is_empty() || program == case.library {
        return;
    }
    let from = format!("'{}.dart'", names::snake(program));
    let to = format!("'{}.dart'", names::snake(&case.library));
    for (_, text) in &mut case.host_files {
        *text = text.replace(&from, &to);
    }
}

/// A case's generated files, or why there are none.
fn generate(case: &Case) -> Result<Vec<OutFile>, String> {
    translate(&kit::program_for(case, &DART.rules), &DART).map_err(|e| format!("{}: {e}", case.key))
}

#[test]
fn goldens() {
    kit::with_stack(|| {
        let mut goldens = Goldens::new(env!("CARGO_MANIFEST_DIR"));
        let mut failures = Vec::new();
        for case in cases() {
            let files = match generate(&case) {
                Ok(files) => files,
                Err(why) => {
                    failures.push(why);
                    continue;
                }
            };
            let root = format!(
                "{}/lib/src/{}.dart",
                case.library,
                names::snake(&case.library)
            );
            // The package's two files, the public one, the code, and the
            // program.
            let single = files.len() == 5;
            for file in &files {
                let rest = &file.path[case.library.len() + 1..];
                let name = match file.path == root {
                    true => format!("{}.dart", case.key),
                    false if single => continue,
                    false => {
                        let rest = rest.strip_prefix("lib/src/").unwrap_or(rest);
                        format!("{}.{}", case.key, rest.replace('/', "."))
                    }
                };
                goldens.check(&name, &file.text);
            }
        }
        kit::assert_none(&failures);
        goldens.finish();
    });
}

/// Where the generated libraries are: the runtime, std, and a package for
/// each case, all found by one package configuration, as each case's
/// library here is named for its key.
struct Built {
    dart: String,
    root: PathBuf,
    cases: Vec<Case>,
}

/// [`build`]'s, made once for every test here.
fn built() -> Option<&'static Built> {
    static BUILT: OnceLock<Option<Built>> = OnceLock::new();
    BUILT.get_or_init(build).as_ref()
}

/// Writes the runtime, std, and every case into `be-dart`, with a program,
/// `all.dart`, that runs the case that its argument names; `None` without
/// Dart.
fn build() -> Option<Built> {
    let Some(dart) = kit::tool("DART", "dart") else {
        kit::missing("no Dart (on PATH, or named by DART)");
        return None;
    };
    let root = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("be-dart");
    let _ = fs::remove_dir_all(&root);
    for (path, text) in temper_be_dart::runtime::FILES {
        kit::write_files(&root.join("temper-core"), [(*path, *text)]);
    }
    let write = |files: &[OutFile]| {
        kit::write_files(
            &root,
            files.iter().map(|f| (f.path.as_str(), f.text.as_str())),
        );
    };
    write(&translate(&kit::std_program(), &DART).unwrap_or_else(|e| panic!("std: {e}")));
    // `package:test`, which pub gets.
    let wanted = [Tested {
        name: "std".into(),
        tests: 1,
        metadata: Default::default(),
        uses: Vec::new(),
    }];
    let packages = root.with_file_name("be-dart-packages");
    let hosted = match tools::install(&packages, &wanted) {
        Ok(hosted) => hosted,
        Err(why) => {
            kit::missing(&format!("no package:test: {why}"));
            return None;
        }
    };
    let mut cases = cases();
    for case in &mut cases {
        // Its host code imports its module by the library's name.
        let from = format!("'{}.dart'", names::snake(&case.library));
        // `async` is a package that `package:test` uses.
        case.library = match case.key.as_str() {
            "async" => "async-case".into(),
            key => key.into(),
        };
        let to = format!("'{}.dart'", names::snake(&case.library));
        for (_, text) in &mut case.host_files {
            *text = text.replace(&from, &to);
        }
    }
    let mut all = cases.clone();
    all.push(ports());
    for case in &cases {
        for library in kit::libraries(case, "dart") {
            if !all.iter().any(|c| c.library == library.library) {
                all.push(library);
            }
        }
    }
    each(all.iter(), 8, |case| match generate(case) {
        Ok(files) => {
            write(&files);
            Vec::new()
        }
        Err(why) => vec![why],
    });
    let mut libraries = vec!["temper-core".to_string(), "std".to_string()];
    libraries.extend(all.iter().map(|c| c.library.clone()));
    let own: Vec<(String, String)> = (libraries.iter())
        .map(|l| (package_in(&root.join(l)), format!("../{l}/")))
        .collect();
    tools::configure(&root, &hosted, &own).unwrap();
    let programs = cases.iter().filter(|c| c.tests.is_none());
    let (mut imports, mut entries) = (String::new(), String::new());
    for (i, case) in programs.enumerate() {
        let package = package_in(&root.join(&case.library));
        imports.push_str(&format!(
            "import '{}/bin/{package}.dart' as p{i};\n",
            case.library
        ));
        entries.push_str(&format!("  '{}': p{i}.main,\n", case.key));
    }
    fs::write(
        root.join("all.dart"),
        format!(
            "{imports}\nfinal Map<String, void Function()> programs = {{\n{entries}}};\n\n\
             void main(List<String> args) => programs[args.single]!();\n"
        ),
    )
    .unwrap();
    Some(Built { dart, root, cases })
}

fn host_dir() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/host")
}

/// The library that `tests/host/host.dart` uses, besides shared ones.
fn ports() -> Case {
    let file = host_dir().join("ports.temper.md");
    let text = fs::read_to_string(&file).unwrap();
    Case::inline("ports", "ports.temper.md", text, Vec::new())
}

/// A generated package's name, by its `pubspec.yaml`.
fn package_in(dir: &Path) -> String {
    let text = fs::read_to_string(dir.join("pubspec.yaml")).unwrap();
    let first = text.lines().next().unwrap_or_default();
    first.trim_start_matches("name: ").to_string()
}

/// Runs `check` on every case, `threads` at a time, and fails with all
/// that failed.
fn each<'a>(
    cases: impl Iterator<Item = &'a Case> + Send,
    threads: usize,
    check: impl Fn(&Case) -> Vec<String> + Sync,
) {
    let next = Mutex::new(cases);
    let failures = Mutex::new(Vec::new());
    std::thread::scope(|scope| {
        for _ in 0..threads {
            // Room for the frontend's deepest recursion, in a debug build.
            let thread = std::thread::Builder::new().stack_size(256 << 20);
            let work = || {
                loop {
                    let Some(case) = next.lock().unwrap().next() else {
                        return;
                    };
                    let found = check(case);
                    failures.lock().unwrap().extend(found);
                }
            };
            thread.spawn_scoped(scope, work).unwrap();
        }
    });
    let mut failures = failures.into_inner().unwrap();
    failures.sort();
    kit::assert_none(&failures);
}

/// A program's run, ended, and so failed, after a minute.
fn run(command: &mut Command) -> Output {
    let mut child = command
        .stdin(Stdio::null())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let (mut stdout, mut stderr) = (child.stdout.take().unwrap(), child.stderr.take().unwrap());
    let out = std::thread::spawn(move || {
        let mut bytes = Vec::new();
        stdout.read_to_end(&mut bytes).unwrap();
        bytes
    });
    let err = std::thread::spawn(move || {
        let mut bytes = Vec::new();
        stderr.read_to_end(&mut bytes).unwrap();
        bytes
    });
    let end = Instant::now() + Duration::from_secs(60);
    let status = loop {
        if let Some(status) = child.try_wait().unwrap() {
            break status;
        }
        if Instant::now() > end {
            child.kill().unwrap();
            break child.wait().unwrap();
        }
        std::thread::sleep(Duration::from_millis(5));
    };
    Output {
        status,
        stdout: out.join().unwrap(),
        stderr: err.join().unwrap(),
    }
}

/// Every program, compiled at once ahead of time, as an app is for
/// release, and run by itself.
#[test]
fn runs() {
    kit::with_stack(|| {
        let Some(built) = built() else {
            return;
        };
        let exe = built.root.join("all.exe");
        let compiled = Command::new(&built.dart)
            .args(["compile", "exe", "-o"])
            .args([&exe, &built.root.join("all.dart")])
            .output()
            .unwrap();
        let said = kit::printed(&compiled.stderr) + &kit::printed(&compiled.stdout);
        assert!(compiled.status.success(), "{said}");
        each(
            built.cases.iter().filter(|c| c.tests.is_none()),
            8,
            |case| {
                let mut failures = Vec::new();
                // Compiled, functions of the same code are one, and a stack
                // trace names whichever; so what's expected of one is the VM's.
                let trace = case.stderr.iter().any(|l| l.contains("(package:"));
                let mut command = match trace {
                    true => Command::new(&built.dart),
                    false => Command::new(&exe),
                };
                if trace {
                    command.arg(built.root.join("all.dart"));
                }
                let out = run(command.arg(&case.key).current_dir(&built.root));
                kit::check_case(&mut failures, "dart", &case.key, &out, case);
                failures
            },
        );
    });
}

/// The cases that JavaScript's numbers, which Dart's `int`s are there,
/// can't run as Dart's own, each with why: an `Int64` past 2^53, or the
/// VM's stack traces.
const NOT_IN_JAVASCRIPT: &[(&str, &str)] = &[
    ("binary-std", "64-bit varints and hashes"),
    ("binary-std-core-bodies", "64-bit varints and hashes"),
    ("bytes", "Int64's limits"),
    ("bytes-core-bodies", "Int64's limits"),
    ("bytes-matrix", "Int64's limits"),
    ("bytes-matrix-core-bodies", "Int64's limits"),
    ("core-numbers", "Int64's limits, and floats' bits"),
    (
        "core-numbers-core-bodies",
        "Int64's limits, and floats' bits",
    ),
    ("layouts", "Int64's limits, and floats' bits"),
    ("panic-causes-uncaught-error", "the VM's stack trace"),
    (
        "panic-causes-uncaught-error-rethrown",
        "the VM's stack trace",
    ),
    ("panic-causes-uncaught-panic", "the VM's stack trace"),
    ("types-int-limits", "Int64's limits"),
    ("types-int-shifty", "64-bit bitwise results past 2^53"),
    ("types-json-syntax-tree", "JSON numbers past 2^53"),
];

/// The programs again, compiled to JavaScript, on Node.
#[test]
fn runs_as_javascript() {
    let Some(node) = kit::tool("NODE", "node") else {
        kit::missing("no Node (on PATH, or named by NODE)");
        return;
    };
    kit::with_stack(move || {
        let Some(built) = built() else {
            return;
        };
        let script = built.root.join("all.js");
        let compiled = Command::new(&built.dart)
            .args(["compile", "js", "-O1", "--no-source-maps", "-o"])
            .args([&script, &built.root.join("all.dart")])
            .output()
            .unwrap();
        let said = kit::printed(&compiled.stderr) + &kit::printed(&compiled.stdout);
        assert!(compiled.status.success(), "{said}");
        // What dart2js wants of the page it's for.
        fs::write(
            built.root.join("run.cjs"),
            "globalThis.self = globalThis;\n\
             globalThis.dartMainRunner = (main, args) => main([process.argv[2]]);\n\
             require('./all.js');\n",
        )
        .unwrap();
        let skipped = |c: &Case| NOT_IN_JAVASCRIPT.iter().any(|(key, _)| *key == c.key);
        let programs = (built.cases.iter()).filter(|c| c.tests.is_none() && !skipped(c));
        each(programs, 8, |case| {
            let mut failures = Vec::new();
            let out = run(Command::new(&node)
                .arg("run.cjs")
                .arg(&case.key)
                .current_dir(&built.root));
            // A page has no exit status, so a run that fails is one that
            // says what ended it.
            let mut case = case.clone();
            if case.fails {
                let said = kit::printed(&out.stderr);
                if !said.contains("Uncaught ") {
                    failures.push(format!("{}: didn't fail\n{said}", case.key));
                }
                failures.extend(
                    kit::wrongly_said(&case, &said)
                        .map(|why| format!("{}: {why}\n{said}", case.key)),
                );
                case.fails = false;
            }
            kit::check_log(&mut failures, &case.key, &out, &case.expected);
            failures
        });
    });
}

/// Cases that run as tests, by `package:test` on the VM, as `temper test
/// -b dart` runs them.
#[test]
fn runs_tests() {
    kit::with_stack(|| {
        let Some(built) = built() else {
            return;
        };
        each(
            built.cases.iter().filter(|c| c.tests.is_some()),
            8,
            |case| {
                let mut failures = Vec::new();
                let library = Tested {
                    name: case.library.clone(),
                    tests: 1,
                    metadata: Default::default(),
                    uses: Vec::new(),
                };
                let (found, said) = match (tools::TOOLS.test)(&built.root, &library, &[]) {
                    Ok(found) => (Some(found), String::new()),
                    Err(why) => (None, why),
                };
                let out = Output {
                    status: Default::default(),
                    stdout: Vec::new(),
                    stderr: said.into_bytes(),
                };
                kit::check_tests(&mut failures, case, found, &out, str::to_string);
                failures
            },
        );
    });
}

/// What `tests/host/host.dart` logs: see there.
const HOST: &str = "\
extends 3 6 true busy
with 6 12 true busy
implements 0 -1 true idle
buffer 30 60 true busy
ack, ack
payload of 3, 3 bytes
cba
broken: line down
Refused: refused (code: -3); refused (code: -3); -3
panic: index 0 out of bounds for length 0
refused -19, fine
total 3
kept 010203
box 090203
later 42, steps [0, -1, 1, -1, 2, -1]
fibonacci 0 1 1 2 3 5 8 13
sorted [3, 2, 1]
guarded -1";

/// Host code that implements a library's interfaces, switches over its
/// types, and awaits its promises, as Dart does with its own; and what
/// the analyzer says of host code that's wrong.
#[test]
fn hosts() {
    kit::with_stack(|| {
        let Some(built) = built() else {
            return;
        };
        let host = built.root.join("host.dart");
        fs::copy(host_dir().join("host.dart"), &host).unwrap();
        let out = run(Command::new(&built.dart).arg(&host));
        let mut logged = kit::printed(&out.stdout);
        // Libraries' own logs, as their top-level code runs.
        logged = (logged.lines())
            .skip_while(|l| !l.starts_with("extends "))
            .filter(|l| HOST.lines().any(|h| h == *l))
            .collect::<Vec<_>>()
            .join("\n");
        assert_eq!(logged, HOST, "{}", String::from_utf8_lossy(&out.stderr));
        // Apart, so `analyzes` leaves it out, but under the package
        // configuration.
        let wrong = built.root.join(".wrong/wrong.dart");
        fs::create_dir_all(wrong.parent().unwrap()).unwrap();
        fs::copy(host_dir().join("wrong.dart"), &wrong).unwrap();
        let out = run(Command::new(&built.dart)
            .args(["analyze", "--format=machine"])
            .arg(&wrong));
        let said = kit::printed(&out.stdout) + &kit::printed(&out.stderr);
        let mut codes: Vec<&str> = (said.lines())
            .filter(|l| l.starts_with("ERROR|"))
            .filter_map(|l| l.split('|').nth(2))
            .collect();
        codes.sort();
        assert_eq!(
            codes,
            [
                "INVALID_USE_OF_TYPE_OUTSIDE_LIBRARY",
                "NON_ABSTRACT_CLASS_INHERITS_ABSTRACT_MEMBER",
                "NON_ABSTRACT_CLASS_INHERITS_ABSTRACT_MEMBER",
                "NON_EXHAUSTIVE_SWITCH_EXPRESSION",
            ],
            "{said}"
        );
    });
}

#[test]
fn analyzes() {
    kit::with_stack(|| {
        let Some(built) = built() else {
            return;
        };
        let host = built.root.join("host_checked.dart");
        fs::copy(host_dir().join("host.dart"), host).unwrap();
        fs::write(
            built.root.join("analysis_options.yaml"),
            "analyzer:\n  language:\n    strict-casts: true\n    strict-raw-types: true\n",
        )
        .unwrap();
        let out = Command::new(&built.dart)
            .args(["analyze", "--fatal-infos", "--format=machine"])
            .arg(&built.root)
            .output()
            .unwrap();
        let said = format!("{}{}", kit::printed(&out.stdout), kit::printed(&out.stderr));
        assert!(out.status.success(), "{said}");
    });
}
