// Ajouté par Tokimy : retouches (position, taille, masqué) des widgets de cette configuration.
// Pour l'enlever : tokimy origine <nom>
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: r

    readonly property string nom: Quickshell.shellDir.replace(/\/+$/, "").split("/").pop()
    readonly property bool francais: (Quickshell.env("LANG") || "").startsWith("fr")
    function tr(fr: string, en: string): string { return francais ? fr : en; }

    property var blocs: ({}) // chemin du bloc -> { x, y (fractions de l'écran), k (échelle), cache }
    property var historique: []
    property string derniereCle: ""
    property real derniereDate: 0
    property bool edition: false
    property bool apercu: false // sans cadres ni barre
    onEditionChanged: apercu = false
    property string fond: ""
    property var fenetres: [] // fenêtres modifiables ; on modifie la première
    readonly property var fenetreEditee: edition ? fenetres[0] ?? null : null

    function inscrire(f: var): void { if (!fenetres.includes(f)) fenetres = fenetres.concat([f]); }
    function retirer(f: var): void { fenetres = fenetres.filter(x => x !== f); }

    function bloc(cle: string): var { return Object.assign({ x: 0, y: 0, k: 1, cache: false }, blocs[cle] ?? {}); }
    function noter(l: var, cle: string): void {
        const t = Date.now();
        if (!cle || cle !== derniereCle || t - derniereDate > 1000)
            historique = historique.concat([blocs]).slice(-50);
        derniereCle = cle;
        derniereDate = t;
        blocs = l;
    }
    function regler(cle: string, v: var): void {
        const l = Object.assign({}, blocs);
        l[cle] = Object.assign(bloc(cle), v);
        noter(l, cle + Object.keys(v).join());
    }
    function reinitialiser(cle: string): void {
        const l = Object.assign({}, blocs);
        delete l[cle];
        noter(l, "");
    }
    function annuler(): void {
        if (!historique.length)
            return;
        blocs = historique[historique.length - 1];
        historique = historique.slice(0, -1);
        derniereCle = "";
    }
    // Brouillon : rien n'est gardé sans l'accord de l'utilisateur
    property string reference: "{}"
    property bool question: false
    readonly property bool modifie: edition && JSON.stringify(blocs) !== reference
    function terminer(): void {
        apercu = false;
        if (modifie) question = true;
        else fermer();
    }
    function repondre(garder: bool): void {
        if (garder) ecrire();
        else blocs = JSON.parse(reference);
        fermer();
    }
    function fermer(): void {
        question = false;
        historique = [];
        edition = false;
    }
    function ecrire(): void {
        reference = JSON.stringify(blocs);
        fichier.setText(JSON.stringify({ version: 1, blocs: blocs }, null, 2) + "\n");
    }

    FileView {
        id: fichier
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/tokimy/retouches/${r.nom}.json`
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try {
            const l = JSON.parse(fichier.text()).blocs, propre = {};
            const nombre = (v, bas, haut, defaut) => typeof v === "number" && isFinite(v) ? Math.min(haut, Math.max(bas, v)) : defaut;
            for (const c in l)
                propre[c] = { x: nombre(l[c].x, -1, 1, 0), y: nombre(l[c].y, -1, 1, 0), k: nombre(l[c].k, 0.3, 4, 1), cache: l[c].cache === true };
            blocs = propre;
        } catch (e) {}
    }

    IpcHandler {
        target: "tokimy_retouche"
        function editer(fond: string): string {
            if (!r.fenetres.length)
                return "aucune";
            r.fond = fond;
            r.historique = [];
            r.reference = JSON.stringify(r.blocs);
            r.edition = true;
            return "ok";
        }
        function terminer(): void { r.terminer(); }
        function etat(): string {
            return JSON.stringify({ edition: r.edition, modifie: r.modifie, question: r.question, apercu: r.apercu, fenetres: r.fenetres.length, blocs: r.blocs, trouves: r.fenetres[0]?.resume() ?? [] });
        }
    }
}
