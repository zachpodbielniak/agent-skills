# Steam Frame: Mouse, Touch and Scroll in VR Windows

Read this when clicks, drags, scrolling or a 3D pointer misbehave in desktop windows shown in the headset.

## Two different paths

1. **gamescope overlays** (no VR desktop running). SteamOS's gamescope runs with `--backend openvr` and puts each X/Wayland window into VR as a SteamVR overlay. Input comes from SteamVR's laser mouse.
2. **A VR desktop** (Frametop, or SteamOS's nested desktop). The desktop's compositor gets real mouse buttons; the problems below mostly do not happen there.

Find out which one the user is in before debugging.

## How gamescope turns laser input into X input

From gamescope's `src/Backends/OpenVRBackend.cpp`:

- **Left button down/up becomes a touch** (`wlserver_touchdown`/`touchup`), not a mouse button. Right and middle stay mouse buttons. Laser movement is touch motion.
- For any non-Steam window the touch-click mode is `Passthrough`, so X apps get **real touchscreen events**. The `STEAM_TOUCH_CLICK_MODE` root property and `--default-touch-mode` do not change that for non-Steam windows.
- Scrolling: the overlay only handles `VREvent_ScrollSmooth`, forwarded as a mouse wheel. Discrete scroll events are ignored.

## Emacs: drag scrolls instead of selecting

- **Symptom:** left-drag over text scrolls like a finger swipe and never selects.
- **Cause:** Emacs receives `touchscreen-begin`/`-update`/`-end` (check `(recent-keys)`), and `touch-screen.el` treats a touch drag as scrolling; its touch selection needs a 0.7 s hold first (`touch-screen-delay`).
- **Fix:** `(setq touch-screen-simple-mouse-conversion t)` converts touches into plain `down-mouse-1`/motion/`mouse-1`, so drag selects and double/triple clicks work (drag-to-scroll is lost). Gate it to the headset in a shared config, e.g. `(when (equal (system-name) "<frame-hostname>") …)`; set it live with `emacsclient --eval`.

Other toolkits show the same pattern: if left-drag pans instead of selecting, the app is seeing touch.

## Frametop's 3D mouse pointer

Frametop (a multi-screen KDE desktop for the Frame) also handles mice when its desktop is not open:

- `frametop-input-relay` (systemd user service) creates a virtual mouse and keyboard through `/dev/uinput` before SteamVR starts and feeds them from physical devices as they come and go. SteamVR opens input devices only at startup, so without it a Bluetooth mouse that sleeps and reconnects stops working until SteamVR restarts.
- With `POINTER=1` (default) the mouse drives a 3D laser pointer instead of acting as a plain mouse. Movement is angular: `POINTER_SENSITIVITY` is degrees per count (lower it, e.g. `0.01`, for high-DPI mice).
- `frametop-pointer` is a fake SteamVR controller that takes a **hand role** while the mouse is in use and gives it back when idle. Frametop pauses while a VR game runs.
- Config lives in `~/.config/frametop.conf`; Frametop Input Settings changes it live. Helper settings need `systemctl --user restart frametop-pointer`; relay settings (`POINTER`, `POINTER_SENSITIVITY`) need `systemctl --user restart frametop-input-relay`.

### Pointer shows for a second, hides, repeats

- Log (`journalctl --user -u frametop-pointer -f`) repeats: `no hand role (a controller is in use): pointer released`.
- Cause: the fake controller gets no role. With `POINTER_ROLE=right` and the right Frame controller on, the real controller's touch sensors keep the role. `POINTER_ROLE=stylus` gets no role at all on this SteamVR, so it loops too.
- Fix: put the pointer on the hand whose controller is off, e.g. `POINTER_ROLE=left` with the left controller off, then restart `frametop-pointer`. Turning that controller back on takes the role back.
- Diagnose roles with a small OpenVR probe listing each tracked device's role, hint and connection state (Frametop ships one under `pointer/probe/`).

## Scroll wheel does nothing in overlays (open as of 2026-10-11)

- Emacs's input history showed **no wheel events**, so the scroll is lost before the window.
- Frametop's relay turns each wheel notch into a short push on its virtual controller's joystick, bound to `scroll_smooth`/`scroll_discrete`; gamescope only takes smooth events.
- Next test: spin the wheel over Emacs and over a Steam page. If Steam scrolls and the app does not, the break is between SteamVR and gamescope; if neither scrolls, it is the relay or the mouse (high-resolution wheels through `hid-logitech-hidpp` are a suspect).

## Bluetooth keyboards

A BLE keyboard can show "Connected" with `ServicesResolved=false`: no HID device and no `/dev/input` node, so nothing above the kernel can see it. Re-pairing fixes it; it is not an application bug.
