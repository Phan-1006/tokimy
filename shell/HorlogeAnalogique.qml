import QtQuick

Item {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property int sec: Tokimy.date.getSeconds()
    readonly property real min: Tokimy.date.getMinutes() + sec / 60
    implicitWidth: 300 * u
    implicitHeight: 300 * u

    component Aiguille: Rectangle {
        id: aiguille
        property real angle
        property real queue: 0
        x: h.width / 2 - width / 2
        y: h.height / 2 - height + queue
        radius: width / 2
        color: h.teinte
        antialiasing: true
        transform: Rotation { origin.x: aiguille.width / 2; origin.y: aiguille.height - aiguille.queue; angle: aiguille.angle }
    }

    Repeater {
        model: 60
        Item {
            required property int index
            readonly property bool heure: index % 5 === 0
            anchors.fill: parent
            rotation: index * 6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: (parent.heure ? 5 : 2) * h.u
                height: (parent.heure ? 20 : 9) * h.u
                radius: width / 2
                color: h.teinte
                opacity: parent.heure ? 1 : 0.5
                antialiasing: true
            }
        }
    }
    Aiguille { width: 11 * h.u; height: 82 * h.u; angle: (Tokimy.date.getHours() % 12 + h.min / 60) * 30 }
    Aiguille { width: 7 * h.u; height: 120 * h.u; angle: h.min * 6 }
    Aiguille { width: 2.5 * h.u; height: 152 * h.u; queue: 26 * h.u; opacity: 0.75; angle: h.sec * 6 }
    Rectangle {
        anchors.centerIn: parent
        width: 18 * h.u
        height: width
        radius: width / 2
        color: h.teinte
    }
}
