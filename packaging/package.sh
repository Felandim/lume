#!/bin/bash
# Linux x86-64. Use an official Qt SDK, not a distro build linked to host ICU.
set -euo pipefail
cd "$(dirname "$0")/.."
test "$(uname -m)" = x86_64
tools="$PWD/build/tools"
qt=${QT_ROOT:-"$tools/qt"}
out="$PWD/build/dist"
mkdir -p "$out"
stage=$(mktemp -d "$PWD/build/stage.XXXXXX")
app="$stage/Lume.AppDir"
root="$app/usr"
id=io.lume.Timer
version=1.0.0
echo "617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  $tools/runtime" | sha256sum -c -
cmake --install build/portable --prefix "$root"
mkdir -p "$root"/{lib,plugins/platforms,qml,share/lume/fonts,share/applications}
cp assets/$id.desktop "$root/share/applications/"
cp assets/$id.{desktop,png} "$app/"
ln -s "$id.png" "$app/.DirIcon"
install -m755 packaging/AppRun "$app/"
printf '[Paths]\nPrefix=..\n' > "$root/bin/qt.conf"
cp /usr/share/fonts/truetype/quicksand/Quicksand-{Regular,Medium,Bold}.ttf /usr/share/fonts/opentype/cantarell/Cantarell-VF.otf "$root/share/lume/fonts/"
for mod in Core Gui DBus Network OpenGL XcbQpa WaylandClient WaylandEglClientHwIntegration WlShellIntegration Svg Qml{,Core,Meta,Models,WorkerScript,Network} Quick{,Templates2,Shapes,Effects,Layouts,Controls2,Controls2Basic,Controls2BasicStyleImpl,Controls2Impl}; do
    cp -L "$qt/lib/libQt6$mod.so.6" "$root/lib/"
done
for mod in data i18n uc; do
    cp -L "$qt/libicu$mod.so.73" "$root/lib/"
done
cp "$qt"/plugins/platforms/libq{wayland-egl,wayland-generic,xcb,offscreen}.so "$root/plugins/platforms/"
cp -r "$qt"/plugins/{wayland-*,xcbglintegrations} "$root/plugins/"
for dir in QtQml QtQml/{Models,WorkerScript} QtQuick QtQuick/{Window,Effects,Layouts,Shapes,Templates,Controls,Controls/impl,Controls/Basic,Controls/Basic/impl}; do
    mkdir -p "$root/qml/$dir"
    find "$qt/qml/$dir" -maxdepth 1 -type f ! -name '*.qmltypes' -exec cp -t "$root/qml/$dir" {} +
done
doc="$root/share/doc/lume"
mkdir -p "$doc"
cp LICENSE "$tools"/{ICU,runtime}-LICENSE /usr/share/common-licenses/{GPL-3,LGPL-3} "$doc/"
cat > "$doc/NOTICE" <<'NOTICE'
Lume is MIT licensed. The bundled Qt shared libraries and QML modules
are unmodified Qt 6.8.3 components, dynamically linked under LGPLv3.
Copyright The Qt Company Ltd. and contributors. The corresponding source
archives for qtbase, qtdeclarative, qtsvg and qtwayland are available at
https://download.qt.io/archive/qt/6.8/6.8.3/submodules/
To replace a library, extract the AppImage with --appimage-extract,
replace the matching library under usr/lib and run AppRun.
NOTICE
for pkg in fonts-cantarell fonts-quicksand libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-render-util0 libxcb-util1 libxkbcommon-x11-0 libxcb-cursor0; do
    path=/usr/share/doc/$pkg/copyright
    if [[ $pkg = libxcb-cursor0 ]]; then path="$tools/cursor$path"; fi
    cp -L "$path" "$doc/$pkg-copyright"
done
sys=/usr/lib/x86_64-linux-gnu
cp -L "$sys"/libxcb-{icccm.so.4,image.so.0,keysyms.so.1,render-util.so.0,util.so.1} "$sys/libxkbcommon-x11.so.0" "$root/lib/"
cursor="$tools/cursor$sys/libxcb-cursor.so.0"
cp -L "$cursor" "$root/lib/"
export LD_LIBRARY_PATH="$root/lib"
find "$root" -type f \( -name '*.so*' -o -name lume \) -exec ldd {} \; > "$stage/libs.log"
if grep 'not found' "$stage/libs.log"; then exit 1; fi
unset LD_LIBRARY_PATH
desktop-file-validate "$app/$id.desktop"
image="$out/Lume-x86_64.AppImage"
mksquashfs "$app" "$stage/root.sqfs" -noappend -all-root -comp zstd -b 1M -no-progress -quiet
cat "$tools/runtime" "$stage/root.sqfs" > "$image"
chmod 755 "$image"

