import QtQuick

Rectangle {
    id: c
    property alias texte: saisie.text
    property string indice: ""
    signal valide
    function prendre(): void { saisie.forceActiveFocus(); saisie.selectAll(); }

    implicitHeight: 36
    radius: 10
    color: "#17181c"
    border { width: 1; color: saisie.activeFocus ? "#f2f2f5" : "#454750" }
    TextInput {
        id: saisie
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: "#f2f2f5"
        selectionColor: "#5b5e6b"
        selectByMouse: true
        font { family: "Rubik"; pixelSize: 14 }
        onAccepted: c.valide()
        Txt { anchors.verticalCenter: parent.verticalCenter; visible: saisie.text === ""; text: c.indice; color: "#8b8d98"; font: saisie.font }
    }
}
