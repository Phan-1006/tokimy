import QtQuick
import Quickshell.Widgets

// Prochains épisodes des animes suivis, voir scripts/anime.py
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property bool ombreLignes: false
    property var teinteLigne: null // (y, hauteur) -> couleur lisible à cet endroit, donnée par Hote.qml
    readonly property var episodes: Tokimy.episodes.slice(0, 6)
    spacing: 12 * u

    function quand(s: real): string {
        if (!s)
            return Tokimy.tr("pas de date", "no date yet");
        const d = new Date(s * 1000), a = Tokimy.date, minutes = Math.ceil((d - a) / 60000);
        if (minutes <= 0)
            return Tokimy.tr("sorti !", "out now!");
        if (minutes < 60)
            return Tokimy.tr(`dans ${minutes} min`, `in ${minutes} min`);
        if (minutes < 12 * 60)
            return Tokimy.tr(`dans ${Math.floor(minutes / 60)} h ${String(minutes % 60).padStart(2, "0")}`, `in ${Math.floor(minutes / 60)}h ${minutes % 60}m`);
        const heure = Qt.formatDateTime(d, Tokimy.heure24 ? "HH:mm" : "h:mm AP");
        const jours = Math.round((new Date(d.getFullYear(), d.getMonth(), d.getDate()) - new Date(a.getFullYear(), a.getMonth(), a.getDate())) / 86400000);
        return (jours === 0 ? Tokimy.tr("aujourd'hui", "today") : jours === 1 ? Tokimy.tr("demain", "tomorrow")
            : Tokimy.locale.toString(d, jours < 7 ? "dddd" : "d MMM")) + ` ${heure}`;
    }

    Txt {
        id: titreListe
        layer.enabled: w.ombreLignes
        layer.effect: Ombre { teinte: titreListe.color; clair: 0.8 }
        text: Tokimy.animes.length ? Tokimy.tr("Mes animes", "My anime") : Tokimy.tr("Sorties anime", "Airing soon")
        color: w.teinteLigne ? w.teinteLigne(0, height) : w.teinte
        opacity: 0.85
        font { family: w.police; weight: Font.DemiBold; pixelSize: 20 * w.u }
    }
    Txt {
        visible: w.episodes.length === 0
        text: Tokimy.erreurAnime ? Tokimy.tr("Pas de réponse d'AniList", "No answer from AniList") : Tokimy.tr("Chargement…", "Loading…")
        color: w.teinte
        font { family: w.police; pixelSize: 17 * w.u }
    }
    Repeater {
        model: w.episodes
        Row {
            id: ep
            required property var modelData
            property color teinte: w.teinteLigne ? w.teinteLigne(y, height) : w.teinte
            layer.enabled: w.ombreLignes
            layer.effect: Ombre { teinte: ep.teinte; clair: 0.8 }
            Behavior on teinte { ColorAnimation { duration: 250 } }
            spacing: 12 * w.u
            ClippingRectangle {
                width: 42 * w.u
                height: 58 * w.u
                radius: 7 * w.u
                color: Qt.alpha(ep.teinte, 0.18)
                Image {
                    anchors.fill: parent
                    source: ep.modelData.image
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: 270 * w.u
                spacing: 2 * w.u
                Txt {
                    width: parent.width
                    elide: Text.ElideRight
                    text: ep.modelData.titre
                    color: ep.teinte
                    font { family: w.police; weight: Font.DemiBold; pixelSize: 18 * w.u }
                }
                Txt {
                    text: (ep.modelData.episode ? Tokimy.tr("Ép. ", "Ep. ") + ep.modelData.episode + "  ·  " : "") + (ep.modelData.fini && !ep.modelData.date ? Tokimy.tr("terminé", "finished") : w.quand(ep.modelData.date))
                    color: ep.teinte
                    opacity: 0.85
                    font { family: w.police; pixelSize: 16 * w.u }
                }
            }
        }
    }
}
