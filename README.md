# Fourfold for Debian/Linux

This is the Linux-only build of Fourfold, separated from the Android APK
project. It targets Debian 12 (Bookworm) or newer on x86_64, and is designed
for portrait touchscreens. Keyboard input is disabled; touch and pointer
controls are used instead.

## Run the packaged game

To download, extract, and launch the game from Konsole:

```sh
mkdir -p ~/Games/Fourfold
cd ~/Games/Fourfold
curl -fL -o Fourfold-Debian-Linux.zip "https://github.com/8ball8b/fourfold-linux/raw/refs/heads/main/dist/Fourfold-Debian-Linux.zip"
mkdir -p Fourfold-Debian-Linux
unzip -o Fourfold-Debian-Linux.zip -d Fourfold-Debian-Linux
cd Fourfold-Debian-Linux
chmod +x Fourfold-Linux.x86_64
./Fourfold-Linux.x86_64 --main-pack Fourfold.pck
```

If you downloaded the archive manually, extract it, open Konsole in the
extracted folder, and run:

```sh
chmod +x Fourfold-Linux.x86_64
./Fourfold-Linux.x86_64 --main-pack Fourfold.pck
```

The package contains the Godot 4.4.1 Linux runtime and the game data pack.
It does not require the Android SDK or Android file-picker plugin. The bundled
demo song and chart work offline. Linux uses Godot's built-in file dialog for
custom audio and JSON charts.

The game accepts multitouch lane presses directly. Touchscreen taps also drive
the menu's sliders, buttons, and file dialogs. A mouse/pointer can be used as a
desktop fallback; keyboard input is intentionally consumed throughout the
game.

## Create and edit charts

Choose **LEVEL MAKER / EDIT CHART** after selecting a song. Use the timeline
seek bar and preview controls, select Tap, Hold, or Erase, then tap a lane and
time to place or remove notes. Placements snap to half-beats at the selected
BPM. Hold length is adjustable. Undo chart edits, test-play the chart, and
save it as JSON using the Linux file dialog. Import the JSON chart later from
the main menu.

## Seeded random charts

The chart generator randomizes lane patterns, occasional offbeat notes, and
hold-note placements. Seed `0` creates a fresh pattern each time you press
Play; entering a positive seed replays that exact pattern. The seed is shown
during play and on the results screen. The generator follows the chosen BPM
but does not analyze the audio.

## Debian runtime

Use a Debian 12+ x86_64 desktop with a working OpenGL driver and X11 or
XWayland. Most desktop installations already include the runtime libraries.
If the game reports missing libraries, install the Debian X11/audio runtime
packages:

```sh
sudo apt update
sudo apt install libx11-6 libxcursor1 libxinerama1 libxrandr2 libxi6 libasound2
```

Debian releases that use the time64 ALSA package may provide `libasound2t64`
instead of `libasound2`.

## Build from source

1. Install Godot 4.4.1.
2. Open `project.godot`.
3. Use **Project > Export**, choose **Linux/X11**, and export the project pack
   to `dist/Fourfold.pck`.
4. Put the pack beside the official Godot 4.4.1 Linux x86_64 runtime, named
   `Fourfold-Linux.x86_64`. Run `chmod +x Fourfold-Linux.x86_64` and launch it
   with `./Fourfold-Linux.x86_64 --main-pack Fourfold.pck`.

The project intentionally has no Android preset or native Android plugin.

Run the chart-generation test with:

```sh
godot --headless --path . --script res://tests/test_chart_generation.gd
```
