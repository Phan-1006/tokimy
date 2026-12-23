import QtQuick
import Quickshell.Io

// À faire, comme le HUD de Caelestia : une tâche par ligne dans ~/.config/desktop-todo.txt, « x » devant quand c'est fait
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null

    readonly property string fichier: `${Tokimy.home}/.config/desktop-todo.txt`
    property var taches: []

    width: 380 * u

    FileView {
        path: w.fichier
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: w.taches = text().split("\n").map(l => l.trim()).filter(l => l.length > 0)
            .map(l => l.startsWith("x ") ? { fait: true, texte: l.slice(2).trim() } : { fait: false, texte: l })
        onLoadFailed: w.taches = []
    }

    HudTitre { hote: w; texte: Tokimy.tr("À faire", "To-do") }

    Column {
        width: w.width
        spacing: 12 * w.u

        Repeater {
            model: w.taches
            Row {
                id: ligne
                required property var modelData
                spacing: 12 * w.u
                Rectangle {
                    id: rond
                    readonly property HudEncre encre: HudEncre { hote: w; morceau: rond }
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16 * w.u
                    height: width
                    radius: width / 2
                    color: ligne.modelData.fait ? encre.teinte : "transparent"
                    border.width: ligne.modelData.fait ? 0 : 1.5 * w.u
                    border.color: Qt.rgba(encre.texte.r, encre.texte.g, encre.texte.b, 0.75)
                }
                HudTexte {
                    hote: w
                    anchors.verticalCenter: parent.verticalCenter
                    width: w.width - 28 * w.u
                    text: ligne.modelData.texte
                    role: "texte"
                    opacity: ligne.modelData.fait ? 0.6 : 1
                    elide: Text.ElideRight
                    font { pixelSize: 16 * w.u; strikeout: ligne.modelData.fait }
                }
            }
        }
        HudTexte {
            hote: w
            visible: w.taches.length === 0
            width: w.width
            wrapMode: Text.Wrap
            text: Tokimy.tr("Rien à faire. Une tâche par ligne dans ~/.config/desktop-todo.txt", "Nothing to do. One task per line in ~/.config/desktop-todo.txt")
            role: "texte2"
            font { pixelSize: 14 * w.u }
        }
    }
}
