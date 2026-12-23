import QtQuick

Item {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    implicitWidth: 320 * u
    implicitHeight: 320 * u

    Arc {
        anchors.fill: parent
        trait: 8 * h.u
        teinte: h.teinte
        valeur: Tokimy.date.getSeconds() / 60
    }
    Column {
        anchors.centerIn: parent
        spacing: -4 * h.u
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${Tokimy.heures}:${Tokimy.minutes}`
            color: h.teinte
            font { family: h.police; weight: Font.DemiBold; pixelSize: 90 * h.u }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Tokimy.locale.toString(Tokimy.date, "ddd d MMM")
            color: h.teinte
            opacity: 0.8
            font { family: h.police; pixelSize: 25 * h.u }
        }
    }
}
