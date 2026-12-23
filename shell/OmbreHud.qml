import QtQuick
import QtQuick.Effects

// Ombre des widgets du HUD de Caelestia : la même sous un texte clair, une lueur douce sous un texte foncé
MultiEffect {
    property color teinte: "white"
    readonly property bool sombre: teinte.hslLightness > 0.5
    shadowEnabled: true
    shadowColor: sombre ? Qt.rgba(0, 0, 0, 0.65) : Qt.rgba(1, 1, 1, 0.35)
    shadowVerticalOffset: sombre ? 1 : 0
    shadowBlur: 0.45
}
