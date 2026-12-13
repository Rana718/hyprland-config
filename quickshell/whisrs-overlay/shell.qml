import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property string whisrsState: "idle"
    property bool isActive: whisrsState === "recording" || whisrsState === "transcribing"
    property var barHeights: [4, 4, 4, 4, 4]

    Process {
        id: statusProc
        command: ["whisrs", "status"]
        stdout: SplitParser {
            onRead: data => { root.whisrsState = data.trim() }
        }
    }

    Timer {
        interval: 300
        running: true
        repeat: true
        onTriggered: statusProc.running = true
    }

    Timer {
        interval: 80
        running: root.isActive
        repeat: true
        onTriggered: {
            root.barHeights = [
                Math.floor(Math.random() * 18) + 4,
                Math.floor(Math.random() * 18) + 4,
                Math.floor(Math.random() * 18) + 4,
                Math.floor(Math.random() * 18) + 4,
                Math.floor(Math.random() * 18) + 4
            ]
        }
    }

    PanelWindow {
        visible: root.isActive
        anchors.bottom: true
        margins.bottom: 32
        implicitWidth: 120
        implicitHeight: 48
        color: "transparent"
        exclusiveZone: -1

        Rectangle {
            anchors.centerIn: parent
            width: 120
            height: 48
            radius: 24
            color: "#cc1a1a2e"

            Row {
                anchors.centerIn: parent
                spacing: 5

                Repeater {
                    model: 5
                    delegate: Rectangle {
                        required property int index
                        width: 4
                        height: root.barHeights[index]
                        radius: 2
                        color: root.whisrsState === "transcribing" ? "#f5a97f" : "#cdd6f4"
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on height {
                            NumberAnimation { duration: 70; easing.type: Easing.InOutQuad }
                        }
                    }
                }
            }
        }
    }
}
