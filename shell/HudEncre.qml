import QtQuick

// Couleurs d'un morceau de widget du HUD, choisies selon le fond juste derrière lui
QtObject {
    id: e
    required property Item hote // le widget : u, teinte, teinteLigne, ajusterLigne
    required property Item morceau
    readonly property real marge: 24 * hote.u // regarde un peu autour, pour que des voisins s'accordent
    readonly property point place: {
        let x = 0, y = 0;
        for (let i = morceau; i && i !== hote; i = i.parent) {
            x += i.x;
            y += i.y;
        }
        return Qt.point(x, y);
    }
    readonly property var zone: {
        const y = Math.max(0, place.y - marge), x = Math.max(0, place.x - marge);
        return [y, Math.max(1, place.y + morceau.height + marge - y), x, Math.max(1, place.x + morceau.width + marge - x)];
    }
    // une couleur qui se perdrait dans le fond laisse la place à la suivante, toujours aussi claire ou foncée que la teinte
    function lisible(c: color, sinon: color): color { return !hote.ajusterLigne || Qt.colorEqual(hote.ajusterLigne(c, zone[0], zone[1], zone[2], zone[3]), c) ? c : sinon; }
    readonly property color teinte: hote.teinteLigne ? hote.teinteLigne(zone[0], zone[1], zone[2], zone[3]) : hote.teinte
    readonly property color texte: lisible(Tokimy.texteHud(teinte, false), teinte)
    readonly property color texte2: lisible(Tokimy.texteHud(teinte, true), texte)
}
