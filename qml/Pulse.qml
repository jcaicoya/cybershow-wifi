import QtQuick

Item {
    id: root
    property real startX: 0
    property real startY: 0
    property real midX: 0
    property real midY: 0
    property real endX: 0
    property real endY: 0
    property int intensity: 1

    // partícula
    Rectangle {
        id: dot
        width: 10 + intensity * 2
        height: width
        radius: width/2
        color: "white"
        opacity: 0.9
        x: root.startX - width/2
        y: root.startY - height/2

        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 3.0
            height: width
            radius: width/2
            color: "white"
            opacity: 0.15
        }
    }

    function start() {
        anim1.restart()
    }

    SequentialAnimation {
        id: anim1
        running: false

        ParallelAnimation {
            NumberAnimation { target: dot; property: "x"; to: root.midX - dot.width/2; duration: 260 + intensity*40; easing.type: Easing.InOutQuad }
            NumberAnimation { target: dot; property: "y"; to: root.midY - dot.height/2; duration: 260 + intensity*40; easing.type: Easing.InOutQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: dot; property: "x"; to: root.endX - dot.width/2; duration: 320 + intensity*60; easing.type: Easing.InOutQuad }
            NumberAnimation { target: dot; property: "y"; to: root.endY - dot.height/2; duration: 320 + intensity*60; easing.type: Easing.InOutQuad }
        }
        NumberAnimation { target: dot; property: "opacity"; to: 0.0; duration: 120 }
        ScriptAction { script: root.destroy() }
    }
}
