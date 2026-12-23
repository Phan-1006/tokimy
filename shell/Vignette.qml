import QtQuick

// Remplace, dans les miniatures, un widget qui lancerait un programme (commande, conky, fichier QML)
Rectangle {
    id: v
    property real u: 1
    property color teinte: "white"
    property string icone: ""

    implicitWidth: 260 * u
    implicitHeight: 120 * u
    radius: 14 * u
    color: Qt.alpha(teinte, 0.15)
    border { width: 1; color: Qt.alpha(teinte, 0.5) }
    Icone { anchors.centerIn: parent; text: v.icone; color: v.teinte; font.pixelSize: Math.max(1, 64 * v.u) }
}
