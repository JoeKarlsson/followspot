#!/usr/bin/env bash
# Run the Swift checks (macos/Tests/Checks.swift) against the app's non-UI
# sources. Plain swiftc, no test framework: Swift Testing and XCTest need
# Xcode, and this has to work with just the Command Line Tools.
#
#   macos/test.sh
set -euo pipefail

cd "$(dirname "$0")"
FILES=()
for name in AppSettings Models Paths Scripts Server Staging Updates; do
  FILES+=("Sources/Followspot/$name.swift")
done
# Built outside .build (SwiftPM's), because the checks stage a page and a
# stand-in whisper-server next to the binary, and run with a throwaway home so
# they use their own Application Support, not the installed app's.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/home"
swiftc -swift-version 5 -parse-as-library -target arm64-apple-macos14.0 "${FILES[@]}" Tests/Checks.swift \
  -o "$work/checks"
CFFIXED_USER_HOME="$work/home" "$work/checks"
