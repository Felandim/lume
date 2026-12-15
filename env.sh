# Source from Bash for a project-local Qt SDK.
sdk="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.sdk/usr"
lib="$sdk/lib/x86_64-linux-gnu"
export PATH="$sdk/bin:$sdk/lib/qt6/bin:$PATH"
export LD_LIBRARY_PATH="$lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export CMAKE_PREFIX_PATH="$sdk"
export QT_PLUGIN_PATH="$lib/qt6/plugins"
export QML_IMPORT_PATH="$lib/qt6/qml"
export QML2_IMPORT_PATH="$QML_IMPORT_PATH"
