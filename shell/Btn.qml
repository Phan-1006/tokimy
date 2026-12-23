import QtQuick

Rectangle {
    id: b
    property string texte
    property string icone: ""
    property bool actif: false
    property bool confirmer: false // demande un deuxième clic avant d'agir
    property bool attente: false
    signal clic

    Timer { interval: 4000; running: b.attente; onTriggered: b.attente = false }

    readonly property real contenu: ligne.width
    implicitWidth: contenu + 24
    implicitHeight: 36
    radius: 10
    opacity: enabled ? 1 : 0.4
    color: actif ? "#f2f2f5" : zone.containsMouse ? "#3d3f47" : "#2c2e35"
    Row {
        id: ligne
        anchors.centerIn: parent
        spacing: 7
        Icone { visible: b.icone !== ""; text: b.icone; font.pixelSize: 20; color: b.actif ? "#17181c" : "#f2f2f5"; anchors.verticalCenter: parent.verticalCenter }
        Txt { visible: b.texte !== ""; text: b.attente ? Tokimy.tr("Confirmer ?", "Confirm?") : b.texte; font { family: "Rubik"; pixelSize: 14 }
            color: b.actif ? "#17181c" : "#f2f2f5"; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (b.confirmer && !b.attente) { b.attente = true; return; } b.attente = false; b.clic(); } }
}
