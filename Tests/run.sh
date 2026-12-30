#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -f "$out/recovery"; rmdir "$out"' EXIT
xcrun swiftc -module-cache-path "${TMPDIR:-/tmp}/aifx-modules" Shared/*/*.swift "AI Companion/ViewModels/ConversationViewModel.swift" Tests/Recovery.swift -o "$out/recovery"
"$out/recovery"
