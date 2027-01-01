//! This crate's runtime, `runtime/temper-core`, built in, for
//! `temper.out` beside generated libraries. A test in `temper-driver`
//! checks that [`FILES`] lists every file of it but its dotfiles and its
//! own checks. [`VERSION`] says where its files name its version, which
//! `temper build` fills in; the sources say `0.0.0`, so the runtime still
//! builds and tests where it is.

use temper_tmpl::version::{RuntimeVersion, Spelling, Unpublished, VersionSpot};

macro_rules! files {
    ($($path:literal),* $(,)?) => {
        &[$(($path, include_str!(concat!("../runtime/temper-core/", $path)))),*]
    };
}

/// Each file, by path from the runtime's directory, with its text.
pub const FILES: &[(&str, &str)] = files![
    "lib/src/async.dart",
    "lib/src/bit_vector.dart",
    "lib/src/bytes.dart",
    "lib/src/collections.dart",
    "lib/src/console.dart",
    "lib/src/errors.dart",
    "lib/src/generators.dart",
    "lib/src/net.dart",
    "lib/src/net_io.dart",
    "lib/src/net_web.dart",
    "lib/src/numbers.dart",
    "lib/src/platform_io.dart",
    "lib/src/platform_web.dart",
    "lib/src/program.dart",
    "lib/src/strings.dart",
    "lib/temper_core.dart",
    "pubspec.yaml",
];

/// Where the runtime names its version, which `temper build` fills with
/// the build's, in SemVer's spelling.
///
/// Until a release, `publish_to: none`, which pub won't publish.
pub const VERSION: RuntimeVersion = RuntimeVersion {
    spots: &[VersionSpot {
        path: "pubspec.yaml",
        text: "version: 0.0.0",
        spelling: Spelling::SemVer,
        rename: None,
    }],
    unpublished: &[Unpublished {
        path: "pubspec.yaml",
        text: "# temper build drops this and the next line only for a release.\npublish_to: none\n",
    }],
};
