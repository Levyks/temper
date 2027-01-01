//! RFC 663's `Bytes` benchmarks in Dart: `benchmarks/bytes/bytes.temper.md`
//! translated, beside `benchmarks/bytes/bench.dart`, which times it against
//! hand-written Dart doing the same work and prints the raw numbers,
//! compiled ahead of time, as an app is for release.
//! Ignored, since timings take a while and say nothing pass or fail:
//! `cargo test -p temper-be-dart --test bench -- --ignored --nocapture`.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::{env, fs};
use temper_be_dart::{DART, runtime, tools, translate};
use temper_be_testkit as kit;

/// A generated package's name, by its `pubspec.yaml`.
fn package_in(dir: &Path) -> String {
    let text = fs::read_to_string(dir.join("pubspec.yaml")).unwrap();
    let first = text.lines().next().unwrap_or_default();
    first.trim_start_matches("name: ").to_string()
}

#[test]
#[ignore]
fn bytes_benchmarks() {
    kit::with_stack(|| {
        let Some(dart) = kit::tool("DART", "dart") else {
            kit::missing("no Dart (on PATH, or named by DART)");
            return;
        };
        let benchmarks = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../benchmarks/bytes");
        let case = kit::bench_case(&benchmarks);
        let out = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("bench-dart");
        kit::write_files(&out.join("temper-core"), runtime::FILES.iter().copied());
        for program in [kit::std_program(), kit::program_for(&case, &DART.rules)] {
            let files = translate(&program, &DART).unwrap();
            kit::write_files(
                &out,
                files.iter().map(|f| (f.path.as_str(), f.text.as_str())),
            );
        }
        let own: Vec<(String, String)> = ["temper-core", "std", &case.library]
            .iter()
            .map(|l| (package_in(&out.join(l)), format!("../{l}/")))
            .collect();
        tools::configure(&out, &[], &own).unwrap();
        fs::copy(benchmarks.join("bench.dart"), out.join("bench.dart")).unwrap();
        let exe = out.join("bench.exe");
        let compiled = Command::new(dart)
            .args(["compile", "exe", "-o"])
            .args([&exe, &out.join("bench.dart")])
            .output()
            .unwrap();
        let said = kit::printed(&compiled.stderr) + &kit::printed(&compiled.stdout);
        assert!(compiled.status.success(), "{said}");
        let run = Command::new(exe).output().unwrap();
        print!("{}", kit::printed(&run.stdout));
        assert!(run.status.success(), "{}", kit::printed(&run.stderr));
    });
}
