#!/bin/bash
# Fetch pinned distribution inputs. No system packages or repositories are changed.
set -euo pipefail
cd "$(dirname "$0")/.."
manifest="$PWD/packaging/inputs.sha256"
mkdir -p build/tools/cursor
cd build/tools
base=https://download.qt.io/online/qtsdkrepository/linux_x64/desktop/qt6_683/qt6_683/qt.qt6.683.linux_gcc_64/6.8.3-0-202503201345
while read -r sum name; do
    case "$name" in
        *.7z) url="$base$name" ;;
        ICU-LICENSE) url=https://raw.githubusercontent.com/unicode-org/icu/release-73-2/icu4c/LICENSE ;;
        runtime-LICENSE) url=https://raw.githubusercontent.com/AppImage/type2-runtime/main/LICENSE ;;
        cursor/cursor.deb) url=https://deb.debian.org/debian/pool/main/x/xcb-util-cursor/libxcb-cursor0_0.1.4-1_amd64.deb ;;
        runtime) url=https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 ;;
        *) exit 1 ;;
    esac
    if [[ ! -f "$name" ]]; then curl --fail --location --retry 3 "$url" -o "$name"; fi
    echo "$sum  $name" | sha256sum -c -
done < "$manifest"
for archive in *.7z; do 7z x -y -oqt "$archive" > /dev/null; done
dpkg-deb -x cursor/cursor.deb cursor
