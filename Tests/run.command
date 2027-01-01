#!/bin/zsh
set -euo pipefail
cd "${0:A:h}/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/motion" "$tmp/lab" "$tmp/panel"; rmdir "$tmp"' EXIT
flags=(-swift-version 5 -target arm64-apple-macos14.0 -parse-as-library)
swiftc "${flags[@]}" Sources/Motion.swift Tests/MotionTest.swift -o "$tmp/motion"
"$tmp/motion"
swiftc "${flags[@]}" Sources/Lab.swift Tests/LabTest.swift -o "$tmp/lab"
"$tmp/lab"
swiftc "${flags[@]}" Sources/{Motion,Stage,Dial,Panel,Lab}.swift Tests/PanelTest.swift -o "$tmp/panel"
"$tmp/panel"
