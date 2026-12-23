import QtQuick

// Dégradé de contraste du HUD de Caelestia : une bande sombre le long d'un bord de l'écran,
// pour lire les widgets sur n'importe quel fond. contenu : « gauche » ou « droite »,
// avec largeur et opacité facultatives (« droite 640 0.62 »). Toute la hauteur de l'écran.
Rectangle {
    id: d
    property real u: 1
    property string contenu: "gauche"
    property bool ombreLignes: false // pas d'ombre sur un dégradé

    readonly property var champs: contenu.split(" ")
    readonly property bool droite: champs[0] === "droite"
    readonly property real opacite: Number(champs[2] ?? (droite ? 0.62 : 0.5))
    readonly property color base: Tokimy.fondShell.a > 0 ? Tokimy.fondShell : "#0e0e0e"
    readonly property color plein: Qt.rgba(base.r, base.g, base.b, opacite)

    width: Number(champs[1] ?? (droite ? 640 : 520)) * u
    height: 1080 * u
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: d.droite ? "transparent" : d.plein }
        GradientStop { position: 1; color: d.droite ? d.plein : "transparent" }
    }
}
