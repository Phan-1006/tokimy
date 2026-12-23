import QtQuick
import QtQuick.Shapes

// Anneau de progression
Item {
    id: a
    property real valeur: 0
    property real trait: 4
    property color teinte: "white"

    component Trace: ShapePath {
        property real part: 1
        strokeWidth: a.trait
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: a.width / 2
            centerY: a.height / 2
            radiusX: (a.width - a.trait) / 2
            radiusY: radiusX
            startAngle: -90
            sweepAngle: 360 * part
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Trace { strokeColor: Qt.alpha(a.teinte, 0.25) }
        Trace { strokeColor: a.teinte; part: Math.max(0.001, Math.min(1, a.valeur)) }
    }
}
