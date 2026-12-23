import QtQuick

// Image ou animation (GIF, WebP) de l'ordinateur
Item {
    id: w
    property real u: 1
    property string contenu: ""
    readonly property string adresse: contenu ? "file://" + contenu.replace(/^~(?=\/)/, Tokimy.home).split("/").map(encodeURIComponent).join("/") : ""
    readonly property bool animee: /\.(gif|webp)$/i.test(contenu)
    readonly property Item vue: animee ? film : photo
    readonly property bool prete: vue.status === Image.Ready && vue.implicitWidth > 0

    implicitWidth: prete ? 300 * u : 0
    implicitHeight: prete ? 300 * u * vue.implicitHeight / vue.implicitWidth : 0

    Image {
        id: photo
        anchors.fill: parent
        visible: !w.animee
        source: w.animee ? "" : w.adresse
        sourceSize.width: 1200
        asynchronous: true
        mipmap: true
    }
    AnimatedImage {
        id: film
        anchors.fill: parent
        visible: w.animee
        source: w.animee ? w.adresse : ""
        asynchronous: true
    }
}
