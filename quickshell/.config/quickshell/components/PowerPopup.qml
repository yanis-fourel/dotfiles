import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Io
import Quickshell.Hyprland

PopupWindow {
    id: root
    required property var anchorItem
    required property PowerStatus power
    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property real hz: monitor?.lastIpcObject.refreshRate ?? 0
    readonly property string gpu: nvidia.output === "suspended" ? "Sleeping"
        : nvidia.output === "active" ? "Awake" : nvidia.output
    readonly property color accent: power.low ? "#ff5370" : "#ff6b9d"

    implicitWidth: 380
    implicitHeight: content.implicitHeight + 32
    color: "transparent"
    grabFocus: true
    anchor.item: anchorItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.top: 5

    // UPower updates slowly. Sample only while open; keep its aggregate for multiple batteries.
    readonly property string batteryName: power.batteries.length === 1 ? power.batteries[0].nativePath : ""
    readonly property real watts: batteryInfo.loaded ? sampleWatts(batteryInfo.text()) : power.watts

    function sampleWatts(data: string): real {
        const microwatts = data.match(/^POWER_SUPPLY_POWER_NOW=(-?\d+)$/m)
        if (microwatts) return Math.abs(Number(microwatts[1])) / 1e6
        const microamps = data.match(/^POWER_SUPPLY_CURRENT_NOW=(-?\d+)$/m)
        const microvolts = data.match(/^POWER_SUPPLY_VOLTAGE_NOW=(\d+)$/m)
        return microamps && microvolts ? Math.abs(Number(microamps[1])) * Number(microvolts[1]) / 1e12 : power.watts
    }

    FileView {
        id: batteryInfo
        path: root.visible && root.batteryName ? "/sys/class/power_supply/" + root.batteryName + "/uevent" : ""
        printErrors: false
    }
    Timer {
        running: batteryInfo.path !== ""
        interval: 3000
        repeat: true
        onTriggered: batteryInfo.reload()
    }

    StatusCommand {
        id: nvidia
        enabled: root.visible
        interval: 3000
        // Passive read, no nvidia-smi. No tile if the driver isn't present.
        command: ["sh", "-c", "cat /sys/bus/pci/drivers/nvidia/*/power/runtime_status 2>/dev/null | head -n1"]
    }

    // Only the service's reply changes the highlighted profile.
    Timer {
        id: verify
        property int requested
        interval: 4000
        onTriggered: {
            Hyprland.refreshMonitors()
            failure.visible = PowerProfiles.profile !== requested
        }
    }
    onVisibleChanged: {
        if (visible) Hyprland.refreshMonitors()
        verify.stop()
        failure.visible = false
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#10131c"
        border.color: root.accent

        Column {
            id: content
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 12

            Item {
                width: parent.width
                height: 24
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.power.emoji + "  " + root.power.profileName
                    font.pixelSize: 16; font.bold: true; color: root.accent
                }
                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: UPower.onBattery ? "On battery" : "Plugged in"
                    font.pixelSize: 12; color: "#cbbdc9"
                }
            }

            Rectangle {
                width: parent.width
                height: 85
                radius: 8
                color: "#1d1926"
                Text {
                    x: 12; y: 9
                    text: root.power.present ? root.power.percent + "%" : "—"
                    font.pixelSize: 26; font.bold: true; color: "#f0e6eb"
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: 15
                    text: root.power.estimate
                    color: root.accent; font.pixelSize: 14; font.bold: true
                }
                Rectangle {
                    x: 12; y: 46; width: parent.width - 24; height: 6; radius: 3
                    color: "#3b3040"
                    Rectangle {
                        height: parent.height; radius: 3
                        width: parent.width * Math.max(0, root.power.percent) / 100
                        color: root.accent
                    }
                }
                Text {
                    x: 12; y: 60
                    text: root.power.present ? root.power.battery.energy.toFixed(1) + " / "
                          + root.power.battery.energyCapacity.toFixed(1) + " Wh" : ""
                    color: "#cbbdc9"; font.pixelSize: 11
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: 60
                    text: root.power.physical ? "Health  " + root.power.physical.healthPercentage.toFixed(1) + "%" : ""
                    color: "#cbbdc9"; font.pixelSize: 11
                }
            }

            Row {
                width: parent.width
                spacing: 8
                Repeater {
                    id: readings
                    model: [
                        {label: root.power.charging ? "Charge rate" : "Battery draw",
                         value: (root.power.charging || root.power.discharging) && root.watts > 0
                                ? root.watts.toFixed(1) + " W" : "—"},
                        {label: "Display", value: root.hz ? Math.round(root.hz) + " Hz" : "—"},
                        {label: "NVIDIA", value: root.gpu}
                    ].filter(item => item.value)
                    Rectangle {
                        required property var modelData
                        width: (parent.width + 8) / readings.count - 8
                        height: 58
                        radius: 7
                        color: "#191620"
                        border.color: "#302735"
                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: "#b9acb5"; font.pixelSize: 11 }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.value; color: "#f0e6eb"; font.pixelSize: 14; font.bold: true }
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8
                Repeater {
                    model: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                    Rectangle {
                        id: button
                        required property int modelData
                        readonly property bool selected: PowerProfiles.profile === modelData
                        enabled: modelData !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                        opacity: enabled ? 1 : 0.45
                        width: (parent.width - 16) / 3
                        height: 32
                        radius: 6
                        color: selected ? root.accent : mouse.containsMouse ? "#392536" : "#211c29"
                        Text {
                            anchors.centerIn: parent
                            text: root.power.nameFor(button.modelData)
                            color: button.selected ? "#10131c" : "#f0e6eb"
                            font.pixelSize: 12; font.bold: button.selected
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                failure.visible = false
                                verify.requested = button.modelData
                                PowerProfiles.profile = button.modelData
                                verify.restart()
                            }
                        }
                    }
                }
            }
            Text {
                id: failure
                visible: false
                width: parent.width
                text: "Profile not applied. Check tlp-pd and permissions."
                color: "#ffb366"; font.pixelSize: 12; wrapMode: Text.Wrap
            }
        }
    }
}
