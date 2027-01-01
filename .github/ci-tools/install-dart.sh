#!/usr/bin/env bash
# Installs Dart's SDK, at VERSION, into $RUNNER_TEMP/dart-sdk, and puts it
# on the job's PATH, for the toolchains action. Its download is checked
# against the SHA-256 recorded here for the platform; to move to another
# version, change VERSION and take each from the `.sha256sum` beside its
# zip (docs/contributing/ci.md).
set -euo pipefail

VERSION=3.13.7
case "$RUNNER_OS-$RUNNER_ARCH" in
  Linux-X64)
    platform=linux-x64
    sha256=eb99aed266efbcb615c6ae21c12f52cfe935b9f208bccc5fea7f64c21e867229 ;;
  Linux-ARM64)
    platform=linux-arm64
    sha256=887cbb763bc4a1d6f3d7c34a6ea08f0f05211807abf98c06d6e4263907ccac1a ;;
  macOS-ARM64)
    platform=macos-arm64
    sha256=9f972ee1e1139cb4f845f35c7c77bef269dd2ec727b239fb17a2ebcb66d0fb2f ;;
  Windows-X64)
    platform=windows-x64
    sha256=3b31d9f90b27861f29842d378f39f98ce9e60910042334f950ef5702f174fb81 ;;
  Windows-ARM64)
    platform=windows-arm64
    sha256=02d1dcf26438dfd65be6cc3075c3b7f23fdef84d2601b488e59aa8aa8cd742b5 ;;
  *)
    echo "install-dart.sh: no SDK recorded for $RUNNER_OS-$RUNNER_ARCH" >&2
    exit 1 ;;
esac

cd "$RUNNER_TEMP"
url="https://storage.googleapis.com/dart-archive/channels/stable/release/$VERSION/sdk/dartsdk-$platform-release.zip"
curl --fail --silent --show-error --location --retry 5 --output dart-sdk.zip "$url"
# macOS has `shasum` alone.
if command -v sha256sum >/dev/null; then sum="sha256sum"; else sum="shasum -a 256"; fi
echo "$sha256  dart-sdk.zip" | $sum --check
rm -rf dart-sdk
unzip -q dart-sdk.zip
rm dart-sdk.zip
bin="$RUNNER_TEMP/dart-sdk/bin"
if command -v cygpath >/dev/null; then bin="$(cygpath -w "$bin")"; fi
echo "$bin" >> "$GITHUB_PATH"
"$RUNNER_TEMP/dart-sdk/bin/dart" --disable-analytics >/dev/null
"$RUNNER_TEMP/dart-sdk/bin/dart" --version
