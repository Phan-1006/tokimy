import QtQuick

// Interrupteur avec nom et explication facultative
Item {
    id: b
    property string nom
    property string aide: ""
    property bool valeur: false
    signal change(bool v)

    implicitHeight: textes.height + 8
    opacity: enabled ? 1 : 0.45
    Column {
        id: textes
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 60
        spacing: 2
        Txt { text: b.nom; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
        Txt { visible: b.aide !== ""; width: parent.width; wrapMode: Text.Wrap; text: b.aide; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 12 } }
    }
    Rectangle {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: 44
        height: 26
        radius: 13
        color: b.valeur ? "#f2f2f5" : "#454750"
        Rectangle {
            x: b.valeur ? 21 : 3
            y: 3
            width: 20
            height: 20
            radius: 10
            color: b.valeur ? "#17181c" : "#c9cad1"
            Behavior on x { NumberAnimation { duration: 120 } }
        }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: b.change(!b.valeur) }
}
