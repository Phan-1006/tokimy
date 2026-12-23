import QtQuick

// Exemple de widget personnel : jours restants avant une date.
// À copier dans ~/.config/tokimy/widgets/
Column {
    id: w

    // Remplis par Tokimy s'ils existent : échelle, couleur et police choisies dans l'éditeur
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    // property bool interactif: true   // à ajouter pour recevoir les clics

    // Prochain 1er janvier
    property date maintenant: new Date()
    readonly property date cible: new Date(maintenant.getFullYear() + 1, 0, 1)
    readonly property int jours: Math.ceil((cible - maintenant) / 86400000)

    Timer { interval: 60000; running: true; repeat: true; onTriggered: w.maintenant = new Date() }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: w.jours
        color: w.teinte
        font { family: w.police; weight: Font.Bold; pixelSize: 90 * w.u }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "jours avant " + w.cible.getFullYear()
        color: w.teinte
        font { family: w.police; pixelSize: 22 * w.u }
    }
}
