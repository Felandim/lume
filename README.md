# Lume

**English** · [Português](README.pt-BR.md)

A minimalist countdown timer for Linux, built with C++17 and Qt Quick. Pick a preset, save your own intervals, or go full screen to see the time from across the room.

## Install on Linux

On an x86-64 Linux desktop with Snap, install with one command.

```bash
sudo snap install lume-timer
```

Open **Lume** from the applications menu or run `lume-timer` in a terminal. [View on the Snap Store](https://snapcraft.io/lume-timer)

### Other installation options

**[Download for Lux, Ubuntu, Mint or Debian](https://github.com/Felandim/lume/releases/latest/download/lume.deb)** · [Flatpak](https://github.com/Felandim/lume/releases/latest/download/Lume-x86_64.flatpak) · [AppImage](https://github.com/Felandim/lume/releases/latest/download/Lume-x86_64.AppImage)

For 64-bit Intel or AMD computers. Open the `.deb`, click **Install**, then find **Lume** in your applications menu. The interface is in Brazilian Portuguese.

On Lux, Ubuntu, Mint or Debian, you can also install from the terminal.

```bash
curl -fLO https://github.com/Felandim/lume/releases/latest/download/lume.deb && sudo apt install ./lume.deb
```

<details>
<summary>Opening a Flatpak or AppImage</summary>

- **Flatpak** — open the file in your software center and install the Freedesktop runtime if prompted.
- **AppImage** — allow execution in **Properties → Permissions**, then double-click. Without FUSE, run `./Lume-x86_64.AppImage --appimage-extract-and-run` from the download folder.

</details>

<p align="center">
  <img src="docs/window.png" width="36%" alt="Setting a 25-minute timer">
  <img src="docs/lume.gif" width="36%" alt="Five-second countdown in Lume">
</p>

## Using Lume

Click a number to type a value, use the arrows, or scroll over the digits. Choose **+ Salvar tempo atual** to save an interval alongside the six built-in presets. Custom times are stored in `~/.config/Lume/Timer.ini` by default.

| Shortcut | Action |
| --- | --- |
| Space | Start, pause or resume |
| Ctrl + R | Reset to the selected duration |
| Ctrl + T | Toggle always on top |
| F11 / Esc | Toggle full screen / restore |
| Ctrl + Q | Quit and cancel the timer |

![Lume maximized on Linux](docs/maximized.png)

Minimizing keeps the countdown active. Lume uses Linux’s monotonic `CLOCK_BOOTTIME` clock, including time spent asleep. If the timer expires during sleep, the alert fires after resume. Always-on-top support depends on the window manager, particularly on Wayland.

<details>
<summary>For developers · Build from source</summary>

Tested on Lux 2 x86-64 with GNOME on X11 and Wayland. The interface is in Brazilian Portuguese.

Use a C++17 compiler, CMake 3.21+, Ninja and Qt 6.8+ with Quick, Controls, Shapes, Effects, DBus and Test. Install the Qt platform plugin for your session. Lume uses the freedesktop sound theme with `pw-play` or `paplay`, falling back to the notification service. Desktop notifications require a session D-Bus notification service. The interface uses Quicksand and Cantarell.

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
ctest --test-dir build --output-on-failure
./build/lume
```

### Optional local SDK on Lux 2 x86-64

On a fresh Lux setup with G++, APT, Python 3 and curl, run `python3 bootstrap.py` and `source env.sh` before configuring CMake. This extracts packages into `.sdk/` without a system-wide installation. After building with that SDK, run `bash install.sh` to install the launcher and runtime under `~/.local`.

</details>

## License

[MIT](LICENSE). Dependencies retain their respective licenses.
