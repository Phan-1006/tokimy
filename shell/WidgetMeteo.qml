import QtQuick

Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property var m: Tokimy.meteo && !Tokimy.meteo.erreur ? Tokimy.meteo : null
    spacing: 10 * u

    function icone(etat: string, jour: bool): string {
        return ({ clair: jour ? "clear_day" : "bedtime", variable: jour ? "partly_cloudy_day" : "partly_cloudy_night",
            couvert: "cloud", brouillard: "foggy", pluie: "rainy", neige: "weather_snowy", orage: "thunderstorm" })[etat] ?? "cloud";
    }
    function nom(etat: string): string {
        return ({ clair: Tokimy.tr("Ciel dégagé", "Clear"), variable: Tokimy.tr("Éclaircies", "Partly cloudy"), couvert: Tokimy.tr("Couvert", "Cloudy"),
            brouillard: Tokimy.tr("Brouillard", "Fog"), pluie: Tokimy.tr("Pluie", "Rain"), neige: Tokimy.tr("Neige", "Snow"), orage: Tokimy.tr("Orage", "Storm") })[etat] ?? "";
    }

    Row {
        spacing: 14 * w.u
        Icone {
            anchors.verticalCenter: parent.verticalCenter
            text: w.m ? w.icone(w.m.etat, w.m.jour) : Tokimy.ville ? "cloud_off" : "location_off"
            color: w.teinte
            font.pixelSize: 76 * w.u
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Txt {
                text: w.m ? `${w.m.temp}°` : "--°"
                color: w.teinte
                font { family: w.police; weight: Font.DemiBold; pixelSize: 58 * w.u }
            }
            Txt {
                text: !Tokimy.ville ? Tokimy.tr("Ville à choisir", "Pick a city") : w.m ? `${w.nom(w.m.etat)}, ${Tokimy.ville.nom}` : Tokimy.ville.nom
                color: w.teinte
                opacity: 0.85
                font { family: w.police; pixelSize: 19 * w.u }
            }
        }
    }
    Row {
        visible: w.m !== null
        spacing: 26 * w.u
        Repeater {
            model: w.m?.jours ?? []
            Row {
                id: prevision
                required property var modelData
                spacing: 6 * w.u
                Icone {
                    anchors.verticalCenter: parent.verticalCenter
                    text: w.icone(prevision.modelData.etat, true)
                    color: w.teinte
                    font.pixelSize: 24 * w.u
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${Tokimy.locale.toString(new Date(prevision.modelData.date + "T12:00:00"), "ddd").replace(".", "")} ${prevision.modelData.max}°`
                    color: w.teinte
                    opacity: 0.85
                    font { family: w.police; pixelSize: 17 * w.u }
                }
            }
        }
    }
}
