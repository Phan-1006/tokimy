//@ pragma UseQApplication
// Tokimy : fond d'écran < widgets « profonds » < sujet de la photo < autres widgets < fenêtres.
// L'éditeur passe la même fenêtre au premier plan, avec le fond d'écran dessous.

import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool edition: Tokimy.edition && Tokimy.ecranEdition === modelData.name
            readonly property real echelle: height / 1080
            property var hotes: ({})
            readonly property var choisi: edition ? hotes[Tokimy.selection] ?? null : null

            function noter(id: string, item: var): void {
                const h = Object.assign({}, hotes);
                if (item) h[id] = item; else delete h[id];
                hotes = h;
            }

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "tokimy"
            WlrLayershell.layer: edition ? WlrLayer.Overlay : WlrLayer.Bottom
            WlrLayershell.keyboardFocus: edition ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            anchors { top: true; bottom: true; left: true; right: true }

            // Hors édition, seuls les widgets avec des boutons captent la souris
            Region { id: toutCliquable; item: scene }
            mask: edition ? toutCliquable : boutons
            Region {
                id: boutons
                regions: Object.values(win.hotes).filter(h => h.interactif).map(h => h.region)
            }

            Item {
                id: scene
                anchors.fill: parent
                focus: true

                // Raccourcis de fenêtre : ils marchent même quand un champ de texte a le focus
                Shortcut { sequence: "Escape"; enabled: win.edition; onActivated: Tokimy.basculerEdition() }
                Shortcut { sequence: "Ctrl+Q"; enabled: win.edition; onActivated: Tokimy.quitter() }

                // Un champ qui disparaît (onglet, sélection, éditeur fermé) emporte le focus : on le reprend
                readonly property Item cibleClavier: Window.activeFocusItem
                onCibleClavierChanged: Qt.callLater(reprendre)
                function reprendre(): void {
                    const f = Window.activeFocusItem;
                    if (win.edition && (!f || !f.visible || f === Window.contentItem))
                        forceActiveFocus();
                }
                Connections {
                    target: win
                    function onEditionChanged(): void { scene.forceActiveFocus(); }
                }

                Keys.onPressed: e => {
                    if (!win.edition)
                        return;
                    const w = Tokimy.widget(Tokimy.selection);
                    const pas = (e.modifiers & Qt.ShiftModifier) ? 10 : 1;
                    const bouger = (dx, dy) => { if (w) Tokimy.regler(w.id, { x: Math.min(1, Math.max(0, w.x + dx * pas / width)), y: Math.min(1, Math.max(0, w.y + dy * pas / height)) }); };
                    if (e.key === Qt.Key_Z && (e.modifiers & Qt.ControlModifier)) Tokimy.annuler();
                    else if (!scene.activeFocus) return; // on écrit dans un champ du panneau
                    else if (e.key === Qt.Key_Delete && w) Tokimy.supprimer(w.id);
                    else if (e.key === Qt.Key_Left) bouger(-1, 0);
                    else if (e.key === Qt.Key_Right) bouger(1, 0);
                    else if (e.key === Qt.Key_Up) bouger(0, -1);
                    else if (e.key === Qt.Key_Down) bouger(0, 1);
                    else return;
                    e.accepted = true;
                }

                Rectangle { anchors.fill: parent; visible: win.edition; color: "#1b1c20" }
                Image {
                    anchors.fill: parent
                    visible: win.edition
                    source: win.edition && Tokimy.fond ? `file://${Tokimy.fond}` : ""
                    sourceSize.width: 2560
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: win.edition
                    onClicked: { Tokimy.selection = ""; scene.forceActiveFocus(); }
                }

                Repeater {
                    model: ScriptModel { values: Tokimy.ids }
                    Hote {
                        required property string modelData
                        wid: modelData
                        edition: win.edition
                        echelle: win.echelle
                        onSaisi: scene.forceActiveFocus()
                        Component.onCompleted: win.noter(wid, this)
                        Component.onDestruction: win.noter(wid, null)
                    }
                }

                Image {
                    z: 2
                    anchors.fill: parent
                    source: Tokimy.decoupe ? `file://${Tokimy.decoupe}` : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 400 } }
                }

                // Repères de centrage
                Rectangle { z: 4; visible: win.choisi?.aimanteX ?? false; anchors.horizontalCenter: parent.horizontalCenter; width: 1; height: parent.height; color: "#ccffffff" }
                Rectangle { z: 4; visible: win.choisi?.aimanteY ?? false; anchors.verticalCenter: parent.verticalCenter; height: 1; width: parent.width; color: "#ccffffff" }

                Rectangle {
                    z: 5
                    visible: win.choisi !== null
                    x: (win.choisi?.x ?? 0) - 10
                    y: (win.choisi?.y ?? 0) - 10
                    width: (win.choisi?.width ?? 0) + 20
                    height: (win.choisi?.height ?? 0) + 20
                    radius: 10
                    color: "transparent"
                    border { width: 2; color: "white" }
                    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 8; color: "transparent"; border { width: 1; color: "#80000000" } }
                }

                Loader {
                    id: panneau
                    z: 6
                    active: win.edition
                    width: 380
                    height: parent.height - 48
                    y: 24
                    x: item?.aGauche ? 24 : parent.width - width - 24
                    source: "Panneau.qml"
                    Connections {
                        target: win.edition ? panneau.item : null
                        function onPlacer(): void { win.choisi?.placer(); }
                    }
                }
            }
        }
    }
}
