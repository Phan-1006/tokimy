import QtQuick
import Quickshell.Io

// Affiche ce qu'une commande écrit, et la relance à intervalle régulier
Txt {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property string contenu: ""
    property int intervalle: 30
    property string resultat: ""
    property int code: 0

    text: resultat || (Tokimy.edition && !Tokimy.apercu && contenu && !proc.running ? Tokimy.tr("La commande n'affiche rien", "The command prints nothing") + (code ? ` (code ${code})` : "") : "")
    color: teinte
    font { family: police; weight: Font.Medium; pixelSize: 24 * u }

    function lancer(): void {
        if (!contenu.trim())
            return;
        proc.command = ["timeout", "30", "sh", "-c", contenu];
        proc.running = true;
    }
    onContenuChanged: {
        proc.running = false;
        resultat = "";
        minuterie.restart();
    }
    Timer {
        id: minuterie
        interval: w.intervalle * 1000
        running: w.contenu.trim() !== ""
        repeat: true
        triggeredOnStart: true
        // une commande lente n'est jamais lancée deux fois en même temps
        onTriggered: if (!proc.running) w.lancer()
    }
    Process {
        id: proc
        onExited: c => w.code = c
        stdout: StdioCollector {
            id: sortie
            // sans les couleurs de terminal
            onStreamFinished: w.resultat = sortie.text.slice(0, 8000).replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "").replace(/\s+$/, "")
        }
    }
}
