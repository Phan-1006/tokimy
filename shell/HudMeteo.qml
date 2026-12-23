import QtQuick

// Météo, comme le HUD de Caelestia : wttr.in, ressenti, humidité, le GIF de Caelestia et les jours suivants
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD

    readonly property var m: Tokimy.hudMeteo
    readonly property bool ok: m !== null && !m.erreur
    readonly property color texte: Tokimy.texteHud(teinte, false)
    readonly property color texte2: Tokimy.texteHud(teinte, true)
    readonly property string gif: CaelestiaHud.etat.gif ?? ""
    readonly property var jours: Tokimy.francais ? ["Dim", "Lun", "Mar", "Mer", "Jeu", "Ven", "Sam"] : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    function jour(date: string): string {
        const d = new Date(`${date}T12:00:00`);
        return isNaN(d.getDay()) ? "" : jours[d.getDay()];
    }
    function valeur(v: var): string { return ok ? String(v) : "--"; }

    width: 380 * u
    layer.enabled: ombreLignes
    layer.effect: OmbreHud { teinte: w.teinte }

    HudTitre { width: w.width; u: w.u; texte: Tokimy.tr("Météo", "Weather"); teinte: w.teinte; police: w.police; ombre: w.ombreLignes }

    Row {
        spacing: 14 * w.u
        Txt {
            id: temperature
            anchors.verticalCenter: parent.verticalCenter
            text: `${w.valeur(w.m?.temp)}°`
            color: w.teinte
            font { family: w.police; pixelSize: 76 * w.u; weight: Font.Bold }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: w.width - temperature.width - 14 * w.u - (anime.visible ? anime.width + 14 * w.u : 0)
            spacing: 4 * w.u
            Txt {
                width: parent.width
                text: w.ok ? w.m.description : w.m?.erreur ? Tokimy.tr("Météo injoignable", "Weather unavailable") : Tokimy.tr("Chargement...", "Loading...")
                color: w.texte
                elide: Text.ElideRight
                font { family: w.police; pixelSize: 19 * w.u }
            }
            Txt {
                width: parent.width
                text: Tokimy.tr(`Ressenti ${w.valeur(w.m?.ressenti)}° · Humidité ${w.valeur(w.m?.humidite)} %`, `Feels like ${w.valeur(w.m?.ressenti)}° · Humidity ${w.valeur(w.m?.humidite)}%`)
                color: w.texte2
                elide: Text.ElideRight
                font { family: w.police; pixelSize: 14 * w.u }
            }
        }
        AnimatedImage {
            id: anime
            anchors.verticalCenter: parent.verticalCenter
            visible: w.gif !== "" && status !== Image.Error
            width: 64 * w.u
            height: width
            source: w.gif ? `file://${w.gif}` : ""
            playing: visible
            asynchronous: true
            speed: CaelestiaHud.etat.gif_vitesse ?? 0.7
            fillMode: Image.PreserveAspectFit
        }
    }

    Item { width: 1; height: 12 * w.u }

    Row {
        spacing: 34 * w.u
        Repeater {
            model: w.ok ? w.m.jours : [{}, {}, {}]
            Column {
                id: prevision
                required property var modelData
                spacing: 4 * w.u
                Txt {
                    text: prevision.modelData.date ? w.jour(prevision.modelData.date) : "--"
                    color: w.texte2
                    font { family: w.police; pixelSize: 13 * w.u }
                }
                Txt {
                    text: prevision.modelData.max !== undefined ? `${prevision.modelData.max}°` : "--°"
                    color: w.texte
                    font { family: w.police; pixelSize: 16 * w.u; weight: Font.Bold }
                }
            }
        }
    }
}
