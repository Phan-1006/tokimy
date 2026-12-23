import QtQuick

Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    spacing: -72 * u

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.heures.padStart(2, "0")
        color: h.teinte
        font { family: h.police; weight: Font.Black; pixelSize: 250 * h.u; letterSpacing: -6 * h.u }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.minutes
        color: h.teinte
        opacity: 0.72
        font { family: h.police; weight: Font.Light; pixelSize: 250 * h.u; letterSpacing: -6 * h.u }
    }
}
