---
name: skill-steam-frame
description: >
  Develop, run and debug Linux software on Valve's Steam Frame headset: distrobox, OpenXR/SteamVR, app launcher, controllers, screenshots, input. Use for "Steam Frame" or SteamOS VR work.
---

# Skill: Steam Frame

The Steam Frame is Valve's standalone SteamOS VR headset (aarch64, Qualcomm SoC with an Adreno GPU, read-only root filesystem, gamescope session with SteamVR on top). It is a real Linux machine, but most failures on it look like code bugs and are not: a sleeping headset, a missing symlink inside a container, a GL extension only one Mesa driver has, an icon given by path instead of by name. This skill is the field guide for getting software built, launched, driven and debugged on it, whether you are working on the headset over SSH or from a PC that streams to it.

## When to Use

- The user mentions the Steam Frame, SteamOS in VR, SteamVR's "Launch a program" list, or Frame controllers
- Building or running Linux software on the headset, usually inside a distrobox
- An OpenXR or SteamVR app starts but shows nothing, gets no input, or stays in a non-focused state
- Adding programs to the headset's app launcher or the Steam library
- Mapping, rebinding or explaining Frame controller buttons, or taking screenshots of the headset view
- Mouse, scroll or click problems in VR desktop windows (Frametop, gamescope overlays)
- Streaming SteamVR from a Linux PC to the Frame

## Prerequisites

