import QtQuick
import QtQuick.Layouts

// Système, comme le HUD de Caelestia : CPU, RAM, disque /, température, réseau et durée d'allumage
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null

    readonly property int cpu: Math.round(Tokimy.cpu * 100)
    readonly property int disque: Math.round(Tokimy.disqueRacine * 100)
    readonly property int temperature: Math.round(Tokimy.temperatureMax)
    readonly property string go: Tokimy.tr("Go", "GB")

    function debit(o: real): string {
        const mo = o / 1048576;
        return mo >= 0.1 ? `${mo.toFixed(1)} ${Tokimy.tr("Mo/s", "MB/s")}` : `${Math.round(o / 1024)} ${Tokimy.tr("Ko/s", "KB/s")}`;
    }

    width: 430 * u

    HudTitre { hote: w; texte: Tokimy.tr("Système", "System") }

    Column {
        width: w.width
        spacing: 11 * w.u
        Repeater {
            model: [
                { nom: "CPU", part: w.cpu / 100, valeur: `${w.cpu} %` },
                { nom: "RAM", part: Tokimy.memoireTotale > 0 ? Tokimy.memoireUtilisee / Tokimy.memoireTotale : 0, valeur: `${Tokimy.memoireUtilisee.toFixed(1)} / ${Tokimy.memoireTotale.toFixed(0)} ${w.go}` },
                { nom: Tokimy.tr("Disque", "Disk"), part: w.disque / 100, valeur: `${w.disque} %` },
                { nom: "Temp.", part: Math.min(1, w.temperature / 100), valeur: `${w.temperature} °C` }
            ]
            RowLayout {
                id: ligne
                required property var modelData
                width: w.width
                spacing: 10 * w.u
                HudTexte {
                    hote: w
                    Layout.preferredWidth: 60 * w.u
                    text: ligne.modelData.nom
                    role: "texte2"
                    font { pixelSize: 13 * w.u }
                }
                Rectangle {
                    id: jauge
                    readonly property HudEncre encre: HudEncre { hote: w; morceau: jauge }
                    Layout.fillWidth: true
                    height: 5 * w.u
                    radius: height / 2
                    color: Qt.rgba(encre.texte.r, encre.texte.g, encre.texte.b, 0.18)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, ligne.modelData.part))
                        height: parent.height
                        radius: parent.radius
                        color: jauge.encre.teinte
                        Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                    }
                }
                HudTexte {
                    hote: w
                    Layout.preferredWidth: 84 * w.u
                    horizontalAlignment: Text.AlignRight
                    text: ligne.modelData.valeur
                    role: "texte"
                    font { pixelSize: 13 * w.u }
                }
            }
        }
    }

    Item { width: 1; height: 14 * w.u }

    RowLayout {
        width: w.width
        HudTexte { hote: w; text: `↓ ${w.debit(Tokimy.recu)}`; role: "texte2"; font { pixelSize: 13 * w.u } }
        Item { Layout.fillWidth: true }
        HudTexte { hote: w; text: `↑ ${w.debit(Tokimy.envoye)}`; role: "texte2"; font { pixelSize: 13 * w.u } }
        Item { Layout.fillWidth: true }
        HudTexte {
            hote: w
            text: `Uptime ${Math.floor(Tokimy.allume / 3600)} h ${String(Math.floor(Tokimy.allume % 3600 / 60)).padStart(2, "0")}`
            role: "texte2"
            font { pixelSize: 13 * w.u }
        }
    }
}
