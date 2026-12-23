// Mises à jour de Tokimy et modèle de l'effet de profondeur, depuis l'interface (Réglages)
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: i

    readonly property string racine: `${Quickshell.shellDir}/..`
    readonly property string reglages: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/tokimy/installation.json`

    property bool automatique: true // vérifier toutes les 6 h
    property string langue: "en"    // langue de l'interface : anglais par défaut
    property var maj: null          // { git, version, date, derriere, nouveautes, local, erreur }
    property bool enCours: false
    property string resultat: ""    // après « Mettre à jour » : ok, local, diverge, reseau, pull…
    property var modele: null       // { pret }
    property bool telechargement: false
    property bool echecModele: false
    property string signale: ""
    readonly property int disponibles: maj?.derriere ?? 0

    FileView {
        id: fichier
        path: i.reglages
        printErrors: false
        onLoaded: {
            try {
                const p = JSON.parse(text());
                i.automatique = p.automatique !== false;
                i.langue = p.langue === "fr" ? "fr" : "en";
            } catch (e) {}
        }
    }
    // Préférences de l'interface, enregistrées tout de suite (hors brouillon)
    function ecrire(): void {
        fichier.setText(JSON.stringify({ automatique: automatique, langue: langue }) + "\n");
    }
    function regler(auto: bool): void {
        automatique = auto;
        ecrire();
    }
    function choisirLangue(l: string): void {
        langue = l === "fr" ? "fr" : "en";
        ecrire();
    }

    component Appel: Process {
        id: appel
        property var suite: null
        function lancer(action: string, f: var): void {
            running = false;
            suite = f;
            command = ["python3", `${i.racine}/scripts/installation.py`, action];
            running = true;
        }
        stdout: StdioCollector {
            id: sortie
            onStreamFinished: {
                let v;
                try { v = JSON.parse(sortie.text); } catch (e) { v = { ok: false, erreur: "illisible" }; }
                if (appel.suite) appel.suite(v);
            }
        }
    }
    Appel { id: verification }
    Appel { id: application }
    Appel { id: etatModele }

    Timer {
        interval: 6 * 3600000
        running: i.automatique
        repeat: true
        triggeredOnStart: true
        onTriggered: i.verifier()
    }

    function verifier(): void {
        if (enCours)
            return;
        enCours = true;
        verification.lancer("verifier", v => {
            i.maj = v;
            i.enCours = false;
            // une seule notification par nouvelle version trouvée
            const cle = `${v.version}:${v.derriere}`;
            if ((v.derriere ?? 0) > 0 && cle !== i.signale) {
                i.signale = cle;
                Quickshell.execDetached(["notify-send", "-a", "Tokimy", "-i", "tokimy",
                    Tokimy.tr("Mise à jour de Tokimy", "Tokimy update"),
                    Tokimy.tr("Nouveautés disponibles : éditeur › Réglages › Mettre à jour.", "Updates available: editor › Settings › Update.")]);
            }
        });
    }
    function mettreAJour(): void {
        if (enCours)
            return;
        enCours = true;
        resultat = "";
        application.lancer("appliquer", v => {
            i.enCours = false;
            i.resultat = v.ok ? "ok" : (v.erreur || "pull");
            if (v.ok)
                i.maj = Object.assign({}, i.maj, { derriere: 0, nouveautes: [], version: v.version, date: v.date });
        });
    }
    // Quitter puis relancer, pour charger les nouveaux fichiers
    function relancer(): void {
        Quickshell.execDetached(["bash", "-c", `"${racine}/tokimy" stop; sleep 1; "${racine}/tokimy" start`]);
    }

    function verifierModele(): void {
        etatModele.lancer("modele", v => { i.modele = v; });
    }
    Process {
        id: profondeur
        command: ["bash", `${i.racine}/tokimy`, "setup-depth"]
        onExited: code => {
            i.telechargement = false;
            i.echecModele = code !== 0;
            i.verifierModele();
        }
    }
    function telechargerModele(): void {
        if (profondeur.running)
            return;
        echecModele = false;
        telechargement = true;
        profondeur.running = true;
    }
}
