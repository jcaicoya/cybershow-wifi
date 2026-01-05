import QtQuick
import QtQuick.Window

Window {
    id: win
    width: 1920
    height: 1080
    visible: true
    visibility: Window.FullScreen
    color: "#0b0f14"
    title: "Control Room"

    // ---------- UI State ----------
    property string osdText: ""
    property bool helpVisible: false
    property bool quitting: false

    function showOsd(msg) {
        osdText = msg
        osdTimer.restart()
    }

    function requestQuit() {
        if (quitting) return;
        quitting = true;
        quitTimer.start();
    }

    Rectangle { anchors.fill: parent; color: "#0b0f14" }

    MapView {
        id: mapView
        anchors.fill: parent
        anchors.margins: 18
        anchors.topMargin: 86
    }

    // ---------- Header ----------
    Item {
        id: header
        height: 68
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 12

        Rectangle {
            anchors.fill: parent
            radius: 16
            color: "#0f1722"
            border.color: "#2a3a52"
            border.width: 2
            opacity: 0.95
        }

        Text {
            text: "FREE_WiFi_Show — CONTROL ROOM"
            color: "white"
            font.pixelSize: 28
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 18
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 18
            spacing: 12

            Text {
                text: "DEV: " + Backend.connectedDevices + "   DEST: " + Backend.destinations
                color: "#93a4ba"
                font.pixelSize: 16
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                id: testButton
                width: 86
                height: 40
                radius: 12
                color: "#1a2636"
                border.color: "#2a3a52"
                border.width: 2
                opacity: testMouse.containsMouse ? 1.0 : 0.25

                Text {
                    anchors.centerIn: parent
                    text: "TEST"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                MouseArea {
                    id: testMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        Backend.sendUdpTestBurst()
                        keyCatcher.forceActiveFocus()
                    }
                }
            }

            Rectangle {
                id: exitButton
                width: 72
                height: 40
                radius: 12
                color: "#3a1f1f"
                border.color: "#a84848"
                border.width: 2
                opacity: exitMouse.containsMouse ? 1.0 : 0.25

                Text {
                    anchors.centerIn: parent
                    text: "EXIT"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                MouseArea {
                    id: exitMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: requestQuit()
                }
            }
        }
    }

    // ---------- OSD ----------
    Rectangle {
        id: osd
        visible: osdText.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: header.bottom
        anchors.topMargin: 10
        radius: 14
        color: "#0f1722"
        border.color: "#2a3a52"
        border.width: 2
        opacity: 0.95

        Text {
            id: osdLabel
            text: osdText
            color: "#c9d6e6"
            font.pixelSize: 18
            font.bold: true
            anchors.margins: 12
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        width: Math.min(parent.width * 0.72, osdLabel.implicitWidth + 48)
        height: osdLabel.implicitHeight + 24
    }

    Timer {
        id: osdTimer
        interval: 1800
        repeat: false
        onTriggered: osdText = ""
    }

    // ---------- Fade-out on quit ----------
    Rectangle {
        id: fade
        anchors.fill: parent
        color: "black"
        opacity: quitting ? 1.0 : 0.0
        visible: opacity > 0.0
        z: 9999
        Behavior on opacity { NumberAnimation { duration: 900 } }
    }

    Timer {
        id: quitTimer
        interval: 950
        repeat: false
        onTriggered: Qt.quit()
    }

    // ---------- Help overlay (optional) ----------
    Rectangle {
        visible: helpVisible
        anchors.fill: parent
        color: "black"
        opacity: 0.72

        Rectangle {
            width: parent.width * 0.58
            height: parent.height * 0.45
            anchors.centerIn: parent
            radius: 18
            color: "#0f1722"
            border.color: "#2a3a52"
            border.width: 2
            opacity: 0.98

            Column {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 14

                Text {
                    text: "OPERATOR KEYS"
                    color: "white"
                    font.pixelSize: 28
                    font.bold: true
                }

                Text {
                    text:
                        "R    Reset\n" +
                        "B    Boost (2.5s)\n" +
                        "F1   Toggle help\n" +
                        "ESC  Quit"
                    color: "#c9d6e6"
                    font.pixelSize: 20
                    lineHeight: 1.25
                }
            }
        }

        MouseArea { anchors.fill: parent; onClicked: helpVisible = false }
    }

    // ---------- Backend -> UI ----------
    Connections {
        target: Backend
        function onTrafficEvent(label, intensity) {
            if (mapView && mapView.pulse) mapView.pulse(label, intensity)
        }
        function onToast(msg) { showOsd(String(msg)) }
    }

    // ---------- Key catcher (focus-safe) ----------
    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.onPressed: (e) => {
            switch (e.key) {
            case Qt.Key_R:
                Backend.resetShow()
                showOsd("RESET")
                e.accepted = true
                break
            case Qt.Key_B:
                Backend.boost()
                e.accepted = true
                break
            case Qt.Key_F1:
                helpVisible = !helpVisible
                e.accepted = true
                break
            case Qt.Key_Escape:
                requestQuit()
                e.accepted = true
                break
            case Qt.Key_T:
                Backend.sendUdpTestBurst()
                e.accepted = true
                break
            }
        }
    }

    Component.onCompleted: {
        win.requestActivate()
        keyCatcher.forceActiveFocus()
        showOsd("LIVE")
    }
}
