# Linux packaging

Run from the repository root on x86-64. The reference build uses Lux 2, GCC 14, CMake, Ninja, OpenGL development files, curl, 7z, dpkg-deb, desktop-file-utils, squashfs-tools and Flatpak. Install Quicksand, Cantarell and the XCB utility packages listed in package.sh. On Lux you can use the local SDK for CMake, Ninja and OpenGL headers by sourcing env.sh first.

```bash
bash packaging/prepare.sh
qt="$PWD/build/tools/qt"
export LD_LIBRARY_PATH="$qt/lib:$qt${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QML_IMPORT_PATH="$qt/qml" QML2_IMPORT_PATH="$qt/qml" QT_PLUGIN_PATH="$qt/plugins"
cmake -S . -B build/portable -G Ninja -DCMAKE_BUILD_TYPE=Release -DQt6_DIR="$qt/lib/cmake/Qt6"
cmake --build build/portable -j4
ctest --test-dir build/portable --output-on-failure
bash packaging/package.sh
(cd build/dist && sha256sum -c SHA256SUMS)
```

The Qt 6.8.3 archives are extracted into build/tools/qt. The AppImage runtime comes from the continuous channel. If its checksum changes, review the upstream revision and update both the manifest and the package check before rebuilding. The Flatpak bundle uses org.freedesktop.Platform 25.08. Publishing to Flathub or GitHub Releases is a separate step.

## Snap Store package

Run `bash packaging/snap/build.sh` after building the AppImage. The script checks the input hashes, stages three X11 libraries from Ubuntu 22.04, validates the metadata and packs a strictly confined amd64 snap under `build/store/`. It requires the snap CLI, curl and dpkg-deb. The desktop libraries come from the gnome-42-2204 content provider on core22.

The build script does not sign in, register a name, or publish a revision.
