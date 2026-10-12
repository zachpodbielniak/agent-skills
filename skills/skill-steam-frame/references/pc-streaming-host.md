# Steam Frame: Streaming from a Linux PC

Read this when the Frame should run SteamVR content from a Linux PC (over the wireless adapter) instead of running it on the headset.

## Valve's stated support

Valve's guide says full SteamVR streaming through the wireless adapter is "currently available on Windows only". On Linux: use the Steam, SteamVR and SteamOS (headset) betas, and start SteamVR manually before launching a game. At launch, streaming from a host in SteamOS *gaming mode* broke (SteamVR vs gamescope); a normal desktop session reportedly works.

## Requirements

- Linux kernel 7.2+ (or SteamOS 3.9+) for the adapter's `rtw89_8852cu` driver (USB `28de:2432`, Realtek RTL8852CU).
- NetworkManager with the `wpa_supplicant` backend; Steam drives the adapter through NetworkManager.
- Firewall open for TCP 27036, 27037 and UDP 27031, 27036 (discovery), 10400, 10401 (streaming). A VPN in exit-node mode (e.g. Tailscale) breaks SteamVR.
- Valve's `frame-dongle-troubleshoot.sh` (ValveSoftware/SteamVR-for-Linux) checks driver, rfkill, regdomain, firewall and VPN read-only. It does **not** check Flatpak permissions, so it can report SUCCESS while Flatpak Steam still cannot drive the adapter.

## Fix 1: Wi-Fi regulatory domain

The adapter is a 6 GHz SoftAP. With the world regdomain (`iw reg get` shows `country 00: DFS-UNSET`) every 6 GHz channel is disabled and the Frame has nothing to join.

```bash
sudo iw reg set US          # the country you are physically in, nothing else
iw reg get | head -2        # country US: DFS-FCC
```

Persist it with a modprobe option (`options cfg80211 ieee80211_regdom=US` in `/etc/modprobe.d/`) or a kernel argument (`cfg80211.ieee80211_regdom=US`; on rpm-ostree hosts `rpm-ostree kargs --append=…`). Verify after reboot: `/sys/module/cfg80211/parameters/ieee80211_regdom`. Channels may still show `No IR`; that did not block pairing. Without a 6 GHz band in your country, Valve's fallback is USB tethering with Developer Mode on.

## Fix 2: Flatpak Steam and NetworkManager

Flathub's Steam gets only UPower and UDisks2 on the system bus, so it cannot ask NetworkManager to bring up the SoftAP; the adapter interface stays `disconnected` and no pairing prompt appears.

```bash
flatpak override --user --system-talk-name=org.freedesktop.NetworkManager com.valvesoftware.Steam
flatpak kill com.valvesoftware.Steam
```

Replug the adapter; Steam should offer to pair. Undo just this with `--system-no-talk-name=…`; avoid `flatpak override --reset`, which drops every user override.

## Fix 3: SteamVR "requires superuser access"

SteamVR wants `CAP_SYS_NICE` on its compositor launcher (GPU queue priority for async reprojection). The Flatpak sandbox cannot `sudo setcap`, so run it from the host on the file under Steam's Flatpak data dir:

```bash
sudo setcap CAP_SYS_NICE+eip <steam>/steamapps/common/SteamVR/bin/linux64/vrcompositor-launcher
```

SteamVR updates replace the file; re-run after each. The sandbox may ignore file capabilities, so this may only silence the prompt.

## Putting a Linux desktop into VR

WayVR (formerly wlx-overlay-s) puts a Wayland desktop into SteamVR as panels.

- Capture: its default `capture_method: auto` uses wlr-screencopy when the compositor offers it, else PipeWire/portal. wlroots compositors with `wlr_screencopy_manager_v1`, `wlr_export_dmabuf_manager_v1` and `xdg_output_manager_v1` work without a portal.
- Input: the default `Uinput` needs write access to `/dev/uinput` (often root-only). On wlroots compositors with virtual pointer/keyboard protocols, drop `input_emulation_method: WlVirtual` into `~/.config/wayvr/conf.d/` instead of changing device permissions.
- A wlroots compositor that crashes when SteamVR closes is worth checking for Xwayland override-redirect windows whose decorations are destroyed twice; until fixed, run SteamVR from another session.
