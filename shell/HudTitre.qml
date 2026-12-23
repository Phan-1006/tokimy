import QtQuick

// Titre de section du HUD : majuscules espacées, puis un filet
Column {
    id: t
    property real u: 1
    property string texte: ""
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombre: true
    readonly property real diviseurY: titre.height + 6 * u // hauteur du filet sous le titre

    Txt {
        id: titre
        text: t.texte.toUpperCase()
        color: t.teinte
        font { family: t.police; pixelSize: 12 * t.u; weight: Font.Bold; letterSpacing: 2.4 * t.u }
        layer.enabled: t.ombre
        layer.effect: OmbreHud { teinte: t.teinte }
    }
    Item { width: 1; height: 6 * t.u }
    Rectangle { width: t.width; height: Math.max(1, Math.round(t.u)); color: Qt.rgba(t.teinte.r, t.teinte.g, t.teinte.b, 0.35) }
    Item { width: 1; height: 14 * t.u }
}