- Shell access to the headset: Developer Mode on (Steam Settings → System), then SSH as the `steamos` user (see [hardware-and-access.md](references/hardware-and-access.md))
- `distrobox` and `podman` on the headset for anything that needs packages (SteamOS's root is read-only)
- SteamVR installed (it ships with the Frame's SteamOS)

## Instructions

1. **Establish where you are and what is running.** Before changing anything:
   - `uname -m` (expect `aarch64`) and `cat /etc/os-release` (SteamOS) on the host; inside a box, `/run/.containerenv` exists.
   - Find SteamVR rather than assuming a path: `cat ~/.config/openxr/1/active_runtime.json` and `cat ~/.config/openvr/openvrpaths.vrpath` name the runtime directory. Call it `<steamvr>` below.
   - Steam's data directory (logs, `userdata`, shortcuts) is `~/.local/share/Steam` on a native install, or under `~/.var/app/com.valvesoftware.Steam/` for Flatpak Steam on a PC. Call it `<steam>`.
   - Is anyone wearing it? With the headset off, SteamVR logs "entering standby" in `<steam>/logs/vrserver.txt`, and VR apps cannot reach a focused state (step 4). Ask the user before tests that need the headset awake.
   - Is a VR or desktop session the user is using live? Treat it as theirs: keep probes short and read-only, and never kill processes by pattern; kill an explicit PID.

2. **Run software in a distrobox, and wire the box to the host.** SteamOS has no image to layer into, so a distrobox under `$HOME` is the right place for toolchains and apps. A fresh box is missing several host things; fix each idempotently (re-running must be a no-op). Details and scripts: [distrobox-and-launchers.md](references/distrobox-and-launchers.md).
   - **SteamVR:** the OpenXR manifest names SteamVR's host path, but the box's `/opt` (or wherever `<steamvr>` lives) is its own. Symlink `/run/host<steamvr>` to `<steamvr>` inside the box, or OpenXR fails with `VRInitError_Init_FileNotFound`.
   - **Fonts:** add `/run/host/usr/share/fonts` to the box's fontconfig. A config naming a host-only font can abort an app's whole UI setup.
   - **Homebrew:** bottles only run from `/home/linuxbrew/.linuxbrew`, and the box shares `$HOME` but not the rest of `/home`. Symlink `/run/host/home/linuxbrew` to `/home/linuxbrew`.
   - **Host commands:** a symlink named `X` pointing at `/usr/bin/distrobox-host-exec` runs host `X`. Link `podman`, `steam`, `nmcli`, `pactl`, `systemctl`, `journalctl`, `loginctl` and similar into the box's `/usr/local/bin` (ahead of `/usr/bin`). The box runs no systemd, so its own `systemctl` talks to nothing.
   - **Builds:** run them under `env -i` with a system `PATH`, so host `PKG_CONFIG_PATH`, linuxbrew or `~/.local` never leak into configure. The links above are for interactive use.
   - Build on the headset at a modest `-j` (2–4) and plugged in; native compilation is memory-hungry. Cross-building aarch64 on x86 under emulation takes hours; prefer an aarch64 machine.

3. **Get the program in front of the user.** Pick by whether it is a 2D window or a VR app ([distrobox-and-launchers.md](references/distrobox-and-launchers.md)).
   - **2D app → app launcher.** SteamVR's "Launch a program" list is built from XDG `.desktop` files (`~/.local/share/applications`). Use `Terminal=false`, a `Name` the user will recognise, and `Icon=<theme-name>` with PNGs installed under `~/.local/share/icons/hicolor/<N>x<N>/apps/`. Steam resolves icons by name in sized hicolor directories; an absolute `Icon=` path showed no icon. Prefix `Exec` with `env -u LD_PRELOAD -u LD_LIBRARY_PATH`, because Steam injects both and distrobox forwards them into the box. Restart SteamVR if a new entry or icon does not appear.
   - **VR app → non-Steam shortcut.** Write a launcher script that `cd`s to `$HOME`, drops `LD_PRELOAD`/`LD_LIBRARY_PATH`, and logs to a file, then add a non-Steam shortcut flagged `OpenVR=1` in `<steam>/userdata/<id>/config/shortcuts.vdf` (binary VDF; back it up first). Without the flag the app starts behind SteamVR's menu. Steam reads shortcuts only at startup, so restart Steam once (headset off first).

4. **Make OpenXR/SteamVR apps actually render.** Work through [vr-runtime-and-openxr.md](references/vr-runtime-and-openxr.md) when a VR app shows nothing:
   - SteamVR's OpenGL path needs `GL_NV_timeline_semaphore`, which on the Frame's Mesa only **zink** provides. With native freedreno every frame fails ("GL timeline semaphore requested but no support" in `<steam>/logs/xrclient_<app>.txt`). Set `MESA_LOADER_DRIVER_OVERRIDE=zink` for GL apps; Vulkan apps are unaffected.
   - A session stuck at `XR_SESSION_STATE_SYNCHRONIZED` with no controller input means the headset is in standby or the app is not the scene app. Launched from Steam it gets focus; from a shell, SteamVR may keep it merely visible.
   - Reproduce GL rendering bugs without the headset: `weston --backend=headless --renderer=gl --xwayland` inside the box, with zink, and capture from that display. Xvfb does not work (zink needs DRI3).
   - Monado-based stacks (WiVRn, ALVR, Stardust) crashed at session creation as of 2026-09-29 (the runtime lacked `XR_KHR_convert_timespec_time`). Re-check before recommending them.

5. **Controllers.** The Frame controllers are `frame_controller` devices. Read button names and default chords from the driver's input profile and binding JSON under `<steamvr>/drivers/frame_controller/resources/input/` rather than guessing; [controllers-and-screenshots.md](references/controllers-and-screenshots.md) has the map, the reserved buttons and how to read bindings.
   - `/input/system` is the **Steam button**. SteamVR keeps it (dashboard, chords); apps never see it.
   - App bindings belong to the app's action manifest; users rebind in SteamVR Settings → Controllers → Manage Controller Bindings.

6. **Screenshots of the headset view.**
   - In the headset: **hold the Steam button on either controller and click either trigger.** The chord is in `vrcompositor_bindings_frame_controller.json` (`/actions/system/in/TakeScreenshot`).
   - SteamVR writes `Screenshot_<date>.png` to `$XDG_RUNTIME_DIR`, then Steam imports a JPEG into `<steam>/userdata/<id>/760/remote/250820/screenshots/` (250820 is SteamVR's app id). Copy the PNG for full quality; the newest is `ls -t "$XDG_RUNTIME_DIR"/Screenshot_*.png | head -1`.
   - If the shutter sounds but the library stays empty, the screenshot directories may have lost write permission (`chmod u+w` them).
   - From a shell, `<steamvr>/bin/linuxarm64/vrcmd --screenshot` asks SteamVR for one; it produced nothing while the headset was in standby. "Dominant eye" in VR Settings picks which eye screenshots use.

7. **Mouse, touch and scroll in VR windows.** See [input-pointer-and-overlays.md](references/input-pointer-and-overlays.md).
   - Outside a VR desktop, gamescope (`--backend openvr`) shows each X/Wayland window as a SteamVR overlay. Laser **left click arrives as a touchscreen event**, not a mouse button, for every non-Steam window; right and middle stay mouse buttons; scrolling is forwarded only from smooth-scroll events.
   - Emacs treats a touch drag as a scroll gesture, so drag-select fails; `(setq touch-screen-simple-mouse-conversion t)` turns touches back into mouse events.
   - Frametop (a multi-screen KDE desktop for the Frame) grabs mice for a 3D pointer through a fake SteamVR controller that needs a hand role; a pointer that blinks on and off has lost its role.

8. **Streaming from a Linux PC** (instead of running on the headset): follow [pc-streaming-host.md](references/pc-streaming-host.md) — Wi-Fi regulatory domain for the 6 GHz adapter, Flatpak Steam's NetworkManager permission, `CAP_SYS_NICE` on `vrcompositor-launcher`.

9. **Report precisely.** Say what was verified on the device and what was not (anything needing the headset worn usually is not), name log files checked, and tell the user when a step needs them to put the headset on, restart SteamVR or restart Steam.

## Output Format

- Changes to a box or host are idempotent scripts or commands the user can re-run; each says what it links, writes or forwards
- Launcher work produces `.desktop` files in the user's XDG applications directory plus hicolor icons by name, or a launcher script plus a `shortcuts.vdf` entry with `OpenVR=1`
- Diagnoses cite the log line or binding file that proves them (`vrserver.txt`, `xrclient_<app>.txt`, `vrcompositor.txt`, driver binding JSON)
- Answers about buttons name the physical button and the SteamVR input path (`/user/hand/right/input/system` = Steam button)

## Examples

### Example: Emacs entries missing their icon in "Launch a program"

**Input:** "My Emacs and Emacs (Client) entries show in the Frame's launcher but have no icon. Konsole and Chromium have one."

**Result:**

1. Compare the entries: Konsole uses `Icon=utilities-terminal`, Chromium `Icon=org.chromium.Chromium` (names); the Emacs entries used `Icon=/…/emacs.png` (a path).
2. Confirm how Steam resolves icons: `strings <steam>/ubuntu12_32/steamui.so | grep hicolor` shows `%s/icons/hicolor/%dx%d/apps`, i.e. name lookup in sized directories.
3. Install the icon by name in every size and point the entries at it:

```bash
icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor"
for n in 16 24 32 48 64 128 256 512; do
	mkdir -p "$icons/${n}x${n}/apps"
	magick -background none -density 384 emacs.svg -resize "${n}x${n}" \
		"$icons/${n}x${n}/apps/my-emacs.png"
done
sed -i 's/^Icon=.*/Icon=my-emacs/' "${XDG_DATA_HOME:-$HOME/.local/share}"/applications/my-emacs*.desktop
```

4. Tell the user to restart SteamVR if the old list is cached, and that it was verified on disk but not yet seen in the headset.

### Example: "How do I take a screenshot with the controller?"

**Input:** "Is there a way to screenshot my view with the Steam Frame controller?"

**Result:** Read `<steamvr>/drivers/frame_controller/resources/input/vrcompositor_bindings_frame_controller.json`, find the four chords whose output is `/actions/system/in/TakeScreenshot` (`system` held + `trigger` click, either hand for each), and check the profile's localisation that `/input/system` is the "Steam Button". Answer: hold the Steam button on either controller and click a trigger; the PNG lands in `$XDG_RUNTIME_DIR` and a JPEG in Steam's SteamVR screenshot library.

## Constraints

- Never kill processes by pattern (`pkill`, `killall`) on the headset; SteamVR, gamescope and the user's apps share names with build tools. Kill explicit PIDs, and remember that killing a distrobox wrapper on the host leaves the process inside the box running.
- Do not run long or blocking probes against a VR or desktop session the user is in; a test VR app launched from a shell takes over the headset's scene, so keep it short and say so.
- Never print environment variables that may carry credentials (SteamOS's `DEBUGINFOD_URLS` embeds them); quote them when passing them through.
- Do not write to SteamOS's read-only root; put changes in `$HOME`, a distrobox, or user config.
- Do not assume paths: discover SteamVR's and Steam's directories (step 1) and refer to them by placeholder in anything reusable.
- Do not claim something works in the headset unless it was observed there; say what remains untested.