deb="$stage/debian"
mkdir -p "$deb"/{DEBIAN,opt/lume,usr/bin,usr/share}
cp -al "$root" "$deb/opt/lume/usr"
cp "$app/AppRun" "$deb/opt/lume/"
cp -r "$root/share"/{icons,applications,doc} "$deb/usr/share/"
ln -s /opt/lume/AppRun "$deb/usr/bin/lume"
cat > "$deb/DEBIAN/control" <<CONTROL
Package: lume
Version: $version
Architecture: amd64
Maintainer: Felipe Landim <62677718+Felandim@users.noreply.github.com>
Section: utils
Priority: optional
Installed-Size: $(du -sk "$deb" | cut -f1)
Depends: libc6 (>= 2.34), libstdc++6, libgl1, libopengl0, libatomic1, libgssapi-krb5-2, libxcb-glx0, libegl1, libfontconfig1, libx11-xcb1, libxcb1, libxcb-render0, libxcb-shm0, libxcb-shape0, libxcb-randr0, libxcb-sync1, libxcb-xfixes0, libxcb-xkb1, libxkbcommon0, libdbus-1-3, libwayland-client0, libwayland-cursor0, libwayland-egl1, libglib2.0-0 | libglib2.0-0t64, zlib1g
Recommends: pipewire-bin | pulseaudio-utils, sound-theme-freedesktop
Homepage: https://github.com/Felandim/lume
Description: Minimalist countdown timer for Linux
 Desktop timer with custom presets, full screen and desktop alerts.
CONTROL
dpkg-deb --root-owner-group -Zxz -z4 --build "$deb" "$out/lume_${version}_amd64.deb"

fp="$stage/flatpak"
mkdir -p "$fp/files/bin" "$fp/files/share"
mkdir -p "$fp/files/usr/lib"
cp -al "$root"/{bin,plugins,qml,share} "$fp/files/usr/"
# Use the matching XCB and XKB components from the Flatpak runtime.
cp -al "$root"/lib/lib{Qt6,icu}* "$fp/files/usr/lib/"
# The Freedesktop runtime omits Kerberos, required by this Qt Network build.
cp -L "$sys"/lib{gssapi_krb5.so.2,krb5.so.3,k5crypto.so.3,krb5support.so.0,keyutils.so.1} "$fp/files/usr/lib/"
for pkg in libgssapi-krb5-2 libkrb5-3 libk5crypto3 libkrb5support0 libkeyutils1; do
    cp -L "/usr/share/doc/$pkg/copyright" "$fp/files/usr/share/doc/lume/$pkg-copyright"
done
cp "$app/AppRun" "$fp/files/"
ln -s ../AppRun "$fp/files/bin/lume"
cp -r "$root/share"/{icons,applications} "$fp/files/share/"
cat > "$fp/metadata" <<META
[Application]
name=$id
runtime=org.freedesktop.Platform/x86_64/25.08
sdk=org.freedesktop.Sdk/x86_64/25.08
command=lume

[Context]
shared=ipc;
sockets=wayland;fallback-x11;
devices=dri;

[Session Bus Policy]
org.freedesktop.Notifications=talk
META
if [[ -x "$tools/fp/usr/bin/flatpak" ]]; then
    export PATH="$tools/fp/usr/bin:$PATH" LD_LIBRARY_PATH="$tools/fp/usr/lib/x86_64-linux-gnu"
    export FLATPAK_VALIDATE_ICON="$tools/fp/usr/libexec/flatpak-validate-icon"
fi
flatpak build-finish "$fp"
flatpak build-export --no-update-summary "$stage/repo" "$fp" stable
flatpak build-bundle --runtime-repo=https://flathub.org/repo/flathub.flatpakrepo "$stage/repo" "$out/Lume-x86_64.flatpak" "$id" stable
cd "$out"
sha256sum Lume-x86_64.{AppImage,flatpak} lume_${version}_amd64.deb > SHA256SUMS
