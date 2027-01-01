//! How Dart runs built libraries' tests, for `temper test -b dart`, and a
//! library's program, for `temper run -b dart`: with `dart`, or `DART`,
//! from Dart's or Flutter's SDK.
//!
//! Dart finds packages by a `package_config.json`, which `dart pub get`
//! writes for a package and all it uses. Here one in
//! `temper.out/dart/.dart_tool`, where Dart looks for what's under it,
//! lists the runtime, std, and every library, so a run needs no pub, and
//! no network. `package:test`, and the packages that libraries' configs
//! list, pub gets once, into its cache, from a package of their own in
//! `temper.out/dart/.deps` ([`install`]), from the cache alone where it
//! has them.

use std::path::{Path, PathBuf};
use std::process::Command;
use temper_tmpl::tools::{
    files_with, identity, install_once, output, program, slashed_path, step, tool, tool_failed,
};
use temper_tmpl::{TestResults, Tested, Tools};

pub const TOOLS: Tools = Tools {
    prepare: Some(prepare),
    build_dirs: &[".dart_tool"],
    note: None,
    test,
    run,
    dirs: &[".dart_tool", ".deps"],
};

fn dart() -> Command {
    let mut command = Command::new(tool("DART", "dart"));
    command.arg("--disable-analytics");
    command
}

fn run(dir: &Path, library: &Tested, _: &[Tested]) -> Result<bool, String> {
    let package = crate::translate::package_name(&library.name, &library.metadata);
    program(
        Command::new(tool("DART", "dart"))
            .arg(format!("{}/bin/{package}.dart", library.name))
            .current_dir(dir),
        "dart",
    )
}

/// The packages that pub gets: those that configs list, and where a
/// library has tests, `package:test`.
fn hosted(all: &[Tested]) -> Vec<(String, String)> {
    let mut packages: Vec<(String, String)> = (all.iter())
        .flat_map(|l| crate::CONFIG.strings(&l.metadata, "dependencies"))
        .filter_map(|d| crate::pub_dependency(d))
        .map(|(name, version)| (name.to_string(), version.to_string()))
        .collect();
    if all.iter().any(|l| l.tests > 0) {
        packages.push(("test".into(), crate::TEST_VERSION.into()));
    }
    packages.sort();
    packages.dedup();
    packages
}

/// Gets the packages that pub must, once for each list of them and Dart
/// ([`install_once`]), giving the `packages` entries of the configuration
/// that pub writes, but the one for the package made for them.
pub fn install(dir: &Path, all: &[Tested]) -> Result<Vec<String>, String> {
    let deps = dir.join(".deps");
    let packages = hosted(all);
    let mut manifest = String::new();
    if !packages.is_empty() {
        manifest = format!(
            "name: {DEPS}\npublish_to: none\nenvironment:\n  sdk: {}\ndependencies:\n",
            crate::DART.sdk
        );
        for (name, version) in &packages {
            manifest.push_str(&format!("  {name}: \"{version}\"\n"));
        }
    }
    let version = || identity(&tool("DART", "dart"), &["--version"]);
    let installed = install_once(&deps, "pubspec.yaml", &manifest, version, |deps| {
        let get = |offline: &[&str]| {
            step(
                dart().args(["pub", "get"]).args(offline).current_dir(deps),
                "dart pub get",
            )
        };
        get(&["--offline"]).or_else(|_| get(&[]))
    })?;
    if !installed {
        return Ok(Vec::new());
    }
    let config = deps.join(".dart_tool/package_config.json");
    let text =
        std::fs::read_to_string(&config).map_err(|e| format!("{}: {e}", slashed_path(&config)))?;
    Ok(entries(&text))
}

/// The package made for what pub gets.
const DEPS: &str = "temper_deps";

/// The entries of a package configuration's `packages`, objects of strings
/// alone, but [`DEPS`]'s.
fn entries(config: &str) -> Vec<String> {
    let list = config.split_once("\"packages\"").map_or("", |(_, l)| l);
    let list = list.split_once('[').map_or("", |(_, l)| l);
    let list = list.split_once(']').map_or("", |(l, _)| l);
    (list.split('}'))
        .filter_map(|e| Some(e.split_once('{')?.1.trim().to_string()))
        .filter(|e| !e.contains(&format!("\"{DEPS}\"")))
        .collect()
}

