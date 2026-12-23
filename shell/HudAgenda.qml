import QtQuick
import Quickshell.Io

// Agenda, comme le HUD de Caelestia : « heure | titre | détail » par ligne dans ~/.config/desktop-agenda.txt
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null

    readonly property string fichier: `${Tokimy.home}/.config/desktop-agenda.txt`
    property var lignes: []

    width: 430 * u

    FileView {
        path: w.fichier
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: w.lignes = text().split("\n").map(l => l.trim().split("|").map(x => x.trim())).filter(p => p.length >= 2 && p[0] + p[1])
            .map(p => ({ heure: p[0], titre: p[1], detail: p[2] ?? "" }))
        onLoadFailed: w.lignes = []
    }

    HudTitre { hote: w; texte: "Agenda" }

    Column {
        width: w.width
        spacing: 12 * w.u

        Repeater {
            model: w.lignes
            Row {
                id: ligne
                required property var modelData
                spacing: 16 * w.u
                HudTexte {
                    hote: w
                    id: heure
                    text: ligne.modelData.heure
                    role: "teinte"
                    font { pixelSize: 16 * w.u; weight: Font.Bold }
                }
                Column {
                    width: w.width - heure.width - 16 * w.u
                    spacing: 2 * w.u
                    HudTexte {
                        hote: w
                        width: parent.width
                        text: ligne.modelData.titre
                        role: "texte"
                        elide: Text.ElideRight
                        font { pixelSize: 16 * w.u }
                    }
                    HudTexte {
                        hote: w
                        visible: ligne.modelData.detail.length > 0
                        width: parent.width
                        text: ligne.modelData.detail
                        role: "texte2"
                        elide: Text.ElideRight
                        font { pixelSize: 13 * w.u }
                    }
                }
            }
        }
        HudTexte {
            hote: w
            visible: w.lignes.length === 0
            width: w.width
            wrapMode: Text.Wrap
            text: Tokimy.tr("Rien de prévu. « 14:00 | Titre | Détail » par ligne dans ~/.config/desktop-agenda.txt", "Nothing planned. “14:00 | Title | Details” per line in ~/.config/desktop-agenda.txt")
            role: "texte2"
            font { pixelSize: 14 * w.u }
        }
    }
}
