#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
destination="${1:-$PWD/build/NexTap 离线模拟手柄.app}"
if [[ -e "$destination" || -L "$destination" ]]; then
    echo "目标已存在。请指定新的 .app 输出路径。"
    exit 1
fi
mkdir -p "${destination:h}"
tmp="$(mktemp -d "${destination:h}/.pad.XXXXXX")"
bundle="$tmp/NexTap 离线模拟手柄.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
cp Info.plist "$bundle/Contents/"
/usr/bin/swiftc -swift-version 5 -parse-as-library -target arm64-apple-macos14.0 Sources/*.swift -o "$bundle/Contents/MacOS/Handpad"
/usr/bin/codesign --force --sign - "$bundle"
/usr/bin/codesign --verify --strict "$bundle"
mv "$bundle" "$destination"
rmdir "$tmp"
echo "已生成 $destination"