/// Writes the package configuration that every run reads.
fn prepare(dir: &Path, all: &[Tested]) -> Result<(), String> {
    let hosted = install(dir, all)?;
    let mut own = vec![
        ("temper_core".to_string(), "../temper-core/".to_string()),
        (
            crate::translate::package_name("std", &Default::default()),
            "../std/".to_string(),
        ),
    ];
    own.extend((all.iter()).filter(|l| l.name != "std").map(|l| {
        let package = crate::translate::package_name(&l.name, &l.metadata);
        (package, format!("../{}/", l.name))
    }));
    // Dart finds one package by a name.
    let taken = |name: &str| {
        hosted
            .iter()
            .any(|e| e.contains(&format!("\"name\": \"{name}\"")))
    };
    if let Some((name, _)) = own.iter().find(|(name, _)| taken(name)) {
        return Err(format!(
            "a library's Dart package is {name}, as is one that its tests or host code use; \
             name it apart in its config: export let dart: DartConfig = {{ name: \"…\" }};"
        ));
    }
    configure(dir, &hosted, &own)
}

/// Writes `dir`'s package configuration: what pub got, by its entries in
/// its own configuration ([`install`]), and packages by name and root,
/// a URI from `dir/.dart_tool`.
pub fn configure(dir: &Path, hosted: &[String], own: &[(String, String)]) -> Result<(), String> {
    let language = crate::DART.sdk.trim_start_matches('^');
    let language = language.rsplit_once('.').map_or(language, |(v, _)| v);
    let quoted = temper_tmpl::json_string;
    let own = own.iter().map(|(package, root)| {
        format!(
            "\"name\": {}, \"rootUri\": {}, \"packageUri\": \"lib/\", \
             \"languageVersion\": \"{language}\"",
            quoted(package),
            quoted(root),
        )
    });
    let lines: Vec<String> = (hosted.iter().cloned().chain(own))
        .map(|p| format!("    {{{p}}}"))
        .collect();
    let text = format!(
        "{{\n  \"configVersion\": 2,\n  \"packages\": [\n{}\n  ]\n}}\n",
        lines.join(",\n")
    );
    let path = dir.join(".dart_tool/package_config.json");
    (path.parent())
        .map_or(Ok(()), std::fs::create_dir_all)
        .and_then(|()| std::fs::write(&path, text))
        .map_err(|e| format!("{}: {e}", slashed_path(&path)))
}

/// `package:test`'s command, from the package configuration.
fn test_command(dir: &Path) -> Result<PathBuf, String> {
    let config = dir.join(".dart_tool/package_config.json");
    let text = std::fs::read_to_string(&config).unwrap_or_default();
    (entries(&text).into_iter())
        .find(|e| e.contains("\"name\": \"test\""))
        .and_then(|e| {
            let uri = e
                .split_once("\"rootUri\": \"")?
                .1
                .split_once('"')?
                .0
                .to_string();
            let path = uri.strip_prefix("file://")?;
            // `/C:/…` on Windows.
            let path = match cfg!(windows) {
                true => path.trim_start_matches('/'),
                false => path,
            };
            Some(PathBuf::from(unescaped(path)).join("bin/test.dart"))
        })
        .ok_or_else(|| "no package:test for dart".to_string())
}

/// A URI's path, each `%XX` as its byte.
fn unescaped(path: &str) -> String {
    let mut bytes = Vec::new();
    let mut rest = path.as_bytes();
    while let Some((&b, after)) = rest.split_first() {
        let hex = (b == b'%')
            .then(|| std::str::from_utf8(after.get(..2)?).ok())
            .flatten()
            .and_then(|h| u8::from_str_radix(h, 16).ok());
        bytes.push(hex.unwrap_or(b));
        rest = if hex.is_some() { &after[2..] } else { after };
    }
    String::from_utf8_lossy(&bytes).into_owned()
}

fn test(dir: &Path, library: &Tested, _: &[Tested]) -> TestResults {
    let tests = dir.join(&library.name).join("test");
    let mut files = Vec::new();
    files_with(&tests, "dart", &mut files);
    files.retain(|f| f.to_string_lossy().ends_with("_test.dart"));
    if files.is_empty() {
        return Err(format!("no test files in {}/test", library.name));
    }
    let config = std::path::absolute(dir.join(".dart_tool/package_config.json"))
        .map_err(|e| e.to_string())?;
    // No time limit but `--timeout`'s, which ends the run.
    let run = output(
        Command::new(tool("DART", "dart"))
            .arg(format!("--packages={}", config.display()))
            .arg(test_command(dir)?)
            .args(["--reporter=json", "--timeout=none"])
            .arg("test")
            .current_dir(dir.join(&library.name)),
        "dart",
    )?;
    match results(&String::from_utf8_lossy(&run.stdout)) {
        Some(results) => Ok(results),
        None => Err(tool_failed("no test results", &run)),
    }
}

