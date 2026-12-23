import QtQuick
import Quickshell
import Quickshell.Io

// Redessine une configuration conky : textes, couleurs, polices, barres, graphiques et alignements.
// Le contenu vient de conky lui-même, voir scripts/conky.lua.
Item {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property bool ombreLignes: false
    property var teinteLigne: null // (y, hauteur) -> couleur lisible à cet endroit, donnée par Hote.qml
    property var ajusterLigne: null // (couleur, y, hauteur) -> même teinte, lisible à cet endroit
    property string contenu: ""
    property var lignes: []
    property real minimum: 0
    property real largeur: 0
    property string souci: ""
    property var histoires: ({}) // graphiques : valeurs passées, par position
    readonly property string chemin: contenu.replace(/^~(?=\/)/, Tokimy.home)

    implicitWidth: lignes.length ? largeur : erreur.visible ? erreur.implicitWidth : 0
    implicitHeight: lignes.length ? colonne.implicitHeight : erreur.visible ? erreur.implicitHeight : 0

    onContenuChanged: { proc.running = false; lignes = []; histoires = {}; souci = ""; depart.restart(); }
    Timer { id: depart; interval: 50; running: true; onTriggered: if (w.contenu) proc.running = true }

    Process {
        id: proc
        command: ["sh", "-c", 'command -v conky >/dev/null || exit 127; [ -r "$TOKIMY_CONKY" ] || exit 126; cd "$(dirname "$TOKIMY_CONKY")" && exec conky -c "$0"', `${Quickshell.shellDir}/../scripts/conky.lua`]
        environment: ({ TOKIMY_CONKY: w.chemin })
        stdout: SplitParser { splitMarker: "\x01fin\x02"; onRead: t => w.lire(t) }
        stderr: SplitParser { onRead: l => { if (/^conky: /.test(l)) w.souci = l.replace(/^conky: /, "").replace(/^.*\/(?=[^\/]+:\d+:)/, ""); } }
        onExited: code => {
            if (code === 127) w.souci = Tokimy.tr("conky n'est pas installé", "conky is not installed");
            else if (code === 126) w.souci = Tokimy.tr("fichier introuvable", "file not found");
        }
    }

    // « Rubik:bold:size=18 » ou « Rubik-18 »
    function lirePolice(t: string, defaut: var): var {
        if (!t.trim())
            return defaut;
        const m = t.split(":"), taille = t.match(/(?:pixel)?size=([\d.]+)/i), px = /pixelsize=/i.test(t);
        const court = m[0].match(/^(.*?)-(\d+)$/);
        const s = taille ? Number(taille[1]) : court ? Number(court[2]) : 0;
        return {
            famille: (court ? court[1] : m[0]).trim() || defaut.famille,
            px: s ? (px ? s : s * 96 / 72) : defaut.px,
            gras: /bold|black|heavy|demi/i.test(m.slice(1).join()), italique: /italic|oblique/i.test(m.slice(1).join())
        };
    }

    function lire(texte: string): void {
        let base = { famille: "", px: 13, gras: false, italique: false }, pol = base, coul = "";
        const lignesLues = [], h = Object.assign({}, histoires);
        let numero = 0;
        texte = texte.replace(/^\n+/, "").replace(/\n$/, "").replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "");
        for (const brut of texte.slice(0, 40000).split("\n").slice(0, 200)) {
            const parts = [];
            let place = "g", x = -1;
            const re = /\x01([mcfraghbs])([^\x02]*)\x02(?:([^\x03\x01]*)\x03)?|([^\x01]+)/g;
            let m;
            while ((m = re.exec(brut))) {
                const [, genre, arg, valeur, mots] = m;
                if (mots !== undefined) parts.push({ t: "texte", v: mots.replace(/\t/g, "    "), c: coul, f: pol, p: place, x: x });
                else if (genre === "m") {
                    const i = arg.indexOf(";");
                    minimum = Number(arg.slice(0, i)) || 0;
                    base = pol = lirePolice(arg.slice(i + 1), base);
                    continue;
                }
                else if (genre === "c") { coul = arg.replace(/^x(?=[0-9a-f]+$)/i, "#"); continue; }
                else if (genre === "f") { pol = lirePolice(arg, base); continue; }
                else if (genre === "r") { place = "d"; x = -1; continue; }
                else if (genre === "a") { place = "c"; x = -1; continue; }
                else if (genre === "g") { place = "g"; x = Number(arg); continue; }
                else if (genre === "h") parts.push({ t: "trait", c: coul, f: pol, p: place, x: x, l: 0, h: 1 });
                else {
                    const d = arg.split(",").map(Number), v = parseFloat((valeur ?? "").replace(",", ".")) || 0;
                    const cle = numero++;
                    if (genre === "s") h[cle] = (h[cle] ?? []).concat([v]).slice(-60);
                    parts.push({ t: genre === "b" ? "barre" : "graphe", v: genre === "b" ? v / 100 : h[cle], c: coul, f: pol, p: place, x: x, h: d[0] || (genre === "b" ? 6 : 25), l: d[1] || 0 });
                }
                x = -1;
            }
            lignesLues.push({ parts: parts, f: pol });
        }
        while (lignesLues.length && !lignesLues[lignesLues.length - 1].parts.length)
            lignesLues.pop();
        histoires = h;
        souci = "";
        lignes = lignesLues;
        Qt.callLater(mesurer);
    }

    function mesurer(): void {
        let l = Math.max(minimum * u, 40 * u);
        for (let i = 0; i < repetiteur.count; i++)
            l = Math.max(l, repetiteur.itemAt(i)?.naturel ?? 0);
        // évite que le widget tremble quand un chiffre change de largeur
        if (l > largeur || l < largeur * 0.9)
            largeur = Math.ceil(l);
    }
    onUChanged: { largeur = 0; Qt.callLater(mesurer); }
    onPoliceChanged: { largeur = 0; Qt.callLater(mesurer); }

    Txt {
        id: erreur
        visible: w.souci !== "" && !w.lignes.length && Tokimy.edition && !Tokimy.apercu
        text: `Conky : ${w.souci}`
        color: w.teinte
        font { family: "Rubik"; pixelSize: 16 }
    }

    component Partie: Item {
        id: e
        property var d
        property real avance: 0 // ${goto} : vide à gauche pour atteindre la colonne demandée
        property color teinte: w.teinte // couleur par défaut de la ligne
        property real ly: 0 // place de la ligne dans le widget
        property real lh: 0
        property real reste: 0 // largeur disponible pour les barres sans largeur fixée
        readonly property bool mots: d.t === "texte"
        readonly property bool etire: !mots && !d.l
        readonly property color encre: !d.c || Qt.color(d.c).valid === false ? teinte : w.ajusterLigne ? w.ajusterLigne(Qt.color(d.c), ly, lh) : d.c
        implicitWidth: avance + (mots ? texte.implicitWidth : etire ? reste : d.l * w.u)
        implicitHeight: mots ? texte.implicitHeight : d.h * w.u + 6 * w.u
        Txt {
            id: texte
            x: e.avance
            visible: e.mots
            text: e.mots ? e.d.v : ""
            color: e.encre
            // la police choisie dans Tokimy remplace celle de conky
            font { family: w.police && w.police !== "Rubik" ? w.police : e.d.f.famille || "Rubik"; pixelSize: Math.max(1, e.d.f.px * w.u); bold: e.d.f.gras; italic: e.d.f.italique }
        }
        Rectangle {
            visible: e.d.t === "trait" || e.d.t === "barre"
            anchors.verticalCenter: parent.verticalCenter
            x: e.avance
            width: parent.width - x
            height: Math.max(1, e.d.h * w.u) || 1
            radius: height / 2
            color: e.d.t === "trait" ? e.encre : Qt.alpha(e.encre, 0.25)
            opacity: e.d.t === "trait" ? 0.6 : 1
            Rectangle {
                visible: e.d.t === "barre"
                width: parent.width * Math.min(1, Math.max(0, e.d.v || 0))
                height: parent.height
                radius: parent.radius
                color: e.encre
            }
        }
        Row {
            id: graphe
            readonly property var valeurs: e.d.t === "graphe" ? e.d.v : []
            readonly property real maxi: Math.max(1, ...valeurs)
            visible: e.d.t === "graphe"
            anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 3 * w.u }
            Repeater {
                model: graphe.valeurs.length
                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: (e.width - e.avance) / 60
                    height: Math.max(1, (graphe.valeurs[index] ?? 0) / graphe.maxi * e.d.h * w.u)
                    color: Qt.alpha(e.encre, 0.75)
                }
            }
        }
    }

    Column {
        id: colonne
        width: w.largeur
        Repeater {
            id: repetiteur
            model: w.lignes.length
            Item {
                id: ligne
                required property int index
                readonly property var parts: w.lignes[index]?.parts ?? []
                readonly property real naturel: gauche.fixe + centre.fixe + droite.fixe + (droite.fixe ? 16 * w.u : 0)
                width: w.largeur
                height: Math.max(gauche.height, centre.height, droite.height, parts.length ? 0 : (w.lignes[index]?.f.px ?? 13) * 1.2 * w.u)
                // regarde aussi autour, pour que des lignes voisines ne changent pas de couleur une fois sur deux
                readonly property real zoneY: Math.max(0, y - 40 * w.u)
                readonly property real zoneH: Math.min(w.height, y + height + 40 * w.u) - zoneY
                property color teinte: w.teinteLigne ? w.teinteLigne(zoneY, zoneH) : w.teinte
                Behavior on teinte { ColorAnimation { duration: 250 } }
                layer.enabled: w.ombreLignes && parts.length > 0
                layer.effect: Ombre { teinte: ligne.teinte; clair: 0.8 }
                onNaturelChanged: Qt.callLater(w.mesurer)

                component Groupe: Row {
                    id: g
                    property string cote
                    readonly property var parts: ligne.parts.filter(p => p.p === cote)
                    // largeur sans les barres extensibles, qui se partagent ce qui reste
                    readonly property real fixe: { let s = 0; for (const c of children) if (c.d && !c.etire) s = Math.max(s, 0) + c.width; return s; }
                    readonly property int extensibles: parts.filter(p => p.t !== "texte" && !p.l).length
                    readonly property real part: extensibles ? Math.max(0, (w.largeur - gauche.fixe - centre.fixe - droite.fixe) / extensibles) : 0
                    Repeater {
                        model: g.parts.length
                        Partie {
                            required property int index
                            readonly property var brut: g.parts[index] ?? { t: "texte", v: "", c: "", f: { famille: "", px: 13 }, x: -1, h: 0, l: 0 }
                            d: brut
                            teinte: ligne.teinte
                            ly: ligne.zoneY
                            lh: ligne.zoneH
                            reste: g.part
                            anchors.verticalCenter: parent?.verticalCenter
                            avance: brut.x >= 0 ? Math.max(0, brut.x * w.u - x) : 0
                        }
                    }
                }
                Groupe { id: gauche; cote: "g" }
                Groupe { id: centre; cote: "c"; anchors.horizontalCenter: parent.horizontalCenter }
                Groupe { id: droite; cote: "d"; anchors.right: parent.right }
            }
        }
    }
}
