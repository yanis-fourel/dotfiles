import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower

// One instance per session, not per screen. TLP alone maps power source to
// profile. A manual profile change has exactly the same desktop effects.
Scope {
    id: root

    readonly property var battery: UPower.displayDevice
    readonly property bool present: battery.ready && battery.isPresent && battery.isLaptopBattery
    readonly property int percent: present ? Math.round(battery.percentage * 100) : -1
    readonly property var batteries: UPower.devices.values.filter(d => d.ready && d.isLaptopBattery && d.isPresent)
    readonly property var physical: batteries.find(d => d.healthSupported)
    readonly property bool discharging: present && battery.state === UPowerDeviceState.Discharging
    readonly property bool charging: present && battery.state === UPowerDeviceState.Charging
    readonly property bool low: discharging && battery.percentage < 0.10
    readonly property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property string desktopProfile: saver ? "saver" : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced"
    readonly property string emoji: saver ? "🍃" : desktopProfile === "performance" ? "⚡" : "⚖️"
    function nameFor(profile) {
        return profile === PowerProfile.PowerSaver ? "Power saver" : PowerProfile.toString(profile)
    }
    readonly property string profileName: nameFor(PowerProfiles.profile)
    readonly property string label: emoji + (present ? (discharging ? " 󰂎 " : " 󰂄 ") + percent + "%" : "")
    readonly property real watts: present ? Math.abs(battery.changeRate) : 0
    readonly property string estimate: {
        if (!present) return "No battery"
        if (!charging && !discharging) return UPowerDeviceState.toString(battery.state)
        const seconds = charging ? battery.timeToFull : battery.timeToEmpty
        if (!(seconds > 0)) return "Estimating…"
        const minutes = Math.max(1, Math.round(seconds / 60))
        const time = (minutes >= 60 ? Math.floor(minutes / 60) + "h " : "") + minutes % 60 + "m"
        return time + (charging ? " to full" : " remaining")
    }

    onLowChanged: {
        if (low)
            Quickshell.execDetached(["notify-send", "-u", "critical", "Low battery", "Less than 10% remaining. Connect the charger."])
        else if (battery.state === UPowerDeviceState.Charging)
            Quickshell.execDetached(["notify-send", "Charger connected"])
    }

    // Reloading the bar or the monitor config must not undo a manual adjustment.
    PersistentProperties {
        id: state
        reloadableId: "laptop-power"
        property string lastProfile: ""
    }
    onDesktopProfileChanged: sync.restart()
    onPresentChanged: sync.restart()
    Component.onCompleted: sync.restart()
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded" && root.saver) sync.restart()
        }
    }
    Timer {
        id: sync
        interval: 300
        onTriggered: {
            if (!root.present) return
            const changed = state.lastProfile !== root.desktopProfile
            state.lastProfile = root.desktopProfile
            Quickshell.execDetached(["hyprctl", "-r", "eval",
                'if applyLaptopProfile then applyLaptopProfile("' + root.desktopProfile + '", ' + changed + ') end'])
        }
    }
}
