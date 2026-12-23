import QtQuick

// Texte libre, sur une ou plusieurs lignes
Txt {
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property string contenu: ""

    text: contenu
    color: teinte
    horizontalAlignment: Text.AlignHCenter
    font { family: police; weight: Font.DemiBold; pixelSize: 40 * u }
}
