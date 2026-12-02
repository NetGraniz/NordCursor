#Requires AutoHotkey v2.0
#SingleInstance Force

; NordCursor — native system tray controls.
InstallKeybdHook true, true
InstallMouseHook true, true
CoordMode "Mouse", "Screen"

global idleDelay := 30000
global idleValues := [15000, 30000, 60000, 300000]
global idleLabels := ["15 sec", "30 sec", "1 min", "5 min"]
global idleIndex := 2
global radius := 5
global radiusValues := [1, 5, 20]
global radiusLabels := ["1 px", "5 px", "20 px"]
global radiusIndex := 2
global speedIndex := 1
global speedLabels := ["Smooth", "Normal", "Fast"]
global speedSteps := [0.09, 0.15, 0.24]
global angle := 0.0
global centerX := 0
global centerY := 0
global lastAutoX := 0
global lastAutoY := 0
global enabledAt := A_TickCount
global lastPhysicalInput := A_TickCount
global isEnabled := true
global isMoving := false

OnExit CleanUp

; Keep the custom icon optional when running a standalone script.
if FileExist(A_ScriptDir "\NordCursor.ico")
    try TraySetIcon(A_ScriptDir "\NordCursor.ico")

A_TrayMenu.Delete()
A_TrayMenu.Add("Pause", Toggle)
A_TrayMenu.Add()
A_TrayMenu.Add("Start after inactivity", BuildChoiceMenu("idle", idleLabels, idleIndex))
A_TrayMenu.Add("Movement radius", BuildChoiceMenu("radius", radiusLabels, radiusIndex))
A_TrayMenu.Add("Speed", BuildChoiceMenu("speed", speedLabels, speedIndex))
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", ExitApplication)

SetStatus("Waiting for inactivity")
SetExecutionState(true)
SetTimer CheckIdle, 40

; ---------- Native tray menu ----------

BuildChoiceMenu(kind, labels, selected) {
    choices := Menu()
    for label in labels
        choices.Add(label, SelectSetting.Bind(kind), "+Radio")
    choices.Check(labels[selected])
    return choices
}

SelectSetting(kind, itemName, idx, menuObj) {
    global idleIndex, idleValues, idleDelay, radiusIndex, radiusValues, radius
    global speedIndex, enabledAt, lastPhysicalInput
    global idleLabels, radiusLabels, speedLabels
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
    }
    for i, label in labels {
        if i = idx
            menuObj.Check(label)
        else
            menuObj.Uncheck(label)
    }
}

ExitApplication(*) {
    ExitApp()
}

; ---------- Original cursor movement and power handling ----------

Toggle(*) {
    global isEnabled, enabledAt
    isEnabled := !isEnabled
    StopMoving()
    if isEnabled {
        enabledAt := A_TickCount
        SetExecutionState(true)
        SetStatus("Waiting for inactivity")
    } else {
        SetExecutionState(false)
        SetStatus("Paused")
    }
    A_TrayMenu.Rename(isEnabled ? "Resume" : "Pause", isEnabled ? "Pause" : "Resume")
}

CheckIdle() {
    global idleDelay, angle, centerX, centerY, lastAutoX, lastAutoY
    global enabledAt, lastPhysicalInput, isEnabled, isMoving
    if !isEnabled
        return
    physicalIdle := Min(A_TimeIdlePhysical, A_TickCount - lastPhysicalInput)
    if physicalIdle < idleDelay {
        StopMoving()
        return
    }
    if A_TickCount - enabledAt < idleDelay
        return
    if !isMoving {
        MouseGetPos &centerX, &centerY
        lastAutoX := centerX
        lastAutoY := centerY
        angle := 0.0
        isMoving := true
        SetStatus("Moving cursor")
        SetTimer MoveCursor, 40
    }
}

MoveCursor() {
    global idleDelay, radius, angle, centerX, centerY, lastAutoX, lastAutoY
    global lastPhysicalInput, isEnabled, isMoving, speedIndex, speedSteps
    if !isEnabled || !isMoving || A_TickCount - lastPhysicalInput < idleDelay
        return
    MouseGetPos &currentX, &currentY
    if currentX != lastAutoX || currentY != lastAutoY {
        lastPhysicalInput := A_TickCount
        StopMoving()
        return
    }
    angle += speedSteps[speedIndex]
    lastAutoX := Round(centerX + radius * Cos(angle))
    lastAutoY := Round(centerY + radius * Sin(angle))
    MouseMove lastAutoX, lastAutoY, 0
}

StopMoving() {
    global isMoving, isEnabled
    SetTimer MoveCursor, 0
    if isMoving {
        isMoving := false
        if isEnabled
            SetStatus("Waiting for inactivity")
    }
}

SetStatus(title) {
    A_IconTip := "NordCursor - " title
}

SetExecutionState(enable) {
    flags := enable ? 0x80000003 : 0x80000000
    DllCall("Kernel32\SetThreadExecutionState", "UInt", flags, "UInt")
}

CleanUp(*) {
    SetTimer CheckIdle, 0
    SetTimer MoveCursor, 0
    SetExecutionState(false)
}
