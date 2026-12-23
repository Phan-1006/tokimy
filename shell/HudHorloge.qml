import QtQuick

// Horloge du HUD de Caelestia (style « ios ») : la date au-dessus, l'heure très grasse.
// Taille 1 = « mini » de Caelestia, 2.15 = « standard ». À poser derrière le sujet (profondeur).
// Caelestia donne ces tailles en points : 140 pt = 140 × 4/3 px.
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"

    spacing: 5 * u

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        opacity: 0.95
        font { family: h.police; weight: Font.Medium; pixelSize: Math.round(140 * 0.16) * 4 / 3 * h.u }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: `${Tokimy.heures}:${Tokimy.minutes}`
        color: h.teinte
        font { family: h.police; weight: Font.Black; pixelSize: 140 * 4 / 3 * h.u }
    }
}