/// Each test's name and its error, from what `package:test`'s JSON
/// reporter writes: an event a line, a test's start, its errors, and its
/// end. A file that doesn't load is a hidden test that fails, named
/// `loading PATH`. `None` where the run didn't end.
pub fn results(events: &str) -> Option<Vec<(String, Option<String>)>> {
    let mut tests: Vec<(u64, String, Vec<String>)> = Vec::new();
    let mut out = Vec::new();
    let mut done = false;
    for line in events.lines().filter(|l| l.starts_with('{')) {
        let id = |key: &str| number(line, key);
        match field(line, "type").as_deref() {
            Some("testStart") => {
                let test = line.split_once("\"test\":").map_or("", |(_, t)| t);
                tests.push((number(test, "id")?, field(test, "name")?, Vec::new()));
            }
            Some("error") => {
                let (id, error) = (id("testID")?, field(line, "error")?);
                let test = tests.iter_mut().find(|(t, ..)| *t == id)?;
                test.2.push(error);
            }
            Some("testDone") => {
                let id = id("testID")?;
                let (_, name, errors) = tests.iter().find(|(t, ..)| *t == id)?;
                if line.contains("\"hidden\":true") && errors.is_empty() {
                    continue;
                }
                let failed = !line.contains("\"result\":\"success\"");
                let why = match errors.is_empty() {
                    true => failed.then(|| "failed".to_string()),
                    false => Some(errors.join("\n")),
                };
                out.push((name.replace('\\', "/"), why));
            }
            Some("done") => done = true,
            _ => {}
        }
    }
    done.then_some(out)
}

/// The first number of this key in an object's JSON, as written without
/// spaces.
fn number(json: &str, key: &str) -> Option<u64> {
    let after = json.split_once(&format!("\"{key}\":"))?.1;
    let end = after.find(|c: char| !c.is_ascii_digit())?;
    after[..end].parse().ok()
}

/// The first string of this key.
fn field(json: &str, key: &str) -> Option<String> {
    let text = json.split_once(&format!("\"{key}\":\""))?.1;
    let mut out = String::new();
    let mut units = Vec::new();
    let mut chars = text.chars();
    loop {
        let c = chars.next()?;
        let escaped = if c == '\\' { chars.next() } else { None };
        if escaped == Some('u') {
            let hex: String = chars.by_ref().take(4).collect();
            units.push(u16::from_str_radix(&hex, 16).ok()?);
            continue;
        }
        out.push_str(&String::from_utf16_lossy(&units));
        units.clear();
        match (c, escaped) {
            ('"', _) => return Some(out),
            (_, Some('n')) => out.push('\n'),
            (_, Some('r')) => out.push('\r'),
            (_, Some('t')) => out.push('\t'),
            (_, Some('b')) => out.push('\u{8}'),
            (_, Some('f')) => out.push('\u{c}'),
            (_, Some(c)) => out.push(c),
            (c, None) => out.push(c),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_events() {
        let events = r#"{"protocolVersion":"0.1.1","type":"start","time":0}
{"test":{"id":1,"name":"loading test\\a_test.dart","suiteID":0},"type":"testStart","time":1}
{"testID":1,"result":"success","skipped":false,"hidden":true,"type":"testDone","time":2}
{"test":{"id":3,"name":"says \"hi\" \ud83c\udf10","suiteID":0},"type":"testStart","time":3}
{"testID":3,"result":"success","skipped":false,"hidden":false,"type":"testDone","time":4}
{"test":{"id":4,"name":"bad","suiteID":0},"type":"testStart","time":3}
{"testID":4,"error":"one\ntwo","stackTrace":"","isFailure":false,"type":"error","time":4}
{"testID":4,"result":"error","skipped":false,"hidden":false,"type":"testDone","time":4}
"#;
        assert_eq!(results(events), None, "the run didn't end");
        let ended = format!("{events}{{\"success\":false,\"type\":\"done\",\"time\":9}}\n");
        assert_eq!(
            results(&ended),
            Some(vec![
                ("says \"hi\" \u{1F310}".to_string(), None),
                ("bad".to_string(), Some("one\ntwo".to_string())),
            ])
        );
    }

    #[test]
    fn reads_package_entries() {
        let config = r#"{ "configVersion": 2, "packages": [
            { "name": "test", "rootUri": "file:///C:/a%20b/test" },
            { "name": "temper_deps", "rootUri": "../" } ], "generator": "pub" }"#;
        assert_eq!(
            entries(config),
            [r#""name": "test", "rootUri": "file:///C:/a%20b/test""#]
        );
        assert_eq!(unescaped("C:/a%20b/%C3%A9"), "C:/a b/é");
    }
}
