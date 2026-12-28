
#Requires AutoHotkey v2.0
#SingleInstance Force

; ==========================================
; NordCursor
; Cursor movement + Mouse clicker
; AutoHotkey v2.0
; ==========================================

InstallKeybdHook(true, true)
InstallMouseHook(true, true)

; ==========================================
; CURSOR SETTINGS
; ==========================================

; Defaults (milliseconds, pixels).
global idleDelay := 5000
global radius := 50
global speedIndex := 1

global idleValues := [1000, 5000, 15000, 30000, 60000, 300000]
global idleLabels := ["1 sec", "5 sec", "15 sec", "30 sec", "1 min", "5 min"]
global idleIndex := EnsureChoice(idleValues, idleLabels, idleDelay, "ms")

global radiusValues := [1, 50, 100, 150, 200]
global radiusLabels := ["1 px", "50 px", "100 px", "150 px", "200 px"]
global radiusIndex := EnsureChoice(radiusValues, radiusLabels, radius, "px")

global speedLabels := ["Smooth", "Normal", "Fast"]
global speedSteps := [0.09, 0.15, 0.24]

global angle := 0.0
global lastOffsetX := 0
global lastOffsetY := 0

global enabledAt := A_TickCount
global lastPhysicalInput := A_TickCount
global isEnabled := true
global isMoving := false
global movementFailed := false

; ==========================================
; CLICKER SETTINGS
; ==========================================

global clickerButton := "Left" ; Left or Right

global clickerStartDelay := 5000
global clickerStartValues := [0, 5000, 10000, 30000, 60000]
global clickerStartLabels := ["Immediately", "5 sec", "10 sec", "30 sec", "60 sec"]
global clickerStartIndex := EnsureChoice(clickerStartValues, clickerStartLabels, clickerStartDelay, "ms")

global clickerDuration := 60000
global clickerDurationValues := [10000, 30000, 60000, 300000, 18000000]
global clickerDurationLabels := ["10 sec", "30 sec", "1 min", "5 min", "5 h"]
global clickerDurationIndex := EnsureChoice(clickerDurationValues, clickerDurationLabels, clickerDuration, "ms")

global clickerInterval := 1
global clickerIntervalValues := [1, 50, 1000, 2000, 2500]
global clickerIntervalLabels := ["1 ms", "50 ms", "1000 ms", "2000 ms", "2500 ms"]
global clickerIntervalIndex := EnsureChoice(clickerIntervalValues, clickerIntervalLabels, clickerInterval, "ms")

global clickerPending := false
global clickerRunning := false

; Menu references
global buttonMenu := ""
global clickerMenu := ""

; ==========================================
; INITIALIZATION
; ==========================================

OnExit(CleanUp)

if FileExist(A_ScriptDir "\NordCursor.ico")
    TraySetIcon(A_ScriptDir "\NordCursor.ico")

; ==========================================
; SYSTEM TRAY
; ==========================================

A_TrayMenu.Delete()

A_TrayMenu.Add("Pause", Toggle)
A_TrayMenu.Add()

A_TrayMenu.Add(
    "Start after inactivity",
    BuildChoiceMenu("idle", idleLabels, idleIndex)
)

A_TrayMenu.Add(
    "Movement radius",
    BuildChoiceMenu("radius", radiusLabels, radiusIndex)
)

A_TrayMenu.Add(
    "Speed",
    BuildChoiceMenu("speed", speedLabels, speedIndex)
)

A_TrayMenu.Add()

; ---------- CLICKER MENU ----------

clickerMenu := Menu()

clickerMenu.Add("Start clicker", StartClicker)
clickerMenu.Add("Cancel clicker (F8)", CancelClicker)
clickerMenu.Add()

clickerMenu.Add(
    "Start delay",
    BuildClickerChoiceMenu(
        "start",
        clickerStartLabels,
        clickerStartIndex
    )
)

clickerMenu.Add(
    "Working time",
    BuildClickerChoiceMenu(
        "duration",
        clickerDurationLabels,
        clickerDurationIndex
    )
)

clickerMenu.Add(
    "Interval between clicks",
    BuildClickerChoiceMenu(
        "interval",
        clickerIntervalLabels,
        clickerIntervalIndex
    )
)

clickerMenu.Add()

buttonMenu := Menu()

buttonMenu.Add(
    "Left button (LMB)",
    SelectClickerButton.Bind("Left"),
    "+Radio"
)

buttonMenu.Add(
    "Right button (RMB)",
    SelectClickerButton.Bind("Right"),
    "+Radio"
)

buttonMenu.Check(clickerButton = "Right" ? "Right button (RMB)" : "Left button (LMB)")

clickerMenu.Add("Mouse button", buttonMenu)

A_TrayMenu.Add("Mouse clicker", clickerMenu)

A_TrayMenu.Add()
A_TrayMenu.Add("Exit", ExitApplication)

