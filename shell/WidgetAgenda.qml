import QtQuick

// Prochains événements, regroupés par jour (agendas choisis dans Réglages)
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""

    readonly property var a: Tokimy.agenda
    readonly property date maintenant: Tokimy.date
    readonly property real largeur: 380 * u
    readonly property var jours: grouper((a?.evenements ?? []).filter(e => new Date(e.fin) > maintenant || (e.journee && memeJour(new Date(e.debut), maintenant))).slice(0, 6))
    readonly property string vide: Tokimy.agendaSources.length === 0 ? Tokimy.tr("Agenda à relier", "Connect a calendar")
        : a === null ? Tokimy.tr("Chargement…", "Loading…")
        : a.erreur === "dependances" ? Tokimy.tr("Il manque python-icalendar", "python-icalendar is missing")
        : a.erreur || (a.erreurs?.length && !a.evenements?.length) ? Tokimy.tr("Agenda injoignable", "Calendar unreachable")
        : Tokimy.tr("Rien de prévu cette semaine", "Nothing planned this week")
    spacing: 16 * u

    function memeJour(x: date, y: date): bool {
        return x.getFullYear() === y.getFullYear() && x.getMonth() === y.getMonth() && x.getDate() === y.getDate();
    }
    function nomJour(d: date): string {
        const demain = new Date(maintenant.getFullYear(), maintenant.getMonth(), maintenant.getDate() + 1);
        if (memeJour(d, maintenant)) return Tokimy.tr("Aujourd'hui", "Today");
        if (memeJour(d, demain)) return Tokimy.tr("Demain", "Tomorrow");
        const s = Tokimy.locale.toString(d, Tokimy.francais ? "dddd d MMMM" : "dddd, MMMM d");
        return s.charAt(0).toUpperCase() + s.slice(1);
    }
    function grouper(liste: var): var {
        const groupes = [];
        for (const e of liste) {
            const nom = nomJour(new Date(e.debut));
            if (!groupes.length || groupes[groupes.length - 1].nom !== nom)
                groupes.push({ nom: nom, evenements: [] });
            groupes[groupes.length - 1].evenements.push(e);
        }
        return groupes;
    }
    function heure(e: var): string {
        if (e.journee) {
            const n = Math.round((new Date(e.fin) - new Date(e.debut)) / 86400000);
            return n > 1 ? Tokimy.tr(`${n} jours`, `${n} days`) : Tokimy.tr("Journée", "All day");
        }
        return Qt.formatTime(new Date(e.debut), Tokimy.heure24 ? "HH:mm" : "h:mm AP");
    }
    // « en cours », « dans 25 min », « dans 3 h » (seulement pour aujourd'hui)
    function bientot(e: var): string {
        if (e.journee) return "";
        const d0 = new Date(e.debut), d1 = new Date(e.fin);
        if (d0 <= maintenant && maintenant < d1) return Tokimy.tr("en cours", "now");
        const min = Math.round((d0 - maintenant) / 60000);
        if (min < 0 || !memeJour(d0, maintenant)) return "";
        return min < 60 ? Tokimy.tr(`dans ${min} min`, `in ${min} min`) : Tokimy.tr(`dans ${Math.round(min / 60)} h`, `in ${Math.round(min / 60)} h`);
    }

    // Rien à montrer
    Row {
        visible: w.jours.length === 0
        spacing: 14 * w.u
        Icone {
            anchors.verticalCenter: parent.verticalCenter
            text: Tokimy.agendaSources.length ? "event_available" : "edit_calendar"
            color: w.teinte
            font.pixelSize: 52 * w.u
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Txt {
                text: w.vide
                color: w.teinte
                font { family: w.police; weight: Font.DemiBold; pixelSize: 24 * w.u }
            }
            Txt {
                visible: Tokimy.agendaSources.length === 0
                text: Tokimy.tr("Éditeur › Réglages › Agenda", "Editor › Settings › Calendar")
                color: w.teinte
                opacity: 0.75
                font { family: w.police; pixelSize: 16 * w.u }
            }
        }
    }

    Repeater {
        model: w.jours
        Column {
            id: jour
            required property var modelData
            spacing: 10 * w.u
            Txt {
                text: jour.modelData.nom
                color: w.teinte
                opacity: 0.7
                font { family: w.police; weight: Font.DemiBold; pixelSize: 15 * w.u; letterSpacing: 1.5 * w.u; capitalization: Font.AllUppercase }
            }
            Repeater {
                model: jour.modelData.evenements
                Row {
                    id: ev
                    required property var modelData
                    readonly property string proche: w.bientot(modelData)
                    spacing: 14 * w.u
                    Rectangle {
                        width: 4 * w.u
                        height: details.height
                        radius: width / 2
                        color: w.teinte
                        opacity: ev.proche ? 1 : 0.45
                    }
                    Txt {
                        width: 74 * w.u
                        text: w.heure(ev.modelData)
                        color: w.teinte
                        opacity: 0.9
                        font { family: w.police; weight: Font.DemiBold; pixelSize: 19 * w.u; features: { "tnum": 1 } }
                    }
                    Column {
                        id: details
                        width: w.largeur - 92 * w.u
                        spacing: 2 * w.u
                        Txt {
                            width: parent.width
                            elide: Text.ElideRight
                            text: ev.modelData.titre
                            color: w.teinte
                            font { family: w.police; weight: Font.DemiBold; pixelSize: 21 * w.u }
                        }
                        Txt {
                            readonly property string info: [ev.proche, ev.modelData.lieu].filter(x => x).join(" · ")
                            visible: info !== ""
                            width: parent.width
                            elide: Text.ElideRight
                            text: info
                            color: w.teinte
                            opacity: 0.75
                            font { family: w.police; pixelSize: 16 * w.u }
                        }
                    }
                }
            }
        }
    }
}
