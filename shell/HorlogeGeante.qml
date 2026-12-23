import QtQuick

// Horloge géante (dans l'esprit de l'heure adaptative d'iOS 26) : chiffres très hauts et serrés,
// faits pour que le sujet du fond d'écran passe devant grâce à l'effet de profondeur.
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property real etirement: 1.75
    spacing: 4 * u

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        opacity: 0.92
        font { family: h.police; weight: Font.DemiBold; pixelSize: 30 * h.u }
    }

    // Les chiffres sont étirés à la verticale ; la boîte garde leur vraie hauteur
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: chiffres.implicitWidth
        height: chiffres.implicitHeight * h.etirement * 0.86
        Txt {
            id: chiffres
            text: `${Tokimy.heures}:${Tokimy.minutes}`
            color: h.teinte
            font { family: h.police; weight: Font.Bold; pixelSize: 200 * h.u; letterSpacing: -9 * h.u }
            transform: Scale { yScale: h.etirement; origin.y: chiffres.implicitHeight * 0.07 }
        }
    }
}
