import QtQuick

// Météo, comme le HUD de Caelestia : wttr.in, ressenti, humidité, le GIF de Caelestia et les jours suivants
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null

    readonly property var m: Tokimy.hudMeteo
    readonly property bool ok: m !== null && !m.erreur
    readonly property string gif: CaelestiaHud.etat.gif ?? ""
    readonly property var jours: Tokimy.francais ? ["Dim", "Lun", "Mar", "Mer", "Jeu", "Ven", "Sam"] : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    function jour(date: string): string {
        const d = new Date(`${date}T12:00:00`);
        return isNaN(d.getDay()) ? "" : jours[d.getDay()];
    }
    function valeur(v: var): string { return ok ? String(v) : "--"; }

    width: 380 * u

    HudTitre { hote: w; texte: Tokimy.tr("Météo", "Weather") }

    Row {
        spacing: 14 * w.u
        HudTexte {
            hote: w
            id: temperature
            anchors.verticalCenter: parent.verticalCenter
            text: `${w.valeur(w.m?.temp)}°`
            role: "teinte"
            font { pixelSize: 76 * w.u; weight: Font.Bold }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: w.width - temperature.width - 14 * w.u - (anime.visible ? anime.width + 14 * w.u : 0)
            spacing: 4 * w.u
            HudTexte {
                hote: w
                width: parent.width
                text: w.ok ? w.m.description : w.m?.erreur ? Tokimy.tr("Météo injoignable", "Weather unavailable") : Tokimy.tr("Chargement...", "Loading...")
                role: "texte"
                elide: Text.ElideRight
                font { pixelSize: 19 * w.u }
            }
            HudTexte {
                hote: w
                width: parent.width
                text: Tokimy.tr(`Ressenti ${w.valeur(w.m?.ressenti)}° · Humidité ${w.valeur(w.m?.humidite)} %`, `Feels like ${w.valeur(w.m?.ressenti)}° · Humidity ${w.valeur(w.m?.humidite)}%`)
                role: "texte2"
                elide: Text.ElideRight
                font { pixelSize: 14 * w.u }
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
                HudTexte {
                    hote: w
                    text: prevision.modelData.date ? w.jour(prevision.modelData.date) : "--"
                    role: "texte2"
                    font { pixelSize: 13 * w.u }
                }
                HudTexte {
                    hote: w
                    text: prevision.modelData.max !== undefined ? `${prevision.modelData.max}°` : "--°"
                    role: "texte"
                    font { pixelSize: 16 * w.u; weight: Font.Bold }
                }
            }
        }
    }
}
