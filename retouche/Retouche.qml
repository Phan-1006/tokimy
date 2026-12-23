// Ajouté par Tokimy : trouve les blocs de cette fenêtre, applique les retouches, et permet de les modifier à la souris.
import QtQuick
import Quickshell
import Quickshell.Wayland

Item {
    id: o

    readonly property bool deTokimy: true
    readonly property var fen: QsWindow.window
    readonly property bool edition: Etat.fenetreEditee === o
    property var blocs: [] // { cle, item, calque, opacite, place, echelle }
    property var substituts: []
    property int tic: 0
    property int choisi: -1
    property var avant: null

    anchors.fill: parent
    z: 100000

    Component.onDestruction: Etat.retirer(o)
    onWidthChanged: decouverte.restart()
    onHeightChanged: decouverte.restart()
    Connections { target: o.parent; function onChildrenChanged(): void { if (!o.edition) decouverte.restart(); } }
    Timer { id: decouverte; interval: 40; running: true; onTriggered: o.decouvrir() }
    Connections { target: Etat; function onBlocsChanged(): void { o.appliquer(); } function onApercuChanged(): void { o.appliquer(); } }

    // Sans nos propres éléments ni ceux que Qt ajoute pour dessiner un effet
    function vrais(item: var): var {
        return Array.from(item.children).filter(c => c && !c.deTokimy && c.sourceItem === undefined && c.source?.sourceItem === undefined && c.shadowEnabled === undefined);
    }

    // Un bloc = un groupe d'éléments ; on traverse les grands conteneurs (colonnes, plein écran)
    function decouvrir(): void {
        if (!fen || !fen.screen || edition)
            return;
        // seulement les widgets posés sur le bureau, dans une fenêtre qui couvre l'écran
        const couche = fen.WlrLayershell?.layer ?? WlrLayer.Top;
        if (width < fen.screen.width * 0.9 || height < fen.screen.height * 0.8 || (couche !== WlrLayer.Bottom && couche !== WlrLayer.Background))
            return;
        const connus = blocs, l = [];
        const chercher = (item, chemin, calque) => {
            vrais(item).forEach((c, i) => {
                const cle = chemin + i, enfants = vrais(c), nom = String(c);
                if (nom.startsWith("QQuickRepeater"))
                    return;
                const plein = c.width >= width * 0.9 && c.height >= height * 0.9;
                const grand = c.width > width * 0.5 || c.height > height * 0.5;
                if (enfants.length && chemin.length < 8 && (plein || (grand && /^QQuickItem(_QML_\d+)?\(/.test(nom))))
                    chercher(c, cle + "/", c.layer.enabled || substituts.some(s => s.source === c) ? c : calque);
                else if (!plein)
                    l.push(connus.find(b => b.item === c) ?? { cle: cle, item: c, calque: calque, opacite: c.opacity, place: null, echelle: null });
            });
        };
        chercher(parent, "", null);
        for (const b of l)
            if (!connus.includes(b)) {
                b.item.widthChanged.connect(() => calquesPlusTard.restart());
                b.item.heightChanged.connect(() => calquesPlusTard.restart());
            }
        blocs = l;
        Etat.inscrire(o);
        appliquer();
    }
    function resume(): var {
        return blocs.map(b => { const z = zone(b); return { cle: b.cle, visible: b.item.visible, x: Math.round(z.x), y: Math.round(z.y), l: Math.round(z.width), h: Math.round(z.height) }; });
    }
    function zone(b: var): var { return b?.item?.mapToItem ? b.item.mapToItem(o, 0, 0, b.item.width, b.item.height) : Qt.rect(0, 0, 0, 0); }

    Component { id: place; Translate {} }
    Component { id: echelle; Scale {} }

    function appliquer(): void {
        blocs = blocs.filter(b => b.item?.mapToItem);
        for (const b of blocs) {
            const v = Etat.bloc(b.cle);
            if (!b.place && (v.x || v.y || v.k !== 1)) {
                b.place = place.createObject(o);
                b.echelle = echelle.createObject(o);
                b.echelle.origin.x = Qt.binding(() => b.item.width / 2);
                b.echelle.origin.y = Qt.binding(() => b.item.height / 2);
                b.item.transform = Array.from(b.item.transform).concat([b.echelle, b.place]);
            }
            if (b.place) {
                b.place.x = v.x * width;
                b.place.y = v.y * height;
                b.echelle.xScale = b.echelle.yScale = v.k;
            }
            if (v.cache) {
                b.item.opacity = edition && !Etat.apercu ? 0.25 : 0;
                b.item.enabled = false;
                b.masque = true;
            } else if (b.masque) {
                b.item.opacity = b.opacite;
                b.item.enabled = true;
                b.masque = false;
            }
        }
        calques();
        tic++;
    }

    // Un conteneur avec un effet (ombre…) coupe ce qui en sort : on redessine l'effet sur une zone plus grande
    Timer { id: calquesPlusTard; interval: 100; onTriggered: { o.calques(); o.tic++; } }
    Component { id: substitut; Substitut {} }
    function calques(): void {
        for (const c of new Set(blocs.map(b => b.calque).filter(c => c))) {
            let g = 0, h = 0, d = c.width, b = c.height;
            for (const x of blocs.filter(x => x.calque === c && x.place && x.item.visible)) {
                const z = x.item.mapToItem(c, 0, 0, x.item.width, x.item.height);
                g = Math.min(g, z.x - 30); h = Math.min(h, z.y - 30); d = Math.max(d, z.x + z.width + 30); b = Math.max(b, z.y + z.height + 30);
            }
            const deborde = g < 0 || h < 0 || d > c.width || b > c.height;
            let s = substituts.find(s => s.source === c);
            if (deborde && !s) {
                c.layer.enabled = false;
                s = substitut.createObject(c.parent, { source: c });
                substituts = substituts.concat([s]);
            } else if (!deborde && s) {
                substituts = substituts.filter(x => x !== s);
                s.destroy();
                c.layer.enabled = true;
            }
            if (deborde)
                s.zone = Qt.rect(Math.floor(g), Math.floor(h), Math.ceil(d - g), Math.ceil(b - h));
        }
        // les zones cliquables suivent les blocs
        if (!edition && fen?.mask)
            fen.mask.changed();
    }

    onEditionChanged: {
        const w = fen.WlrLayershell;
        if (edition) {
            avant = { couche: w.layer, clavier: w.keyboardFocus, mask: fen.mask };
            fen.mask = null;
            w.layer = WlrLayer.Overlay;
            w.keyboardFocus = WlrKeyboardFocus.Exclusive;
        } else {
            choisi = -1;
            w.layer = avant.couche;
            w.keyboardFocus = avant.clavier;
            fen.mask = avant.mask;
        }
        appliquer();
        decouverte.restart();
    }
    Timer { interval: 100; repeat: true; running: o.edition; onTriggered: o.tic++ }

    // ---------- Éditeur ----------
    Rectangle {
        readonly property bool deTokimy: true
        parent: o.parent
        z: -100000
        anchors.fill: parent
        visible: o.edition
        color: "#1b1c20"
        Image {
            anchors.fill: parent
            source: o.edition && Etat.fond ? "file://" + Etat.fond.split("/").map(encodeURIComponent).join("/") : ""
            sourceSize.width: 2560
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    component Bouton: Rectangle {
        id: bt
        property string texte
        property bool fort: false
        signal clic
        width: nomBt.width + 26
        height: 36
        radius: 10
        opacity: enabled ? 1 : 0.4
        color: fort ? "#f2f2f5" : survol.containsMouse ? "#3d3f47" : "#2c2e35"
        Text { id: nomBt; anchors.centerIn: parent; text: bt.texte; textFormat: Text.PlainText; color: bt.fort ? "#17181c" : "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
        MouseArea { id: survol; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bt.clic() }
    }

    Loader {
        anchors.fill: parent
        active: o.edition
        sourceComponent: Item {
            id: ed
            readonly property var bloc: o.blocs[o.choisi] ?? null
            readonly property var valeurs: { Etat.blocs; return bloc ? Etat.bloc(bloc.cle) : null; }
            function regler(v: var): void { if (bloc) Etat.regler(bloc.cle, v); }
            function bouger(dx: real, dy: real): void { if (bloc && !Etat.apercu && !Etat.question) regler({ x: valeurs.x + dx / o.width, y: valeurs.y + dy / o.height }); }

            Shortcut { sequence: "Escape"; onActivated: { if (Etat.question) Etat.question = false; else if (Etat.apercu) Etat.apercu = false; else Etat.terminer(); } }
            Shortcut { sequence: "Ctrl+P"; onActivated: if (!Etat.question) Etat.apercu = !Etat.apercu }
            Shortcut { sequence: "Ctrl+Z"; onActivated: if (!Etat.question) Etat.annuler() }
            Shortcut { sequence: "Delete"; onActivated: if (ed.bloc && !Etat.apercu && !Etat.question) ed.regler({ cache: !ed.valeurs.cache }) }
            Repeater {
                model: [["Left", -1, 0], ["Right", 1, 0], ["Up", 0, -1], ["Down", 0, 1]]
                Item {
                    required property var modelData
                    Shortcut { sequence: modelData[0]; onActivated: ed.bouger(modelData[1], modelData[2]) }
                    Shortcut { sequence: "Shift+" + modelData[0]; onActivated: ed.bouger(modelData[1] * 10, modelData[2] * 10) }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: if (Etat.apercu) Etat.apercu = false; else o.choisi = -1
                onWheel: e => e.accepted = true
            }

            Repeater {
                model: o.blocs.length
                Rectangle {
                    id: cadre
                    required property int index
                    readonly property var b: o.blocs[index]
                    readonly property var z_: { o.tic; return o.zone(b); }
                    readonly property bool pris: o.choisi === index
                    visible: !Etat.apercu && (b?.item?.visible ?? false) && z_.width > 1 && z_.height > 1
                    x: z_.x - 8; y: z_.y - 8; width: z_.width + 16; height: z_.height + 16
                    radius: 10
                    color: "transparent"
                    border { width: pris ? 2 : 1; color: pris ? "white" : souris.containsMouse ? "#ccffffff" : "#59ffffff" }
                    MouseArea {
                        id: souris
                        property point depart
                        property var v0
                        property point centre
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        onPressed: e => { o.choisi = cadre.index; depart = mapToItem(o, e.x, e.y); centre = Qt.point(cadre.x + cadre.width / 2, cadre.y + cadre.height / 2); v0 = Etat.bloc(cadre.b.cle); }
                        onPositionChanged: e => {
                            if (!pressed)
                                return;
                            const p = mapToItem(o, e.x, e.y);
                            if (Math.hypot(p.x - depart.x, p.y - depart.y) > 3)
{
                                // le milieu du bloc reste toujours à l'écran
                                const dx = Math.min(o.width, Math.max(0, centre.x + p.x - depart.x)) - centre.x;
                                const dy = Math.min(o.height, Math.max(0, centre.y + p.y - depart.y)) - centre.y;
                                Etat.regler(cadre.b.cle, { x: v0.x + dx / o.width, y: v0.y + dy / o.height });
                            }
                        }
                        onWheel: e => {
                            o.choisi = cadre.index;
                            Etat.regler(cadre.b.cle, { k: Math.min(4, Math.max(0.3, Etat.bloc(cadre.b.cle).k * (1 + e.angleDelta.y / 2400))) });
                        }
                    }
                }
            }

            Rectangle {
                visible: !Etat.apercu
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 28 }
                width: barre.width + 32
                height: barre.height + 28
                radius: 18
                color: "#1f2025"
                border { width: 1; color: "#3d3f47" }
                MouseArea { anchors.fill: parent }
                Column {
                    id: barre
                    anchors.centerIn: parent
                    spacing: 10
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ed.bloc ? Etat.tr("Glisser : déplacer    Molette : taille    Suppr : masquer    Ctrl+Z : annuler", "Drag: move    Scroll: size    Del: hide    Ctrl+Z: undo")
                            : Etat.tr("Cliquez sur un bloc pour le modifier", "Click a block to edit it")
                        color: "#c9cad1"
                        font { family: "Rubik"; pixelSize: 13 }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8
                        Bouton { enabled: ed.bloc !== null; texte: ed.valeurs?.cache ? Etat.tr("Remettre", "Show") : Etat.tr("Masquer", "Hide"); onClic: ed.regler({ cache: !ed.valeurs.cache }) }
                        Bouton { enabled: ed.bloc !== null; texte: Etat.tr("Comme à l'origine", "Reset"); onClic: Etat.reinitialiser(ed.bloc.cle) }
                        Bouton { enabled: Etat.historique.length > 0; texte: Etat.tr("Annuler", "Undo"); onClic: Etat.annuler() }
                        Bouton { texte: Etat.tr("Aperçu", "Preview"); onClic: Etat.apercu = true }
                        Bouton { fort: true; texte: Etat.modifie ? Etat.tr("Appliquer", "Apply") : Etat.tr("Fermer", "Close"); onClic: Etat.modifie ? Etat.repondre(true) : Etat.terminer() }
                    }
                }
            }

            // Des changements attendent l'accord de l'utilisateur
            Rectangle {
                anchors.fill: parent
                visible: Etat.question
                color: "#99000000"
                MouseArea { anchors.fill: parent; hoverEnabled: true; onWheel: e => e.accepted = true }
                Rectangle {
                    anchors.centerIn: parent
                    width: choix.width + 56
                    height: demande.height + 52
                    radius: 18
                    color: "#1f2025"
                    border { width: 1; color: "#3d3f47" }
                    Column {
                        id: demande
                        anchors.centerIn: parent
                        spacing: 18
                        Text { text: Etat.tr("Appliquer vos changements au bureau ?", "Apply your changes to the desktop?"); color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 19; weight: Font.DemiBold } }
                        Row {
                            id: choix
                            spacing: 10
                            Bouton { fort: true; texte: Etat.tr("Appliquer", "Apply"); onClic: Etat.repondre(true) }
                            Bouton { texte: Etat.tr("Ne pas appliquer", "Don't apply"); onClic: Etat.repondre(false) }
                            Bouton { texte: Etat.tr("Continuer l'édition", "Keep editing"); onClic: Etat.question = false }
                        }
                    }
                }
            }
        }
    }
}
