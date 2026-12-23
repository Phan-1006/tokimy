// Ajouté par Tokimy : redessine un conteneur et son effet sur une zone plus grande que lui
import QtQuick

Item {
    id: s
    readonly property bool deTokimy: true
    property Item source
    property rect zone
    property var effet: null

    x: source.x + zone.x
    y: source.y + zone.y
    z: source.z
    width: zone.width
    height: zone.height

    ShaderEffectSource {
        id: image
        anchors.fill: parent
        sourceItem: s.source
        sourceRect: s.zone
        hideSource: true
        visible: s.effet === null
    }
    Component.onCompleted: {
        if (source.layer.effect) {
            effet = source.layer.effect.createObject(s, { source: image });
            effet.anchors.fill = s;
        }
    }
}
