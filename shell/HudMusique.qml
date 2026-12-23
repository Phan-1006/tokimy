import QtQuick
import Quickshell.Widgets

// Lecture en cours, comme le HUD de Caelestia : pochette ronde, titre, progression, commandes,
// paroles synchronisées au-dessus et mascotte qui danse sur le titre. Grandit vers le haut
// quand les paroles apparaissent : à ancrer en bas pour que le lecteur ne bouge pas.
Item {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null
    readonly property bool interactif: true // boutons cliquables sur le bureau

    readonly property var l: Tokimy.lecteur
    readonly property bool joue: l?.isPlaying ?? false
    readonly property string titre: {
        const t = (l?.trackTitle ?? "").trim();
        return t && !/^[0.]+$/.test(t) ? t : "";
    }
    readonly property string detail: {
        if (!l) return Tokimy.tr("En attente", "Waiting");
        const a = (l.trackArtist ?? "").trim(), b = (l.trackAlbum ?? "").trim();
        return a && b ? `${a} · ${b}` : a || b || (titre ? Tokimy.tr("Inconnu", "Unknown") : Tokimy.tr("En attente", "Waiting"));
    }

    // Paroles : cinq lignes autour de celle qui est chantée
    // seulement si l'utilisateur les a activées : le titre et l'artiste partent alors vers LRCLIB
    property string contenu: ""
    readonly property bool avecParoles: contenu === "paroles" && !Tokimy.parolesCachees
    readonly property var p: Tokimy.paroles
    readonly property int i: Tokimy.ligneParole
    function ligne(k: int): string { return k >= 0 && k < p.length ? p[k][1] : ""; }

    // Mascottes de Caelestia : une au hasard, une autre à chaque morceau
    readonly property var mascottes: CaelestiaHud.etat.mascottes ?? []
    property int mascotte: 0
    function suivante(): void {
        if (mascottes.length > 1)
            mascotte = (mascotte + 1 + Math.floor(Math.random() * (mascottes.length - 1))) % mascottes.length;
    }
    onTitreChanged: suivante()
    onAvecParolesChanged: suivante()
    Component.onCompleted: mascotte = Math.floor(Math.random() * Math.max(1, mascottes.length))

    readonly property real haut: Math.max(paroles.visible ? paroles.height + 12 * u : 0, danse.visible ? danse.height - entete.diviseurY : 0)
    width: 380 * u
    implicitHeight: haut + lecteur.height

    Column {
        id: paroles
        visible: w.avecParoles && w.p.length > 0
        y: w.haut - 12 * w.u - height
        width: 235 * w.u
        spacing: 7 * w.u

        component Ligne: HudTexte {
            hote: w
            width: paroles.width
            visible: text !== ""
            role: "texte"
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        }
        Ligne { text: w.ligne(w.i - 2); opacity: 0.25; font { pixelSize: 13 * w.u } }
        Ligne { text: w.ligne(w.i - 1); opacity: 0.5; font { pixelSize: 15 * w.u } }
        Ligne {
            id: chantee
            text: w.ligne(w.i) || "·  ·  ·"
            role: "teinte"
            font { pixelSize: 19 * w.u; weight: Font.Bold }
            Behavior on text {
                SequentialAnimation {
                    NumberAnimation { target: chantee; property: "opacity"; to: 0; duration: 90 }
                    PropertyAction {}
                    NumberAnimation { target: chantee; property: "opacity"; to: 1; duration: 200 }
                }
            }
        }
        Ligne { text: w.ligne(w.i + 1); opacity: 0.5; font { pixelSize: 15 * w.u } }
        Ligne { text: w.ligne(w.i + 2); opacity: 0.25; font { pixelSize: 13 * w.u } }
    }

    Column {
        id: lecteur
        y: w.haut
        width: w.width

        HudTitre { id: entete; hote: w; texte: Tokimy.tr("En lecture", "Now playing") }

        Row {
            spacing: 14 * w.u
            ClippingRectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 64 * w.u
                height: width
                radius: width / 2
                color: "transparent"
                Rectangle {
                    anchors.fill: parent
                    visible: pochette.status !== Image.Ready
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: w.teinte }
                        GradientStop { position: 1; color: Qt.darker(w.teinte, 2.2) }
                    }
                }
                Image {
                    id: pochette
                    anchors.fill: parent
                    source: w.l?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: w.width - 64 * w.u - 28 * w.u - (bongo.visible ? 74 * w.u : 0)
                spacing: 4 * w.u
                HudTexte {
                    hote: w
                    width: parent.width
                    text: w.titre || Tokimy.tr("Aucune lecture", "Nothing playing")
                    role: "texte"
                    elide: Text.ElideRight
                    font { pixelSize: 18 * w.u; weight: Font.Bold }
                }
                HudTexte {
                    hote: w
                    width: parent.width
                    text: w.detail
                    role: "texte2"
                    elide: Text.ElideRight
                    font { pixelSize: 13 * w.u }
                }
                Item { width: 1; height: 2 * w.u }
                Rectangle {
                    id: jauge
                    readonly property HudEncre encre: HudEncre { hote: w; morceau: jauge }
                    width: parent.width
                    height: 4 * w.u
                    radius: height / 2
                    color: Qt.rgba(encre.texte.r, encre.texte.g, encre.texte.b, 0.18)
                    Rectangle {
                        width: parent.width * Tokimy.progression
                        height: parent.height
                        radius: parent.radius
                        color: jauge.encre.teinte
                        Behavior on width { NumberAnimation { duration: 250 } }
                    }
                }
                Item { width: 1; height: 4 * w.u }
                Row {
                    id: commandes
                    readonly property HudEncre encre: HudEncre { hote: w; morceau: commandes }
                    spacing: 14 * w.u
                    layer.enabled: w.ombreLignes
                    layer.effect: OmbreHud { teinte: commandes.encre.teinte }
                    component Bouton: MouseArea {
                        property alias icone: symbole.text
                        property alias couleur: symbole.color
                        property alias taille: symbole.font.pixelSize
                        property real repos: 0.8
                        width: 24 * w.u
                        height: width
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        opacity: enabled ? (containsMouse ? 1 : repos) : 0.35
                        Icone { id: symbole; anchors.centerIn: parent; color: commandes.encre.texte; font.pixelSize: 20 * w.u }
                    }
                    Bouton { icone: "skip_previous"; enabled: w.l?.canGoPrevious ?? false; onClicked: w.l.previous() }
                    Bouton {
                        width: 26 * w.u
                        icone: w.joue ? "pause" : "play_arrow"
                        couleur: commandes.encre.teinte
                        taille: 24 * w.u
                        repos: 0.92
                        enabled: w.l?.canTogglePlaying ?? false
                        onClicked: w.l.togglePlaying()
                    }
                    Bouton { icone: "skip_next"; enabled: w.l?.canGoNext ?? false; onClicked: w.l.next() }
                    Bouton {
                        visible: w.contenu === "paroles"
                        icone: "lyrics"
                        couleur: w.avecParoles ? commandes.encre.teinte : commandes.encre.texte2
                        opacity: w.avecParoles ? 1 : 0.45
                        onClicked: Tokimy.parolesCachees = !Tokimy.parolesCachees
                    }
                }
            }
            // Le chat qui tape en rythme, seulement pendant la lecture
            AnimatedImage {
                id: bongo
                anchors.bottom: parent.bottom
                visible: w.joue && source.toString() !== ""
                width: 74 * w.u
                height: 58 * w.u
                source: CaelestiaHud.etat.gif_musique ? `file://${CaelestiaHud.etat.gif_musique}` : ""
                playing: visible
                speed: 0.4 // Caelestia suit le tempo (bpm / 300) : environ 120 bpm ici
                asynchronous: true
                fillMode: Image.PreserveAspectFit
            }
        }
    }

    AnimatedImage {
        id: danse
        visible: w.titre !== "" && w.mascottes.length > 0
        x: w.width - width
        y: w.haut + entete.diviseurY - height
        width: 140 * w.u
        height: 108 * w.u
        source: w.mascottes.length ? `file://${w.mascottes[w.mascotte % w.mascottes.length]}` : ""
        playing: visible && w.joue
        asynchronous: true
        fillMode: Image.PreserveAspectFit
        horizontalAlignment: Image.AlignRight
        verticalAlignment: Image.AlignBottom
    }
}