; ==========================================
; START
; ==========================================

RefreshStatus()
SetExecutionState(true)
SetTimer(CheckIdle, 40)

; ==========================================
; CURSOR MENU FUNCTIONS
; ==========================================

; If a default is not a preset, show it as an additional checked menu item.
EnsureChoice(values, labels, selected, unit) {
    for i, value in values {
        if value = selected
            return i
    }

    values.Push(selected)
    labels.Push(selected " " unit)
    return values.Length
}

BuildChoiceMenu(kind, labels, selected) {
    choices := Menu()

    for label in labels
        choices.Add(label, SelectSetting.Bind(kind), "+Radio")

    choices.Check(labels[selected])
    return choices
}

SelectSetting(kind, itemName, idx, menuObj) {
    global idleIndex, idleValues, idleDelay, idleLabels
    global radiusIndex, radiusValues, radius, radiusLabels
    global speedIndex, speedLabels
    global enabledAt, lastPhysicalInput

    switch kind {
        case "idle":
            labels := idleLabels
            idleIndex := idx
            idleDelay := idleValues[idx]
            enabledAt := A_TickCount
            lastPhysicalInput := A_TickCount
            StopMoving()

        case "radius":
            labels := radiusLabels
            radiusIndex := idx
            radius := radiusValues[idx]
            lastPhysicalInput := A_TickCount
            StopMoving()

        case "speed":
            labels := speedLabels
            speedIndex := idx

        default:
            return
    }

    for i, label in labels {
        if i = idx
            menuObj.Check(label)
        else
            menuObj.Uncheck(label)
    }
}

; ==========================================
; CLICKER MENU FUNCTIONS
; ==========================================

BuildClickerChoiceMenu(kind, labels, selected) {
    choices := Menu()

    for label in labels
        choices.Add(
            label,
            SelectClickerSetting.Bind(kind),
            "+Radio"
        )

    choices.Check(labels[selected])
    return choices
}

SelectClickerSetting(kind, itemName, idx, menuObj) {
    global clickerStartIndex, clickerStartLabels, clickerStartValues, clickerStartDelay
    global clickerDurationIndex, clickerDurationLabels, clickerDurationValues, clickerDuration
    global clickerIntervalIndex, clickerIntervalLabels, clickerIntervalValues, clickerInterval

    switch kind {
        case "start":
            labels := clickerStartLabels
            clickerStartIndex := idx
            clickerStartDelay := clickerStartValues[idx]

        case "duration":
            labels := clickerDurationLabels
            clickerDurationIndex := idx
            clickerDuration := clickerDurationValues[idx]

        case "interval":
            labels := clickerIntervalLabels
            clickerIntervalIndex := idx
            clickerInterval := clickerIntervalValues[idx]

        default:
            return
    }

    for i, label in labels {
        if i = idx
            menuObj.Check(label)
        else
            menuObj.Uncheck(label)
    }
}

SelectClickerButton(button, *) {
    global clickerButton, buttonMenu

    clickerButton := button

    if button = "Left" {
        buttonMenu.Check("Left button (LMB)")
        buttonMenu.Uncheck("Right button (RMB)")
    } else {
        buttonMenu.Check("Right button (RMB)")
        buttonMenu.Uncheck("Left button (LMB)")
    }
}

; ==========================================
; CLICKER ENGINE
; ==========================================

StartClicker(*) {
    global clickerPending, clickerRunning
    global clickerStartDelay

    Critical("On")

    if clickerPending || clickerRunning
        return

    clickerPending := true

    delay := clickerStartDelay

    if delay = 0 {
        BeginClicker()
    } else {
        RefreshStatus()
        SetTimer(BeginClicker, -delay)
    }
}

BeginClicker() {
    global clickerPending, clickerRunning
    global clickerDuration, clickerInterval

    Critical("On")

    if !clickerPending
        return

    clickerPending := false
    clickerRunning := true

    RefreshStatus()

    ; Schedule automatic stop
    duration := clickerDuration
    SetTimer(FinishClicker, -duration)

    ; Register the repeat timer before the first click, so cancellation
    ; cannot accidentally re-enable it after the first click.
    SetTimer(ClickerTick, clickerInterval)
    ClickerTick()
}

ClickerTick() {
    global clickerRunning, clickerButton

    if !clickerRunning
        return

    Click(clickerButton)
}

FinishClicker(*) {
    global clickerPending, clickerRunning

    Critical("On")

    clickerPending := false
    clickerRunning := false

    SetTimer(ClickerTick, 0)
    SetTimer(FinishClicker, 0)
    SetTimer(BeginClicker, 0)

    RefreshStatus()
}

CancelClicker(*) {
    global clickerPending, clickerRunning

    Critical("On")

    if !clickerPending && !clickerRunning
        return

    clickerPending := false
    clickerRunning := false

    SetTimer(ClickerTick, 0)
    SetTimer(FinishClicker, 0)
    SetTimer(BeginClicker, 0)

    RefreshStatus()
}

