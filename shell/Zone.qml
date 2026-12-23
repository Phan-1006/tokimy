import QtQuick

// Champ de texte sur plusieurs lignes
Rectangle {
    id: z
    property alias texte: saisie.text
    property string indice: ""

    implicitHeight: Math.max(72, saisie.contentHeight + 20)
    radius: 10
    color: "#17181c"
    border { width: 1; color: saisie.activeFocus ? "#f2f2f5" : "#454750" }
    TextEdit {
        id: saisie
        anchors { fill: parent; margins: 10; leftMargin: 12; rightMargin: 12 }
        clip: true
        wrapMode: TextEdit.Wrap
        textFormat: TextEdit.PlainText
        color: "#f2f2f5"
        selectionColor: "#5b5e6b"
        selectByMouse: true
        font { family: "Rubik"; pixelSize: 14 }
        Txt { visible: saisie.text === ""; text: z.indice; color: "#8b8d98"; font: saisie.font }
    }
}
