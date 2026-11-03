# NordCursor

NordCursor is a compact Windows utility that gently moves the pointer in a small circle after a configurable period of physical inactivity. While enabled, it also asks Windows to prevent automatic sleep and display power-off.

![NordCursor Preview](NordCursor.png)

## Features

- Monitoring starts automatically when the script launches.
- Inactivity delays of 15 seconds, 30 seconds, 1 minute, or 5 minutes.
- Movement radii of 1, 5, or 20 pixels.
- Smooth, normal, and fast movement speeds.
- Automatic stop when real user activity or external pointer movement is detected.
- Pause and resume controls in both the window and system tray.
- A compact control window that can remain hidden in the tray.

## Requirements and use

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Download `NordCursor_Glow.ahk`.
3. Double-click the script.
4. Adjust the delay, radius, and speed if needed; monitoring is enabled immediately.

The interface uses the Windows GDI+ API and requires no third-party graphics library. The default delay is 30 seconds, the default radius is 5 pixels, and the default speed is Smooth.

## Important behaviour

While active, NordCursor calls `SetThreadExecutionState` to request that Windows keep the system and display awake. This request is independent of pointer movement and is removed when the utility is paused or closed.

Changing the delay or radius stops automatic movement and restarts the inactivity timer. Settings are not persisted between launches. Pause the utility in games, graphics editors, remote-desktop sessions, or any workflow where pointer position matters. Corporate policies and third-party locking software may still override its requests.

The included `NordCursor_Transparent.ico` is optional and is not assigned automatically. The repository contains the AutoHotkey source, not a standalone EXE.

Licensed under the MIT License. See [LICENSE.txt](LICENSE.txt).
