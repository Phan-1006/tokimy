import QtQuick

Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    spacing: -20 * u

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        opacity: 0.9
        font { family: h.police; weight: Font.DemiBold; pixelSize: 32 * h.u }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: `${Tokimy.heures}:${Tokimy.minutes}`
        color: h.teinte
        font { family: h.police; weight: Font.Bold; pixelSize: 210 * h.u; letterSpacing: -4 * h.u }
    }
}
