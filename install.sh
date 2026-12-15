#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source env.sh
base="$HOME/.local"
dest="$base/lib/lume"
mkdir -p "$base/bin" "$base/share/applications" "$dest/lib"
cmake --install build --prefix "$dest"
install -Dm644 assets/io.lume.Timer.png "$base/share/icons/hicolor/512x512/apps/io.lume.Timer.png"
cp -a "$lib/qt6/plugins" "$lib/qt6/qml" "$dest/"
find "$lib" -maxdepth 1 -type f -name '*.so.*' -exec cp -p -t "$dest/lib" {} +
find "$lib" -maxdepth 1 -type l -name '*.so.*' -exec cp -P -t "$dest/lib" {} +
cat > "$base/bin/lume" <<'LAUNCH'
#!/bin/bash
root="$HOME/.local/lib/lume"
export LD_LIBRARY_PATH="$root/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$root/plugins"
export QML_IMPORT_PATH="$root/qml"
export QML2_IMPORT_PATH="$root/qml"
exec "$root/bin/lume" "$@"
LAUNCH
chmod +x "$base/bin/lume"
entry="$base/share/applications/io.lume.Timer.desktop"
sed "s|^Exec=.*|Exec=\"$base/bin/lume\"|" assets/io.lume.Timer.desktop > "$entry"
desktop-file-validate "$entry"
update-desktop-database "$base/share/applications"
