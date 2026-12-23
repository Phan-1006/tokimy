import QtQuick

// Barre de défilement : se tire à la souris, et un clic sur le rail y va directement
Item {
    id: d
    required property Flickable vue
    signal prise // l'utilisateur tire la barre
    readonly property real course: vue.contentHeight - vue.height
    readonly property real place: Math.min(1, Math.max(0, (vue.contentY - vue.originY) / Math.max(1, course)))
    visible: course > 1
    width: 14

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 6
        height: parent.height
        radius: 3
        color: "#2c2e35"
    }
    Rectangle {
        id: poignee
        anchors.horizontalCenter: parent.horizontalCenter
        width: souris.containsMouse || souris.pressed ? 10 : 6
        height: Math.max(36, d.height * d.vue.height / Math.max(1, d.vue.contentHeight))
        y: (d.height - height) * d.place
        radius: width / 2
        color: souris.pressed ? "#f2f2f5" : souris.containsMouse ? "#c9cad1" : "#8b8d98"
        Behavior on width { NumberAnimation { duration: 100 } }
    }
    MouseArea {
        id: souris
        property real ecart: 0
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        function maj(y: real): void { d.vue.contentY = d.vue.originY + d.course * Math.min(1, Math.max(0, (y - ecart) / Math.max(1, d.height - poignee.height))); }
        onPressed: e => {
            d.prise();
            const dessus = e.y >= poignee.y && e.y <= poignee.y + poignee.height;
            ecart = dessus ? e.y - poignee.y : poignee.height / 2;
            maj(e.y);
        }
        onPositionChanged: e => { if (pressed) maj(e.y); }
    }
}
