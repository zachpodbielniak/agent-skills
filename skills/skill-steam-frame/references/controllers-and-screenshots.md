# Steam Frame: Controllers and Screenshots

Read this when mapping or explaining Frame controller buttons, designing bindings for an app, or capturing what the headset shows.

## Reading the truth from the driver

Do not guess button names or defaults; the installed SteamVR has them:

- `<steamvr>/drivers/frame_controller/resources/input/frame_controller_profile.json` — every input, its type and capabilities; `mirror_mappings` pairs left and right inputs.
- `…/resources/localization/localization.json` — the user-facing name of each input path.
- `…/input/vrcompositor_bindings_frame_controller.json` — SteamVR's own bindings (dashboard, laser mouse, screenshot chords). Other `*_bindings_frame_controller.json` files are per-game defaults.

Parse with a JSON reader that strips `//` comment lines; some files have them.

## Button map

| Input path | Name | Hand | Kind |
|-----------|------|------|------|
| `/input/system` | Steam Button | both | click, touch — reserved by SteamVR |
| `/input/menu` | Menu Button | right | click, touch |
| `/input/view` | View Button | left | click, touch |
| `/input/a`, `/input/b`, `/input/x`, `/input/y` | A / B / X / Y | right | click, touch |
| `/input/dpad_up/down/left/right` | D-pad | left | click, touch |
| `/input/bumper` | Bumper | both | click, touch |
| `/input/trigger` | Trigger | both | click, touch, value |
| `/input/grip` | Grip | both | click, touch, value |
| `/input/thumbstick` | Thumb Stick | both | joystick, click, touch |
| `/input/thumbrest` | Thumbrest | both | touch only |

`mirror_mappings` pairs left View↔right Menu and the left D-pad with right ABXY (up↔Y, right↔B, down↔A, left↔X). Poses include `aim`/`grip` (OpenXR) and hand skeletons; output is `/output/haptic`.

## What SteamVR keeps for itself

From `vrcompositor_bindings_frame_controller.json` (`/actions/system`):

- **Steam button** click: toggle the dashboard; double click: room view; long press: recenter; held: chord modifier. Apps never receive it.
- **Screenshot:** Steam button held + trigger click, in all four hand combinations.
- Laser mouse (dashboard/overlays): trigger or bumper = left click, thumbstick click = right click, right X / left D-pad right = middle click, right B / left D-pad left = back, right A / left D-pad down = home; thumbsticks scroll; grip switches the laser hand.

An app's own actions come from its action manifest and the user's bindings (SteamVR Settings → Controllers → Manage Controller Bindings). When an app turns controller input into keys or mouse events, keep every physical button distinct (do not collapse Menu and View, or A and X), avoid the Steam button entirely, and consider a held button as a modifier layer for more bindings.

## Taking screenshots

**In the headset:** hold the Steam button on either controller and click either trigger. SteamVR plays a shutter sound and shows a notification.

Where the files go:

1. SteamVR writes the full-quality PNG to `$XDG_RUNTIME_DIR/Screenshot_<Day>_<Mon>_<DD>_<HH-MM-SS>_<YYYY>.png`.
2. Steam imports a JPEG (plus thumbnail) into `<steam>/userdata/<steam-id>/760/remote/250820/screenshots/` (250820 is SteamVR's app id); it shows in Steam's Media/Screenshots.

Newest PNG: `ls -t "$XDG_RUNTIME_DIR"/Screenshot_*.png | head -1`. Files in `$XDG_RUNTIME_DIR` are lost at reboot; copy what you need.

If the shutter sounds but the library stays empty, check that `remote/250820` and its `screenshots`/`thumbnails` directories are writable (`chmod u+w`); a reported bug left them read-only.

"Dominant eye" in VR Settings picks which eye screenshots (and spectator view) use. SteamVR's `userinterface/screenshotType` setting selects the capture type.

**From a shell:** `<steamvr>/bin/linuxarm64/vrcmd --screenshot` requests one through the compositor; with the headset in standby it produced nothing. Run it while someone wears the headset.

**Other capture paths:**

- An app can capture its own submitted eye image (most reliable for debugging that app; works in standby).
- The Frametop desktop exposes KWin's `org.kde.KWin.ScreenShot2` D-Bus interface without a permission check, for flat captures of its screens.

## Example: sending the latest screenshot to another machine

```bash
f=$(ls -t "$XDG_RUNTIME_DIR"/Screenshot_*.png | head -1)
scp -o BatchMode=yes -o ConnectTimeout=10 "$f" user@workstation:Downloads/
```
