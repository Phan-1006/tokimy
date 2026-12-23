import QtQuick

Row {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    spacing: 20 * u

    Repeater {
        model: [
            { nom: "CPU", v: Tokimy.cpu, t: `${Math.round(Tokimy.cpu * 100)}` },
            { nom: "RAM", v: Tokimy.memoire, t: `${Math.round(Tokimy.memoire * 100)}` },
            { nom: Tokimy.tr("Disque", "Disk"), v: Tokimy.disque, t: `${Math.round(Tokimy.disque * 100)}` },
            { nom: "Temp.", v: Tokimy.temperature / 100, t: Tokimy.temperature > 0 ? `${Math.round(Tokimy.temperature)}°` : "--" }
        ]
        Column {
            id: jauge
            required property var modelData
            spacing: 7 * w.u
            Arc {
                width: 78 * w.u
                height: width
                trait: 6 * w.u
                teinte: w.teinte
                valeur: jauge.modelData.v
                Txt {
                    anchors.centerIn: parent
                    text: jauge.modelData.t
                    color: w.teinte
                    font { family: w.police; weight: Font.DemiBold; pixelSize: 25 * w.u }
                }
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: jauge.modelData.nom
                color: w.teinte
                opacity: 0.85
                font { family: w.police; pixelSize: 16 * w.u }
            }
        }
    }
}
