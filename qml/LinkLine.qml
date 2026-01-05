import QtQuick

Item {
    id: root
    property Item a
    property Item b

    anchors.fill: parent

    Canvas {
        anchors.fill: parent
        onPaint: {
            if (!root.a || !root.b) return;
            const ctx = getContext("2d");
            ctx.clearRect(0,0,width,height);

            const ax = root.a.x + root.a.width/2;
            const ay = root.a.y + root.a.height/2;
            const bx = root.b.x + root.b.width/2;
            const by = root.b.y + root.b.height/2;

            ctx.beginPath();
            ctx.moveTo(ax, ay);
            ctx.lineTo(bx, by);
            ctx.lineWidth = 3;
            ctx.strokeStyle = "rgba(90, 120, 160, 0.45)";
            ctx.stroke();
        }

        Connections {
            target: root
            function onAChanged() { parent.requestPaint() }
            function onBChanged() { parent.requestPaint() }
        }

        Timer {
            interval: 60
            running: true
            repeat: true
            onTriggered: parent.requestPaint()
        }
    }
}
