import QtQuick
import QtQuick.Effects

// Ombre opposée au texte : sombre sous un texte clair, claire sous un texte foncé
MultiEffect {
    property color teinte: "white"
    property real clair: 0.35 // force de l'ombre claire
    readonly property bool sombre: teinte.hslLightness > 0.5
    shadowEnabled: true
    shadowColor: sombre ? "#000000" : "#ffffff"
    shadowOpacity: sombre ? 0.6 : clair
    shadowBlur: 0.6
    shadowVerticalOffset: sombre ? 2 : 0
}
