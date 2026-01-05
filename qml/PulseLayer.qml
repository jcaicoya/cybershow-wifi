import QtQuick

Item {
    id: root
    property Item a
    property Item b
    property Item c

    function spawnPulse(intensity) {
        if (!a || !b || !c) return;

        // Un pulso recorre PHONE->WiFi->INTERNET
        const p = pulseComponent.createObject(root, {
            "startX": a.x + a.width/2,
            "startY": a.y + a.height/2,
            "midX":   b.x + b.width/2,
            "midY":   b.y + b.height/2,
            "endX":   c.x + c.width/2,
            "endY":   c.y + c.height/2,
            "intensity": intensity
        });
        p.start();
    }

    Component {
        id: pulseComponent

        Pulse {}
    }
}
