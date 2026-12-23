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
    // Le bureau du HUD refait avec les widgets de Tokimy, aux mêmes pixels et aux mêmes coins,
    // en brouillon : on peut tout déplacer avant d'appliquer. Le HUD est masqué pendant ce temps.
    function reproduire(): void {
        const ecrans = Array.from(Quickshell.screens);
        const e = ecrans.find(s => s.name === Tokimy.ecranEdition) ?? ecrans[0];
        const W = e?.width || 1920, H = e?.height || 1080, t = 1080 / H; // t annule la mise à l'échelle de Tokimy
        const a = etat.widgets ?? [];
        const l = [];
        const poser = (type, x, y, ancre, plus) => l.push(Object.assign({ type: type, x: x / W, y: y / H, ancre: ancre, taille: t, couleur: "shell1" }, plus ?? {}));
        // dégradés et horloge d'abord : derrière le sujet de la photo, comme dans Caelestia
        for (const d of etat.degrades ?? [])
            poser("hud-degrade", d.cote === "droite" ? W : 0, 0, d.cote === "droite" ? "haut-droite" : "haut-gauche", { contenu: `${d.cote} ${d.largeur} ${d.opacite}`, taille: 1, profondeur: true, ombre: false }); // taille 1 : toute la hauteur de l'écran
        if (a.includes("DepthClock"))
            // l'horloge de Caelestia suit la hauteur de l'écran, contrairement aux widgets
            poser("hud-horloge", W / 2, Math.max(20, H * 0.08), "haut", { taille: (etat.horloge?.echelle ?? 0.28) / 0.13, profondeur: etat.horloge?.profondeur !== false, ombre: false });
        else if (a.includes("DesktopClock"))
            poser("hud-horloge", W / 2, Math.max(20, H * 0.08), "haut", { taille: 1, ombre: false });
        if (a.includes("DesktopWeather")) poser("hud-meteo", 110, 70, "haut-gauche");
        if (a.includes("DesktopTodo")) poser("hud-taches", 110, 330, "haut-gauche");
        // le bloc lecteur fait 130 px : son haut tombe à y = 860 comme dans le HUD, les paroles poussent au-dessus
        if (a.includes("DesktopNowPlaying")) poser("hud-musique", 110, 860 + 130, "bas-gauche", { contenu: a.includes("DesktopLyrics") ? "paroles" : "" });
        if (a.includes("DesktopAgenda")) poser("hud-agenda", W - 50, 70, "haut-droite");
        if (a.includes("DesktopSystem")) poser("hud-systeme", W - 50, 330, "haut-droite");
        if (a.includes("GithubActivity")) poser("hud-github", W - 50, 640, "haut-droite");
        if (!l.length)
            return;
        Tokimy.poser(Tokimy.tr("Mon bureau Caelestia", "My Caelestia desktop"), l);
        if (!masque)
            masquer(true);
    }

    function masquer(oui: bool): void {
        Tokimy.agirExistant("masquer", (oui ? "+" : "-") + "caelestia-hud");
        detecter();
    }
}
