# NordCursor

NordCursor is a lightweight Windows utility for automatic cursor movement and mouse clicking. It runs in the system tray, without a separate application window, and can keep the system and display awake while cursor monitoring is enabled.

## Features

- Automatic circular cursor movement after a configurable period of physical inactivity.
- Adjustable movement radius and speed.
- Relative mouse movement using the native Windows input API.
- Built-in autoclicker with configurable start delay, working time, click interval, and mouse button.
- Independent cursor movement and autoclicker operation, including simultaneous use.
- Global `F8` shortcut to cancel the autoclicker.
- Native system tray menus and a tooltip showing the current status of both functions.
- No additional libraries or graphical interface required.

## Getting started

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Download `NordCursor.ahk` and, optionally, `NordCursor.ico` into the same folder.
3. Run the script. Cursor monitoring starts automatically.
4. Right-click the NordCursor icon in the Windows system tray to configure the utility.

If the icon is hidden, look under the arrow next to the notification area.

## System tray

### Cursor movement

| Menu item | Description |
| --- | --- |
| Pause / Resume | Disable or re-enable automatic cursor movement. |
| Start after inactivity | Set how long to wait after physical keyboard or mouse activity before moving the cursor. |
| Movement radius | Set the size of the circular movement. |
| Speed | Choose Smooth, Normal, or Fast movement. |
| Exit | Stop both functions and close NordCursor. |

### Mouse clicker

Open **Mouse clicker** in the system tray to configure and start automatic clicking.

| Menu item | Description |
| --- | --- |
| Start clicker | Start the autoclicker using the selected settings. |
| Cancel clicker (F8) | Cancel a pending start or stop active clicking. |
| Start delay | Set the delay before the first click. |
| Working time | Set the duration of the clicking session. |
| Interval between clicks | Set the delay between clicks in milliseconds. |
| Mouse button | Select the left or right mouse button. |

After selecting **Start clicker**, move the pointer to the desired location during the configured start delay. The clicker stops automatically when the selected working time expires, or manually when **F8** is pressed.

Cursor movement and clicking operate independently. If both functions are active, clicks occur at the current pointer position as it moves. Use **Pause** if you want the clicker to operate without automatic cursor movement.

## Configuration

Edit the `CURSOR SETTINGS` and `CLICKER SETTINGS` sections in `NordCursor.ahk` to change startup defaults.

| Variable | Description | Unit |
| --- | --- | --- |
| `idleDelay` | Delay before automatic cursor movement | Milliseconds |
| `radius` | Movement radius | Pixels |
| `speedIndex` | Movement speed: 1 = Smooth, 2 = Normal, 3 = Fast | Index |
| `clickerStartDelay` | Delay before the clicker starts | Milliseconds |
| `clickerDuration` | Total time the clicker runs | Milliseconds |
| `clickerInterval` | Interval between clicks | Milliseconds |
| `clickerButton` | Mouse button: `"Left"` or `"Right"` | Text |

For example, to start the clicker after a five-second delay, run it for five hours, and click every 50 milliseconds with the left mouse button:

```autohotkey
global clickerStartDelay := 5000
global clickerDuration := 18000000
global clickerInterval := 50
global clickerButton := "Left"
```

The corresponding `Values` and `Labels` arrays define the available tray menu presets. Keep each value aligned with its label. Custom numeric defaults are automatically added to the relevant menu if they are not already listed.

Settings selected in the tray apply to the current session. Restart NordCursor to restore the defaults defined in the script.

## Compatibility and behaviour

NordCursor uses relative mouse input rather than absolute screen coordinates. The effective movement distance can depend on Windows pointer settings, and some games or applications may ignore synthetic input.

Automatic movement pauses on physical user activity and resumes after the configured inactivity delay. The clicker continues independently until its working time expires or it is cancelled. Very short click intervals are subject to Windows and AutoHotkey timer precision.

While cursor monitoring is enabled, NordCursor uses `SetThreadExecutionState` to request that Windows keep the system and display awake. Pausing cursor monitoring or exiting the utility removes that request. This does not override system security policies, lock-screen requirements, or administrator settings.

## License

NordCursor is licensed under the [MIT License](LICENSE.txt).
