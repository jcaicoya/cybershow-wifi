import QtQuick

Item {
    id: root
    property int maxChars: 12000

    function addEvent(txt) {
        const t = Qt.formatTime(new Date(), "hh:mm:ss")
        const line = t + "  " + txt + "\n"
        log.text = log.text + line

        // Trim by characters to avoid infinite growth
        if (log.text.length > maxChars) {
            log.text = log.text.slice(log.text.length - maxChars)
        }

        // Scroll to bottom
        flick.contentY = Math.max(0, flick.contentHeight - flick.height)
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: "#0f1722"
        border.color: "#2a3a52"
        border.width: 2
    }

    Text {
        text: "TIMELINE"
        color: "white"
        font.pixelSize: 22
        font.bold: true
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 16
    }

    Flickable {
        id: flick
        anchors.top: parent.top
        anchors.topMargin: 56
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        clip: true

        contentWidth: width
        contentHeight: log.paintedHeight

        TextEdit {
            id: log
            width: flick.width
            readOnly: true
            selectByMouse: false
            wrapMode: TextEdit.NoWrap
            color: "#c9d6e6"
            font.pixelSize: 18
            text: ""
        }
    }
}
