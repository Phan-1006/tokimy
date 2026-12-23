import QtQuick
import Quickshell.Widgets

Row {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property var l: Tokimy.lecteur
    spacing: 18 * u

    component Bouton: Icone {
        signal clic
        color: w.teinte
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

    ClippingRectangle {
        width: 124 * w.u
        height: width
        radius: 14 * w.u
        color: Qt.alpha(w.teinte, 0.18)
        Icone {
            anchors.centerIn: parent
            text: "music_note"
            color: w.teinte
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
            color: w.teinte
            font { family: w.police; weight: Font.DemiBold; pixelSize: 23 * w.u }
        }
        Txt {
            width: parent.width
            elide: Text.ElideRight
            text: w.l?.trackArtist ?? ""
            visible: text !== ""
            color: w.teinte
            opacity: 0.85
            font { family: w.police; pixelSize: 18 * w.u }
        }
        Rectangle {
            width: parent.width
            height: 4 * w.u
            radius: height / 2
            color: Qt.alpha(w.teinte, 0.25)
            Rectangle {
                width: parent.width * Tokimy.progression
                height: parent.height
                radius: height / 2
                color: w.teinte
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
