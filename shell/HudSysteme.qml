import QtQuick
import QtQuick.Layouts

// Système, comme le HUD de Caelestia : CPU, RAM, disque /, température, réseau et durée d'allumage
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD

    readonly property color texte: Tokimy.texteHud(teinte, false)
    readonly property color texte2: Tokimy.texteHud(teinte, true)
    readonly property int cpu: Math.round(Tokimy.cpu * 100)
    readonly property int disque: Math.round(Tokimy.disqueRacine * 100)
    readonly property int temperature: Math.round(Tokimy.temperatureMax)
    readonly property string go: Tokimy.tr("Go", "GB")

    function debit(o: real): string {
        const mo = o / 1048576;
        return mo >= 0.1 ? `${mo.toFixed(1)} ${Tokimy.tr("Mo/s", "MB/s")}` : `${Math.round(o / 1024)} ${Tokimy.tr("Ko/s", "KB/s")}`;
    }

    width: 430 * u
    layer.enabled: ombreLignes
    layer.effect: OmbreHud { teinte: w.teinte }

    HudTitre { width: w.width; u: w.u; texte: Tokimy.tr("Système", "System"); teinte: w.teinte; police: w.police; ombre: w.ombreLignes }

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
                Txt {
                    Layout.preferredWidth: 60 * w.u
                    text: ligne.modelData.nom
                    color: w.texte2
                    font { family: w.police; pixelSize: 13 * w.u }
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 5 * w.u
                    radius: height / 2
                    color: Qt.rgba(w.texte.r, w.texte.g, w.texte.b, 0.18)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, ligne.modelData.part))
                        height: parent.height
                        radius: parent.radius
                        color: w.teinte
                        Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                    }
                }
                Txt {
                    Layout.preferredWidth: 84 * w.u
                    horizontalAlignment: Text.AlignRight
                    text: ligne.modelData.valeur
                    color: w.texte
                    font { family: w.police; pixelSize: 13 * w.u }
                }
            }
        }
    }

    Item { width: 1; height: 14 * w.u }

    RowLayout {
        width: w.width
        Txt { text: `↓ ${w.debit(Tokimy.recu)}`; color: w.texte2; font { family: w.police; pixelSize: 13 * w.u } }
        Item { Layout.fillWidth: true }
        Txt { text: `↑ ${w.debit(Tokimy.envoye)}`; color: w.texte2; font { family: w.police; pixelSize: 13 * w.u } }
        Item { Layout.fillWidth: true }
        Txt {
            text: `Uptime ${Math.floor(Tokimy.allume / 3600)} h ${String(Math.floor(Tokimy.allume % 3600 / 60)).padStart(2, "0")}`
            color: w.texte2
            font { family: w.police; pixelSize: 13 * w.u }
        }
    }
}
