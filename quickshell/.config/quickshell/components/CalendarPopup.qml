pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

PopupWindow {
    id: root

    required property var anchorItem
    property date today: new Date()
    // Let the middle of the visible weeks determine the heading and arrow targets.
    readonly property date viewDate: weeks.dateAt(weeks.topIndex + weeks.visibleWeeks / 2)
    readonly property var weekdays: ["月", "火", "水", "木", "金", "土", "日"]
    readonly property int dayWidth: 36

    implicitWidth: 294
    implicitHeight: 300
    color: "transparent"
    grabFocus: true

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.top: 5

    function stepMonth(delta, from = viewDate) {
        const first = new Date(from.getFullYear(), from.getMonth() + delta, 1)
        // Start on the Monday of the week containing the first of the month.
        first.setDate(1 - (first.getDay() + 6) % 7)
        weeks.startAt(first)
    }

    function resetToToday() {
        today = new Date()
        stepMonth(0, today)
    }

    onVisibleChanged: if (visible) resetToToday()

    Rectangle {
        anchors.fill: parent
        radius: 9
        color: "#10131c"
        border.width: 1
        border.color: "#ff6b9d"

        Column {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 7

            Item {
                width: parent.width
                height: 28

                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDate(root.viewDate, "yyyy年 M月")
                    color: "#f0e6eb"
                    font.family: "Comic Code Ligatures"
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "‹"
                    color: "#ff6b9d"
                    font.pixelSize: 23
                    MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: root.stepMonth(-1) }
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "›"
                    color: "#ff6b9d"
                    font.pixelSize: 23
                    MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: root.stepMonth(1) }
                }
            }

            Row {
                id: weekdayRow
                spacing: 3

                Repeater {
                    model: root.weekdays
                    Text {
                        required property string modelData
                        width: root.dayWidth
                        height: 21
                        text: modelData
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: modelData === "日" ? "#ff6b9d" : (modelData === "土" ? "#7aa2f7" : "#a99da5")
                        font.family: "Comic Code Ligatures"
                        font.pixelSize: 10
                    }
                }
            }

            ListView {
                id: weeks

                readonly property int visibleWeeks: 6
                readonly property int weekHeight: 32
                readonly property int homeIndex: 520
                readonly property int topIndex: Math.round((contentY - originY) / weekHeight)
                property date homeMonday: root.today

                width: parent.width
                height: visibleWeeks * weekHeight
                clip: true
                model: 2 * homeIndex + visibleWeeks
                reuseItems: true
                snapMode: ListView.SnapToItem
                boundsBehavior: Flickable.StopAtBounds

                function dateAt(week, day = 0) {
                    const date = new Date(homeMonday)
                    date.setDate(date.getDate() + (week - homeIndex) * 7 + day)
                    return date
                }

                function startAt(monday) {
                    cancelFlick()
                    homeMonday = monday
                    positionViewAtIndex(homeIndex, ListView.Beginning)
                }

                // Recenter between gestures without changing the visible dates.
                onMovementEnded: {
                    if (Math.abs(topIndex - homeIndex) > homeIndex / 2)
                        startAt(dateAt(topIndex))
                }

                delegate: Row {
                    id: week
                    required property int index
                    height: weeks.weekHeight
                    spacing: weekdayRow.spacing

                    Repeater {
                        model: 7
                        Rectangle {
                            id: cell
                            required property int index
                            readonly property date day: weeks.dateAt(week.index, index)
                            readonly property bool isFirst: day.getDate() === 1
                            readonly property bool isToday: day.toDateString() === root.today.toDateString()
                            readonly property bool inMonth: day.getMonth() === root.viewDate.getMonth()

                            width: root.dayWidth
                            height: 29
                            radius: 7
                            color: isToday ? "#ff6b9d" : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: cell.isFirst ? Qt.formatDate(cell.day, "M月d") : cell.day.getDate()
                                color: cell.isToday ? "#0a0e18" : cell.isFirst ? "#ff6b9d"
                                      : cell.inMonth ? "#f0e6eb" : "#a99da5"
                                font.family: "Comic Code Ligatures"
                                font.pixelSize: cell.isFirst ? 10 : 11
                                font.bold: cell.isToday || cell.isFirst
                            }
                        }
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "今日に戻る"
                color: "#a99da5"
                font.family: "Comic Code Ligatures"
                font.pixelSize: 10
                MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: root.resetToToday() }
            }
        }
    }
}
