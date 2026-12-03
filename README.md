# Fourfold for Debian/Linux

This is the Linux-only build of Fourfold, separated from the Android APK
project. It targets Debian 12 (Bookworm) or newer on x86_64, and is designed
for portrait touchscreens. Keyboard input is disabled; touch and pointer
controls are used instead.

## Install and run the latest release

The amd64 package installs Fourfold under `/opt/fourfold` and adds a
**Fourfold** entry to the desktop applications menu. These commands download
the Debian package from the latest GitHub release and install or upgrade it:

```sh
mkdir -p ~/Downloads
cd ~/Downloads
curl -fL -o fourfold_1.1.2_amd64.deb "https://github.com/8ball8b/fourfold-linux/releases/latest/download/fourfold_1.1.2_amd64.deb"
sudo apt install ./fourfold_1.1.2_amd64.deb
fourfold
```

The `fourfold` command launches the installed version, replacing the older
standalone ZIP instructions that could keep running an outdated copy. To remove
the package, run `sudo apt remove fourfold`. To rebuild it from source, install
Godot 4.4.1, `unzip`, and `dpkg-deb`, then run `sh packaging/build-deb.sh`.

The package includes the Godot 4.4.1 Linux runtime and game data. It does not
require the Android SDK or Android file-picker plugin. The bundled demo song
and chart work offline. Linux uses Godot's built-in file dialog for custom
audio and JSON charts.

The game accepts multitouch lane presses directly. Touchscreen taps also drive
the menu's sliders, buttons, and file dialogs. A mouse/pointer can be used as a
desktop fallback; keyboard input is intentionally consumed throughout the
game.

## Visual theme

Fourfold uses a deep-purple and near-black palette with lavender note blocks,
subtle four-lane artwork, and a matching app icon. The main menu uses distinct
play, settings, and chart actions with a slowly drifting ambient glow. The
shared UI theme styles buttons, panels, sliders, and text inputs across the
menu and level maker; gameplay and results use the same palette.

The **COMMUNITY / CUSTOM CHARTS** page supports Supabase-backed chart browsing,
account creation, chart submissions, and downloads. Until a Supabase project is
configured, the page remains offline and explains that setup is required.

## Community charts (Supabase)

The Android and Linux clients can use the same Supabase project. Community
uploads contain chart JSON only; players provide the matching music on their
own devices. Downloads are saved under the game's `user://community_downloads`
folder and selected as the active chart.

1. Create a Supabase project and run [`supabase/community_schema.sql`](./supabase/community_schema.sql)
   in its SQL Editor. This creates a private chart bucket, row-level security
   policies, a 2 MB per-chart limit, a 20-file per-account limit, and a
   five-submissions-per-24-hours limit.
2. Enable email sign-up in Supabase Auth. Email confirmation can remain enabled;
   players verify their address and then sign in inside Fourfold.
3. In both project copies, set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` in
   [`scripts/community_config.gd`](./scripts/community_config.gd). Use the
   project URL and **publishable** key (the key starts with
   `sb_publishable_`). Never put a Supabase secret or `service_role` key in the
   game.
4. Rebuild the clients. Browsing published charts works without sign-in;
   submitting a chart requires an account. Submissions are private and marked
   pending until approved by a moderator.
5. Review submissions and their JSON in the Supabase dashboard. To publish an
   approved row, run this in the SQL Editor using its UUID:

   ```sql
   update public.community_levels
   set status = 'published'
   where id = 'LEVEL_UUID' and status = 'pending';
   ```

   The game never exposes moderation privileges.

The client validates chart JSON before upload and after download, and stores
session tokens only in memory. Users sign in again after restarting the game.
The list is capped at the 50 newest published charts and search filters that
list locally.

## Create and edit charts

Choose **LEVEL MAKER / EDIT CHART** after selecting a song. Use the timeline
seek bar and preview controls, select Tap, Hold, or Erase, then tap a lane and
time to place or remove notes. Placements snap to half-beats at the selected
BPM. Hold length is adjustable. Undo chart edits, test-play the chart, and
save it as JSON using the Linux file dialog. Import the JSON chart later from
the main menu.

## Seeded random charts

The chart generator randomizes lane patterns, occasional offbeat notes, and
hold-note placements. Generated holds vary from 0.75 to 2 beats in quarter-beat
steps. Seed `0` creates a fresh pattern each time you press Play; entering a
positive seed replays that exact pattern. The seed is shown during play and on
the results screen. The generator follows the chosen BPM but does not analyze
the audio.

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
godot --headless --path . --script res://tests/test_community_chart_validation.gd
godot --headless --path . --script res://tests/test_community_scene.gd
```
