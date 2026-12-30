#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -f "$out/recovery"; rmdir "$out"' EXIT
xcrun swiftc -module-cache-path "${TMPDIR:-/tmp}/aifx-modules" Shared/*/*.swift "AI Companion/ViewModels/ConversationViewModel.swift" "AI Companion/views/MarkdownReply.swift" Tests/Markdown.swift Tests/Recovery.swift -o "$out/recovery"
"$out/recovery"
for phase in clear delete recover; do
    "$out/recovery" "$phase" "$out"
done
rmdir "$out/Sessions"
echo "Cross-process clear, delete and recovery passed"
