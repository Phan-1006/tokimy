import QtQuick
import QtQuick.Effects

// Horloge en verre (dans l'esprit de l'écran verrouillé d'iOS 26) : chiffres translucides,
// reflet en haut et liseré lumineux. La teinte colore le verre.
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property string heure: `${Tokimy.heures}:${Tokimy.minutes}`
    spacing: -14 * u

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        opacity: 0.92
        font { family: h.police; weight: Font.DemiBold; pixelSize: 30 * h.u }
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: verre.implicitWidth
        height: verre.implicitHeight

        // Le verre : la teinte, très transparente
        Txt {
            id: verre
            text: h.heure
            color: Qt.rgba(h.teinte.r, h.teinte.g, h.teinte.b, 0.3)
            font { family: h.police; weight: Font.Black; pixelSize: 236 * h.u; letterSpacing: -5 * h.u }
        }
        // Forme des chiffres, pour découper le reflet
        Txt {
            id: forme
            anchors.fill: verre
            text: h.heure
            color: "white"
            font: verre.font
            visible: false
            layer.enabled: true
        }
        // Reflet : lumière venue d'en haut, qui s'éteint vers le milieu des chiffres
        Rectangle {
            id: lumiere
            anchors.fill: verre
            visible: false
            layer.enabled: true
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.95) }
                GradientStop { position: 0.42; color: Qt.rgba(1, 1, 1, 0.18) }
                GradientStop { position: 0.6; color: Qt.rgba(1, 1, 1, 0) }
                GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.12) }
            }
        }
        MultiEffect {
            anchors.fill: verre
            source: lumiere
            maskEnabled: true
            maskSource: forme
            opacity: 0.55
        }
        // Liseré : le bord du verre accroche la lumière. On floute la forme, puis on ne garde
        // que la bande où le flou s'affaiblit, c'est-à-dire juste à l'intérieur des bords.
        MultiEffect {
            id: flou
            anchors.fill: verre
            source: forme
            blurEnabled: true
            blur: 1
            blurMax: 10
            visible: false
            layer.enabled: true
        }
        MultiEffect {
            anchors.fill: verre
            source: forme
            maskEnabled: true
            maskSource: flou
            maskThresholdMin: 0.02
            maskThresholdMax: 0.8
            maskSpreadAtMax: 0.15
            opacity: 0.85
        }
    }
}
