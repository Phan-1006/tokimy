import QtQuick
import Quickshell.Io

// Agenda, comme le HUD de Caelestia : « heure | titre | détail » par ligne dans ~/.config/desktop-agenda.txt
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD

    readonly property string fichier: `${Tokimy.home}/.config/desktop-agenda.txt`
    readonly property color texte: Tokimy.texteHud(teinte, false)
    readonly property color texte2: Tokimy.texteHud(teinte, true)
    property var lignes: []

    width: 430 * u
    layer.enabled: ombreLignes
    layer.effect: OmbreHud { teinte: w.teinte }

    FileView {
        path: w.fichier
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: w.lignes = text().split("\n").map(l => l.trim().split("|").map(x => x.trim())).filter(p => p.length >= 2 && p[0] + p[1])
            .map(p => ({ heure: p[0], titre: p[1], detail: p[2] ?? "" }))
        onLoadFailed: w.lignes = []
    }

    HudTitre { width: w.width; u: w.u; texte: "Agenda"; teinte: w.teinte; police: w.police; ombre: w.ombreLignes }

    Column {
        width: w.width
        spacing: 12 * w.u

        Repeater {
            model: w.lignes
            Row {
                id: ligne
                required property var modelData
                spacing: 16 * w.u
                Txt {
                    id: heure
                    text: ligne.modelData.heure
                    color: w.teinte
                    font { family: w.police; pixelSize: 16 * w.u; weight: Font.Bold }
                }
                Column {
                    width: w.width - heure.width - 16 * w.u
                    spacing: 2 * w.u
                    Txt {
                        width: parent.width
                        text: ligne.modelData.titre
                        color: w.texte
                        elide: Text.ElideRight
                        font { family: w.police; pixelSize: 16 * w.u }
                    }
                    Txt {
                        visible: ligne.modelData.detail.length > 0
                        width: parent.width
                        text: ligne.modelData.detail
                        color: w.texte2
                        elide: Text.ElideRight
                        font { family: w.police; pixelSize: 13 * w.u }
                    }
                }
            }
        }
        Txt {
            visible: w.lignes.length === 0
            width: w.width
            wrapMode: Text.Wrap
            text: Tokimy.tr("Rien de prévu. « 14:00 | Titre | Détail » par ligne dans ~/.config/desktop-agenda.txt", "Nothing planned. “14:00 | Title | Details” per line in ~/.config/desktop-agenda.txt")
            color: w.texte2
            font { family: w.police; pixelSize: 14 * w.u }
        }
    }
}
