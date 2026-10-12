# Steam Frame: Hardware and Access

Read this when you need the device's basic facts, need shell access, or the user asks about fit, glasses or Linux desktop options.

## Device facts

- Standalone, wireless, streaming-first VR headset running SteamOS on **aarch64** (Qualcomm SoC, Adreno GPU). Launched 2026-09-14.
- 2160×2160 LCD per eye, pancake lenses, up to 110° FOV, eye tracking with foveated streaming, about 435 g.
- Two controllers (`frame_controller` in SteamVR) and a Wi-Fi 6E adapter for streaming from a PC.
- SteamOS root is **read-only**; `$HOME` is a large writable partition. Install toolchains into a distrobox under `$HOME`, never the rootfs.
- Seen over SSH: glibc 2.39, `rsync` and `python3` present, `steamos-add-to-steam` for adding shortcuts.
- The normal session is gamescope with SteamVR on top; 2D apps appear as VR overlays (see [input-pointer-and-overlays.md](input-pointer-and-overlays.md)).

## Shell access

1. In the headset: **Steam Settings → System → Enable Developer Mode.** That one toggle enables SSH, ADB and RDP; there is no `passwd` or `systemctl enable sshd` step as on the Steam Deck.
2. A **Developer** category then appears in the left-hand settings list, far enough down that it needs scrolling. **Set User Password** is near the bottom of that page.
3. SSH in as `steamos@<hostname>`, then install a key with `ssh-copy-id steamos@<hostname>`.
4. SSH survives SteamOS updates while Developer Mode stays on.

Use `BatchMode=yes` and a `ConnectTimeout` for scripted `ssh`/`scp`, so a sleeping headset fails fast instead of hanging.

## Glasses and fit

- Maximum eyeglass frame width is **140 mm**. A magnetic spacer in the box adds lens clearance.
- IPD dial range is 60–70 mm; outside it, prescription inserts are better.
- Inserts (late 2026-09): Zenni (the only one Valve lists as tested; single vision), AMVR, VR-Rock, VR Optician. Nobody advertised progressive or bifocal inserts; use own glasses plus spacer, or contacts.

## Linux desktop options

| Option | Where it runs | Notes |
|--------|---------------|-------|
| Plain gamescope overlays | On the headset | Each X/Wayland window is a SteamVR overlay. No window manager; left click arrives as touch. |
| SteamOS "Desktop" / "Native Desktop" | On the headset | Single nested Plasma desktop. |
| Frametop | On the headset | Multi-screen KDE Plasma desktop in SteamVR (nested compositor, each screen an overlay), Bluetooth keyboard/mouse, gaze pointer, layout profiles. Installs under `$HOME`; SteamOS updates can break it. |
| Stream from a PC + WayVR | On a Linux PC | Run SteamVR on the PC, stream to the Frame, and use WayVR to put the PC's Wayland desktop into VR. See [pc-streaming-host.md](pc-streaming-host.md). |
| WiVRn / ALVR / Monado desktops | — | Blocked as of 2026-09-29: clients crash at OpenXR session creation because the runtime lacked `XR_KHR_convert_timespec_time`. Re-check before recommending. |

## Building software for it

- Prefer building **on an aarch64 machine** (or on the headset itself). Emulated aarch64 builds on x86 take hours when native compilation is involved.
- On the headset, build plugged in at `-j2`–`-j4`; native compilation is memory-hungry per job.
- A Fedora box resolves the same package names on aarch64 as on x86_64; a few go through Provides (`zlib-devel` → `zlib-ng-compat-devel`), which `dnf install` accepts as written.
- GPU-heavy optional features may need disabling on the first build; check each against the Adreno/Mesa stack before promising it.
