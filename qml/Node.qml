import QtQuick

Item {
    id: root
    property string title: ""
    property string subtitle: ""

    width: 260
    height: 120

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#0f1722"
        border.color: "#2a3a52"
        border.width: 2

        Rectangle {
            width: parent.width
            height: 6
            anchors.top: parent.top
            radius: 18
            color: "#2a3a52"
            opacity: 0.8
        }
    }

    // Content area with explicit geometry to avoid any overlap
    Column {
        id: content
        anchors.fill: parent
        anchors.margins: 14
        width: parent.width - 28
        spacing: 6

        Item { width: 1; height: 6 } // top breathing space

        Text {
            id: titleText
            width: content.width
            text: root.title
            color: "white"
            font.pixelSize: 28
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
            clip: true
        }

        Text {
            id: subText
            width: content.width
            text: root.subtitle
            color: "#93a4ba"
            font.pixelSize: 18
            font.bold: false
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
            clip: true
        }
    }
}
