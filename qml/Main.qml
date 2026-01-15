import QtQuick
import QtQuick.Controls

ApplicationWindow {
    width: 800
    height: 600
    visible: true
    title: "Network Interfaces"

    ListView {
        anchors.fill: parent
        model: Backend.networkInterfaces
        delegate: Text {
            text: modelData
            font.pixelSize: 14
            padding: 5
        }
    }
}
