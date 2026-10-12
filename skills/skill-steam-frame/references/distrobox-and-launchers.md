# Steam Frame: Distrobox Wiring and Launchers

Read this when setting up a distrobox on the headset, exporting programs from it, or adding entries to the app launcher or Steam library. Every step must be safe to re-run.

## Why a distrobox

SteamOS has a read-only root and no image to layer into. A distrobox (podman) under `$HOME` holds toolchains and apps. It shares `$HOME`, `/tmp` and `$XDG_RUNTIME_DIR` with the host, mounts the whole host filesystem at `/run/host`, and forwards most of the host environment (including `PATH`).

What it does **not** share, and how to fix each:

| Missing in the box | Symptom | Fix (inside the box, with `sudo`) |
|--------------------|---------|-----------------------------------|
| SteamVR's install dir | OpenXR: `VRInitError_Init_FileNotFound`; the manifest in `~/.config/openxr` names a host path | `ln -s /run/host<steamvr> <steamvr>` when `<steamvr>` is absent in the box |
| Host system fonts | An app whose config names a host font aborts setup (e.g. Doom Emacs comes up unthemed and white) | fontconfig drop-in listing `/run/host/usr/share/fonts` and `/run/host/usr/local/share/fonts`, then `fc-cache -f` |
| `/home/linuxbrew` | Brew programs on the forwarded `PATH` "not found"; bottles only run from `/home/linuxbrew/.linuxbrew` | `ln -s /run/host/home/linuxbrew /home/linuxbrew` |
| Host-only tools and systemd | `podman`, `steam`, `nmcli` missing; the box's `systemctl` reports `offline` | Symlinks to `distrobox-host-exec` (below) |

Find `<steamvr>` on the host from `~/.config/openvr/openvrpaths.vrpath` or `~/.config/openxr/1/active_runtime.json`. Mounts can only be added when a box is created; symlinks fix an existing box without recreating it (which would mean reinstalling everything).

## Forwarding host commands

`distrobox-host-exec` runs the host command named by its basename when called through a symlink (distrobox itself does this for `flatpak` and `xdg-open`). Link into `/usr/local/bin`, which precedes `/usr/bin` on the box's `PATH`:

```bash
exec=/usr/bin/distrobox-host-exec
for b in podman steam steamos-session-select gamescope nmcli bluetoothctl pactl udisksctl; do
	host_has=; for d in /usr/bin /usr/sbin; do [ -x "/run/host$d/$b" ] && host_has=1; done
	[ -n "$host_has" ] || continue
	[ -x "/usr/bin/$b" ] && [ ! -L "/usr/bin/$b" ] && continue   # box has its own
	[ -e "/usr/local/bin/$b" ] || sudo ln -s "$exec" "/usr/local/bin/$b"
done
# The box runs no systemd: always forward these, shadowing the box's copies.
for b in systemctl journalctl loginctl systemd-run systemd-inhibit hostnamectl timedatectl; do
	[ -e "/usr/local/bin/$b" ] || sudo ln -s "$exec" "/usr/local/bin/$b"
done
```

- Never replace a real file in `/usr/local/bin`; drop your own link if the box later installs the command.
- `sudo systemctl …` in the box fails (host-exec as root has no session); use `distrobox-host-exec sudo systemctl …`.
- Programs started from inside the box (an editor's `call-process`, shells) get the host versions too.

## Builds stay clean

Run builds inside the box under `env -i` with an explicit system `PATH` (`/usr/local/bin:/usr/bin:/bin`) plus `HOME`, `USER`, `TERM`, `LANG`. Otherwise forwarded host `PATH`/`PKG_CONFIG_PATH` (linuxbrew, nix, `~/.local`) make configure find host libraries that link and then break elsewhere. Tests needing D-Bus also need `DBUS_SESSION_BUS_ADDRESS` and `XDG_RUNTIME_DIR` passed explicitly.

If a host script holds a lock fd while calling `distrobox enter`, close it for that call (`9>&-`): the first enter starts the container, and conmon inherits open fds, keeping the lock held for the box's lifetime.

## Exporting binaries

`distrobox-export --bin /usr/bin/<prog> --export-path <dir>` (run inside the box) writes a host wrapper that enters the box. Notes:

- The wrapper on the host is a `distrobox-enter`/`podman exec` client. Killing it does **not** kill the process inside the box; find the real PID with `ps` and kill that.
- A server started inside the box (e.g. `emacs --daemon`) runs under conmon, outside the launcher's process tree, so it survives the launcher exiting. Sockets under `$XDG_RUNTIME_DIR` are shared, so host and box clients reach the same server.

## App launcher entries (2D programs)

SteamVR's "Launch a program" list shows XDG desktop entries from `${XDG_DATA_HOME:-~/.local/share}/applications` and the system dirs (that is where Konsole and Chromium come from). Use `Terminal=false` entries that start a graphical program; there is no terminal to host a `Terminal=true` one.

```ini
[Desktop Entry]
Type=Application
Name=Emacs (Client)
GenericName=Text Editor
Exec=env -u LD_PRELOAD -u LD_LIBRARY_PATH <export-dir>/emacsclient --alternate-editor= --create-frame %F
Path=<home>
Icon=my-emacs
Terminal=false
Categories=Development;TextEditor;
StartupWMClass=Emacs
```

- **Drop `LD_PRELOAD` and `LD_LIBRARY_PATH`**: Steam injects its overlay and runtime libraries, and distrobox forwards them into the box, where they name the host's Steam runtime.
- **Icons by name only.** Steam looks `Icon=` up as a name under `icons/hicolor/<N>x<N>/apps` (`strings <steam>/ubuntu12_32/steamui.so | grep hicolor`). An absolute path showed no icon. Install PNGs at 16–512 px under `${XDG_DATA_HOME:-~/.local/share}/icons/hicolor/<N>x<N>/apps/<name>.png` (render missing sizes from the SVG with `magick -background none -density 384 in.svg -resize NxN out.png` or `rsvg-convert`), then `gtk-update-icon-cache` and `update-desktop-database` if present.
- Use a distinct file name (`my-emacs.desktop`) so a later system package does not collide.
- Validate with `desktop-file-validate`. Restart SteamVR if a new entry or icon does not appear.

## Steam library entries (VR programs)

A VR app should be a non-Steam shortcut marked as VR, so it appears in the SteamVR library and gets scene focus:

1. A launcher script: `cd "$HOME"`, `unset LD_PRELOAD LD_LIBRARY_PATH`, rotate a log under `${XDG_STATE_HOME:-~/.local/state}`, then `exec` the program with its VR flags, logging stdout/stderr.
2. A shortcut in `<steam>/userdata/<id>/config/shortcuts.vdf` for each Steam user, with `OpenVR` = 1 and `StartDir` = home. The file is **binary** KeyValues (`0x00` map, `0x01` string, `0x02` int32 LE, `0x08` end); parse and rewrite it rather than appending, match the entry by name so re-running updates it, and keep a backup. `steamos-add-to-steam` adds a shortcut but not the VR flag.
3. Steam reads `shortcuts.vdf` only at startup: restart Steam once (headset off first; in a gamescope session Steam comes straight back).
