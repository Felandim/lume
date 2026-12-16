#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
store="$PWD/build/store"
mkdir -p "$store"
stage=$(mktemp -d "$store/lume.XXXXXX")
chmod 755 "$stage"
src="$PWD/packaging/snap"
jammy="$store/jammy/usr"
mkdir -p "$store/jammy"
while read -r sum path; do
    deb="$store/jammy/${path##*/}"
    if [[ ! -f "$deb" ]]; then
        curl --fail --location --retry 3 "https://archive.ubuntu.com/ubuntu/$path" -o "$deb"
    fi
    echo "$sum  $deb" | sha256sum -c -
    dpkg-deb -x "$deb" "$store/jammy"
done < "$src/inputs.sha256"
image="$PWD/build/dist/Lume-x86_64.AppImage"
(cd build/dist && sha256sum -c SHA256SUMS)
(cd "$stage" && "$image" --appimage-extract > /dev/null)
mv "$stage/squashfs-root/usr" "$stage/usr"
mv "$stage/squashfs-root" "$store/extracted-$(basename "$stage")"
mkdir -p "$stage"/{etc/fonts,meta/gui,gnome-platform}
cp "$src/snap.yaml" "$stage/meta/"
cp "$src/fonts.conf" "$stage/etc/fonts/"
install -m755 "$src/launch" "$stage/launch"
cp assets/io.lume.Timer.png "$stage/meta/gui/icon.png"
name=$(awk '/^name:/ { print $2 }' "$stage/meta/snap.yaml")
sed -e 's@^Icon=.*@Icon=${SNAP}/meta/gui/icon.png@' -e "s/^Exec=.*/Exec=$name/" \
    assets/io.lume.Timer.desktop > "$stage/meta/gui/$name.desktop"
cp -L "$jammy/lib/x86_64-linux-gnu"/lib{xkbcommon-x11.so.0,xcb-shape.so.0,xcb-xkb.so.1} "$stage/usr/lib/"
for pkg in libxkbcommon-x11-0 libxcb-shape0 libxcb-xkb1; do
    cp -L "$jammy/share/doc/$pkg/copyright" "$stage/usr/share/doc/lume/$pkg-copyright"
done
# AppImage extraction creates private directories. Snap mounts them as root.
find "$stage" -type d -exec chmod 755 {} +
find "$stage" -type f -exec chmod a+r,go-w {} +
if [[ -n "$(find "$stage" -type d ! -perm -005 -print -quit)" ]] ||
   [[ -n "$(find "$stage" -type f ! -perm -004 -print -quit)" ]] ||
   [[ ! -x "$stage/usr/bin/lume" ]]; then
    echo "Inaccessible files in the Snap payload" >&2
    exit 1
fi
snap pack --check-skeleton "$stage"
snap pack "$stage" "$store"
