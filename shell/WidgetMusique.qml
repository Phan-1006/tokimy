import QtQuick
import Quickshell.Widgets

Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property string contenu: "" // « paroles » : les affiche sous le lecteur
    property bool ombreLignes: false
    property var teinteLigne: null // (y, hauteur) -> couleur lisible à cet endroit, donnée par Hote.qml
    readonly property var l: Tokimy.lecteur
    readonly property bool avecParoles: contenu === "paroles"
    spacing: 16 * u

    component Bouton: Icone {
        signal clic
        color: lecteur.teinte
        font.pixelSize: 34 * w.u
        opacity: !enabled ? 0.35 : survol.containsMouse ? 1 : 0.85
        MouseArea {
            id: survol
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clic()
        }
    }

    Row {
        id: lecteur
        property color teinte: w.avecParoles && w.teinteLigne ? w.teinteLigne(0, height) : w.teinte
        spacing: 18 * w.u
        layer.enabled: w.ombreLignes
        layer.effect: Ombre { teinte: lecteur.teinte }

        ClippingRectangle {
            width: 124 * w.u
            height: width
            radius: 14 * w.u
            color: Qt.alpha(lecteur.teinte, 0.18)
            Icone {
                anchors.centerIn: parent
                text: "music_note"
                color: lecteur.teinte
                font.pixelSize: 54 * w.u
            }
            Image {
                anchors.fill: parent
                source: w.l?.trackArtUrl ?? ""
                sourceSize: Qt.size(400, 400)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: 270 * w.u
            spacing: 3 * w.u
            Txt {
                width: parent.width
                elide: Text.ElideRight
                text: w.l?.trackTitle || Tokimy.tr("Aucune musique", "Nothing playing")
                color: lecteur.teinte
                font { family: w.police; weight: Font.DemiBold; pixelSize: 23 * w.u }
            }
            Txt {
                width: parent.width
                elide: Text.ElideRight
                text: w.l?.trackArtist ?? ""
                visible: text !== ""
                color: lecteur.teinte
                opacity: 0.85
                font { family: w.police; pixelSize: 18 * w.u }
            }
            Rectangle {
                width: parent.width
                height: 4 * w.u
                radius: height / 2
                color: Qt.alpha(lecteur.teinte, 0.25)
                Rectangle {
                    width: parent.width * Tokimy.progression
                    height: parent.height
                    radius: height / 2
                    color: lecteur.teinte
                }
            }
            Row {
                spacing: 14 * w.u
                Bouton { text: "skip_previous"; enabled: w.l?.canGoPrevious ?? false; onClic: w.l.previous() }
                Bouton { text: w.l?.isPlaying ? "pause" : "play_arrow"; enabled: w.l?.canTogglePlaying ?? false; onClic: w.l.togglePlaying() }
                Bouton { text: "skip_next"; enabled: w.l?.canGoNext ?? false; onClic: w.l.next() }
            }
        }
    }

    // La ligne chantée, celle d'avant et les deux suivantes. La hauteur ne change pas, pour que le widget ne bouge pas.
    Column {
        id: bloc
        visible: w.avecParoles
        width: lecteur.width
        spacing: 5 * w.u
        Repeater {
            model: [-1, 0, 1, 2]
            Txt {
                id: vers
                required property int modelData
                readonly property bool chante: modelData === 0
                width: bloc.width
                height: (chante ? 30 : 23) * w.u
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: Math.max(1, Math.round((chante ? 15 : 12) * w.u))
                text: {
                    if (!Tokimy.paroles.length)
                        return !chante ? "" : Tokimy.etatParoles === "cours" ? Tokimy.tr("Recherche des paroles…", "Looking for lyrics…")
                            : Tokimy.etatParoles === "vide" ? Tokimy.tr("Pas de paroles pour ce morceau", "No lyrics for this track")
                            : Tokimy.etatParoles === "erreur" ? Tokimy.tr("Paroles injoignables", "Lyrics unreachable") : "♪";
                    const p = Tokimy.paroles[Tokimy.ligneParole + modelData];
                    return p ? p[1] || "♪" : chante ? "♪" : "";
                }
                color: w.teinteLigne ? w.teinteLigne(bloc.y + y, height) : w.teinte
                opacity: chante ? 1 : 0.6
                font { family: w.police; weight: chante ? Font.Bold : Font.Medium; pixelSize: Math.max(1, (chante ? 23 : 17) * w.u) }
                layer.enabled: w.ombreLignes && text !== ""
                layer.effect: Ombre { teinte: vers.color; clair: 0.8 }
            }
        }
    }
}
