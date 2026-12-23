import QtQuick

// Curseur avec nom et valeur
Item {
    id: c
    property string nom
    property real bas: 0
    property real haut: 1
    property real valeur: 0
    signal change(real v)

    implicitHeight: 44
    Txt { text: c.nom; color: "#c9cad1"; font { family: "Rubik"; pixelSize: 14 } }
    Txt { anchors.right: parent.right; text: `${Math.round(c.valeur * 100)} %`; color: "#c9cad1"; font { family: "Rubik"; pixelSize: 14 } }
    Rectangle {
        id: rail
        y: 30
        width: parent.width
        height: 4
        radius: 2
        color: "#454750"
        readonly property real part: Math.min(1, Math.max(0, (c.valeur - c.bas) / (c.haut - c.bas)))
        Rectangle { width: parent.width * rail.part; height: 4; radius: 2; color: "#f2f2f5" }
        Rectangle { x: (rail.width - width) * rail.part; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 8; color: "#f2f2f5" }
    }
    MouseArea {
        y: 18
        width: parent.width
        height: 26
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function maj(x: real): void { c.change(c.bas + Math.min(1, Math.max(0, (x - 8) / (width - 16))) * (c.haut - c.bas)); }
        onPressed: e => maj(e.x)
        onPositionChanged: e => maj(e.x)
    }
}
