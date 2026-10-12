# Steam Frame: SteamVR Runtime and OpenXR Apps

Read this when an OpenXR or OpenVR app on the headset shows nothing, gets no input, or behaves differently in the headset than on a desktop.

## Where to look

- SteamVR logs: `<steam>/logs/` — `vrserver.txt` (devices, standby, app connections), `vrcompositor.txt`, `vrclient_<app>.txt`, and **`xrclient_<app>.txt`** (per-app OpenXR errors). `<steam>` is Steam's data dir (`~/.local/share/Steam` natively).
- The OpenXR runtime manifest: `~/.config/openxr/1/active_runtime.json`. SteamVR's own path registry: `~/.config/openvr/openvrpaths.vrpath`.
- SteamVR tools under `<steamvr>/bin/linuxarm64/`: `vrcmd` (`--info`, `--events`, `--screenshot`, `--showdashboard`, settings get/set, `--pollposes`), `vrmonitor`, `hellovr_sdl`, `helloxr`, `overlay_viewer`.
- Controller profiles and bindings: `<steamvr>/drivers/frame_controller/resources/input/`; headset settings: `<steamvr>/drivers/frame_hmd/resources/`.

## OpenGL apps need zink

SteamVR's OpenGL interop on the Frame requires `GL_NV_timeline_semaphore`. On the Frame's Mesa, only the **zink** (GL-on-Vulkan) driver exposes it; native freedreno does not, and every submitted frame fails with "GL timeline semaphore requested but no support" in `xrclient_<app>.txt`.

- Set `MESA_LOADER_DRIVER_OVERRIDE=zink` for OpenGL VR apps (before the GL context is created). Vulkan apps are unaffected.
- zink reorders uploads; an app that refills one vertex buffer between draws (raylib-style batching) can show scrambled glyphs or geometry. `ZINK_DEBUG=noreorder` fixed that class of bug; test with and without it.
- raylib-style engines also leak GL state between passes. Symptoms that look like missing text or flicker came from a depth test left enabled by a 3D pass and then applied to 2D draws; reset depth test, scissor and blend state when entering a 2D offscreen pass.

## Session states and focus

OpenXR sessions go IDLE → READY → SYNCHRONIZED → VISIBLE → FOCUSED. On the Frame:

- **Headset not worn → standby.** `vrserver.txt` logs "entering standby"; sessions stay **SYNCHRONIZED**, never VISIBLE/FOCUSED, and receive **no controller input**. This is expected, not a bug. Count submitted frames instead of looking for input.
- **Launched from a shell vs. from Steam.** From Steam (a VR shortcut, [distrobox-and-launchers.md](distrobox-and-launchers.md)) the app becomes the scene app and gets focus. From a shell, SteamVR may keep it merely visible.
- A test VR app started over SSH **takes over the scene** of whoever is wearing the headset. Keep live tests short and tell the user first.
- Controllers deliver input only while the session is FOCUSED; the dashboard (Steam button) takes focus away.

## Frame pacing

`xrWaitFrame` blocks until the runtime wants the next frame. In an app with its own event loop (an editor, a GUI toolkit), run the wait on a dedicated thread and wake the main loop through an fd (eventfd/pipe) rather than blocking the UI thread on it.

## Testing rendering without the headset

- Capture what the app submits (its own swapchain image or an offscreen copy) to PNG; an app-level screenshot hook separates "renders wrong" from "runtime rejects it" without anyone wearing the headset.
- Reproduce GL bugs headless inside the box: `weston --backend=headless --renderer=gl --xwayland`, point the app at that Xwayland display with `MESA_LOADER_DRIVER_OVERRIDE=zink`, and capture. **Xvfb does not work**: zink needs DRI3.
- The host's X/Wayland servers belong to the Steam session; do not point tests at them without asking.

## Other runtime notes

- The FOSS OpenXR stack (Monado, WiVRn, ALVR) crashed at session creation as of 2026-09-29 because the Frame's runtime lacked `XR_KHR_convert_timespec_time`.
- `DEBUGINFOD_URLS` on SteamOS holds several space-separated URLs, one with embedded credentials. Quote it when passing it through and never print it.
