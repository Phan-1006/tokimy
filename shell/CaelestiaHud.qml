// Le HUD de bureau de Caelestia : le repérer, et le masquer pendant que Tokimy est ouvert.
// Le masquage passe par le mode économie de ressources de Caelestia (voir la commande tokimy) :
// sa configuration n'est jamais modifiée, et tout revient quand Tokimy se ferme.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: c

    readonly property string racine: `${Quickshell.shellDir}/..`
    readonly property string liste: Tokimy.config.replace(/[^\/]*$/, "") + "masquer"
    property var etat: ({ present: false, widgets: [] })
    property bool masque: false
    readonly property bool present: etat.present === true

    function nom(id: string): string {
        return ({
            DesktopWeather: Tokimy.tr("météo", "weather"),
            DesktopTodo: Tokimy.tr("à faire", "to-do"),
            DesktopLyrics: Tokimy.tr("paroles", "lyrics"),
            DesktopNowPlaying: Tokimy.tr("lecture en cours", "now playing"),
            DepthClock: Tokimy.tr("horloge à profondeur", "depth clock"),
            DesktopClock: Tokimy.tr("horloge", "clock"),
            DesktopAgenda: Tokimy.tr("agenda", "calendar"),
            DesktopSystem: Tokimy.tr("système", "system"),
            GithubActivity: "GitHub"
        })[id] ?? id;
    }

    Process {
        id: detection
        command: ["python3", `${c.racine}/scripts/caelestia.py`, "detecter"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { c.etat = JSON.parse(text); } catch (e) {}
            }
        }
    }
    function detecter(): void {
        detection.running = false;
        detection.running = true;
    }
    Component.onCompleted: detecter() // le GIF de la météo du HUD en a besoin dès le départ

    // « caelestia-hud » dans la liste des widgets masqués de Tokimy
    FileView {
        path: c.liste
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: c.masque = text().split("\n").includes("caelestia-hud")
        onLoadFailed: c.masque = false
    }
    function masquer(oui: bool): void {
        Tokimy.agirExistant("masquer", (oui ? "+" : "-") + "caelestia-hud");
        detecter();
    }
}
