import QtQuick

// Titre de section du HUD : majuscules espacées, puis un filet
Column {
    id: t
    required property Item hote // le widget
    readonly property real u: hote.u
    property string texte: ""
    readonly property real diviseurY: titre.height + 6 * u // hauteur du filet sous le titre

    width: hote.width
    HudTexte {
        id: titre
        hote: t.hote
        role: "teinte"
        text: t.texte.toUpperCase()
        font { pixelSize: 12 * t.u; weight: Font.Bold; letterSpacing: 2.4 * t.u }
    }
    Item { width: 1; height: 6 * t.u }
    Rectangle {
        id: filet
        readonly property HudEncre encre: HudEncre { hote: t.hote; morceau: filet }
        width: t.width
        height: Math.max(1, Math.round(t.u))
        color: Qt.rgba(encre.teinte.r, encre.teinte.g, encre.teinte.b, 0.35)
    }
    Item { width: 1; height: 14 * t.u }
}
