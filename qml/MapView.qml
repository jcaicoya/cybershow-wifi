import QtQuick

Item {
    id: root
    anchors.fill: parent

    // API: called from Main.qml when trafficEvent arrives
    function pulse(label, intensity) {
        // 1) Always animate first (never let logging break visuals)
        if (pulseLayer && pulseLayer.spawnPulse)
            pulseLayer.spawnPulse(intensity)

        // 2) Then log (guarded)
        if (timeline && timeline.addEvent) {
            timeline.addEvent("DESTINATION: " + String(label).toUpperCase())
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: "#1d2633"
        border.width: 1
        radius: 16
    }

    // Nodes
    Node {
        id: phone
        x: root.width * 0.18
        y: root.height * 0.58
        title: "PHONE"
        subtitle: "DEVICE_01"
    }

    Node {
        id: wifi
        x: root.width * 0.48
        y: root.height * 0.36
        title: "Wi-Fi"
        subtitle: "Free_WiFi_Show"
    }

    Node {
        id: internet
        x: root.width * 0.78
        y: root.height * 0.58
        title: "INTERNET"
        subtitle: "UPLINK"
    }

    // Links
    LinkLine { a: phone; b: wifi }
    LinkLine { a: wifi; b: internet }

    // Pulses
    PulseLayer {
        id: pulseLayer
        anchors.fill: parent
        a: phone
        b: wifi
        c: internet
    }

    // Timeline (right side)
    Timeline {
        id: timeline
        width: root.width * 0.33
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 18
        // NOTE: Timeline.qml no longer has maxItems; it uses maxChars internally.
    }

    Component.onCompleted: {
        if (timeline && timeline.addEvent)
            timeline.addEvent("CONTROL ROOM READY")
    }
}