; F8 - immediate cancellation
F8::CancelClicker()

; ==========================================
; APPLICATION CONTROLS
; ==========================================

ExitApplication(*) {
    ExitApp()
}

Toggle(*) {
    global isEnabled, enabledAt

    isEnabled := !isEnabled

    StopMoving()

    if isEnabled {
        enabledAt := A_TickCount
        SetExecutionState(true)
    } else {
        SetExecutionState(false)
    }

    RefreshStatus()
    A_TrayMenu.Rename(
        isEnabled ? "Resume" : "Pause",
        isEnabled ? "Pause" : "Resume"
    )
}

; ==========================================
; ORIGINAL CURSOR MOVEMENT
; ==========================================

CheckIdle() {
    global idleDelay, radius, angle
    global lastOffsetX, lastOffsetY
    global enabledAt, lastPhysicalInput
    global isEnabled, isMoving, movementFailed

    if !isEnabled
        return

    ; Only physical input pauses cursor movement; the clicker is independent.
    physicalIdle := Min(A_TimeIdlePhysical, A_TickCount - lastPhysicalInput)

    if physicalIdle < idleDelay {
        StopMoving()
        return
    }

    if A_TickCount - enabledAt < idleDelay
        return

    if !isMoving {
        angle := 0.0
        lastOffsetX := radius
        lastOffsetY := 0
        isMoving := true
        movementFailed := false

        RefreshStatus()
        SetTimer(MoveCursor, 40)
    }
}

MoveCursor() {
    global idleDelay, radius, angle
    global lastOffsetX, lastOffsetY
    global lastPhysicalInput, isEnabled, isMoving
    global speedIndex, speedSteps, movementFailed

    if !isEnabled || !isMoving
        return

    ; The physical input hooks distinguish user activity from synthetic input.
    ; Comparing the current cursor position to its last position is unreliable
    ; in windows that recenter or confine the cursor.
    if Min(A_TimeIdlePhysical, A_TickCount - lastPhysicalInput) < idleDelay {
        StopMoving()
        return
    }

    nextAngle := Mod(angle + speedSteps[speedIndex], 2 * ACos(-1))
    offsetX := Round(radius * Cos(nextAngle))
    offsetY := Round(radius * Sin(nextAngle))

    ; Send incremental movement instead of targeting screen coordinates.
    dx := offsetX - lastOffsetX
    dy := offsetY - lastOffsetY

    if (dx != 0 || dy != 0) && !MoveRelative(dx, dy) {
        if !movementFailed {
            movementFailed := true
            RefreshStatus()
        }
        return
    }

    if movementFailed {
        movementFailed := false
        RefreshStatus()
    }

    angle := nextAngle
    lastOffsetX := offsetX
    lastOffsetY := offsetY
}

MoveRelative(dx, dy) {
    ; Windows INPUT: 40 bytes on x64, 28 bytes on x86.
    ; A zero-initialized INPUT has type INPUT_MOUSE (0).
    input := Buffer(A_PtrSize = 8 ? 40 : 28, 0)
    offset := A_PtrSize = 8 ? 8 : 4

    ; MOUSEINPUT: dx, dy, mouseData, dwFlags (MOUSEEVENTF_MOVE).
    NumPut("Int", dx, "Int", dy, "UInt", 0, "UInt", 0x0001, input, offset)

    return DllCall("User32\SendInput",
        "UInt", 1,
        "Ptr", input.Ptr,
        "Int", input.Size,
        "UInt") = 1
}

StopMoving() {
    global isMoving, movementFailed

    SetTimer(MoveCursor, 0)

    if isMoving {
        isMoving := false
        movementFailed := false
        RefreshStatus()
    }
}

; ==========================================
; SYSTEM
; ==========================================

RefreshStatus() {
    global isEnabled, isMoving, movementFailed
    global clickerPending, clickerRunning

    if !isEnabled
        title := "Movement paused"
    else if !isMoving
        title := "Waiting for inactivity"
    else if movementFailed
        title := "Relative movement unavailable"
    else
        title := "Moving cursor"

    if clickerPending
        title .= " | Clicker starting"
    else if clickerRunning
        title .= " | Clicker running"

    tip := "NordCursor - " title
    if A_IconTip != tip
        A_IconTip := tip
}

SetExecutionState(enable) {
    flags := enable ? 0x80000003 : 0x80000000

    DllCall(
        "Kernel32\SetThreadExecutionState",
        "UInt", flags,
        "UInt"
    )
}

CleanUp(*) {
    SetTimer(CheckIdle, 0)
    SetTimer(MoveCursor, 0)
    SetTimer(ClickerTick, 0)
    SetTimer(FinishClicker, 0)
    SetTimer(BeginClicker, 0)

    SetExecutionState(false)
}
