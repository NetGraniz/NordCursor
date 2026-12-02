# NordCursor

NordCursor is a compact, tray-only Windows utility that gently moves the pointer in a small circle after a configurable period of physical inactivity. While enabled, it also asks Windows to prevent automatic sleep and display power-off.

## Features

- Monitoring starts automatically when the script launches, without opening a window.
- Inactivity delays of 15 seconds, 30 seconds, 1 minute, or 5 minutes.
- Movement radii of 1, 5, or 20 pixels.
- Smooth, normal, and fast movement speeds.
- Automatic stop when real user activity or external pointer movement is detected.
- Native system tray settings, with the selected options marked and Pause / Resume controls.
- Current status in the tray icon tooltip.

## Requirements and use

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Download `NordCursor.ahk` and, optionally, `NordCursor.ico` into the same folder.
3. Double-click the script. Monitoring starts immediately and no application window opens.
4. Right-click the NordCursor tray icon (under the hidden icons arrow if necessary) to change the settings or exit.

| Tray menu | Options |
| --- | --- |
| Pause / Resume | Disable or re-enable monitoring |
| Start after inactivity | 15 sec, 30 sec, 1 min, 5 min |
| Movement radius | 1 px, 5 px, 20 px |
| Speed | Smooth, Normal, Fast |
| Exit | Stop monitoring and close NordCursor |

The default delay is 30 seconds, the default radius is 5 pixels, and the default speed is Smooth. The utility uses native AutoHotkey tray menus and requires no GDI+ interface or third-party library.

## Important behaviour

While active, NordCursor calls `SetThreadExecutionState` to request that Windows keep the system and display awake. This request is independent of pointer movement and is removed when the utility is paused or closed.

Changing the delay or radius stops automatic movement and restarts the inactivity timer. Settings are not persisted between launches. Pause the utility in games, graphics editors, remote-desktop sessions, or any workflow where pointer position matters. Corporate policies and third-party locking software may still override its requests.

The optional `NordCursor.ico` is loaded from the script directory when present; otherwise the default AutoHotkey tray icon is used. The repository contains the AutoHotkey source, not a standalone EXE.

Licensed under the MIT License. See [LICENSE.txt](LICENSE.txt).
