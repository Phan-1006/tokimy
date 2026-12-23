import QtQuick

// Contributions GitHub : les 26 dernières semaines, aux couleurs du widget
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: ""

    readonly property var g: Tokimy.github && !Tokimy.github.erreur ? Tokimy.github : null
    readonly property int semaines: 26
    readonly property var niveaux: [0.13, 0.33, 0.53, 0.77, 1]
    // Une case par jour, colonne par semaine (dimanche en haut, comme sur GitHub) ; -1 : jour à venir
    readonly property var cases: {
        const jours = g?.jours ?? [];
        if (!jours.length)
            return [];
        const niveau = {};
        for (const j of jours)
            niveau[j.d] = j.niveau;
        const dernier = new Date(jours[jours.length - 1].d + "T12:00:00");
        const depart = new Date(dernier);
        depart.setDate(dernier.getDate() - dernier.getDay() - 7 * (semaines - 1));
        const sortie = [];
        for (let i = 0; i < semaines * 7; i++) {
            const d = new Date(depart);
            d.setDate(depart.getDate() + i);
            sortie.push(d > dernier ? -1 : (niveau[Qt.formatDate(d, "yyyy-MM-dd")] ?? 0));
        }
        return sortie;
    }
    readonly property string vide: !Tokimy.githubUtilisateur ? Tokimy.tr("GitHub à relier", "Connect GitHub")
        : Tokimy.github === null ? Tokimy.tr("Chargement…", "Loading…")
        : Tokimy.github.erreur === "introuvable" ? Tokimy.tr("Compte introuvable", "Account not found")
        : Tokimy.tr("GitHub injoignable", "GitHub unreachable")
    spacing: 14 * u

    function jours(n: int): string { return Tokimy.tr(`${n} j`, `${n} d`); }

    Row {
        spacing: 12 * w.u
        Icone {
            anchors.verticalCenter: parent.verticalCenter
            text: "commit"
            color: w.teinte
            font.pixelSize: 40 * w.u
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Txt {
                text: w.g ? `@${w.g.utilisateur}` : w.vide
                color: w.teinte
                font { family: w.police; weight: Font.DemiBold; pixelSize: 22 * w.u }
            }
            Txt {
                text: w.g ? Tokimy.tr(`${Tokimy.locale.toString(w.g.total)} contributions cette année`, `${Tokimy.locale.toString(w.g.total)} contributions this year`)
                    : !Tokimy.githubUtilisateur ? Tokimy.tr("Éditeur › Réglages › GitHub", "Editor › Settings › GitHub") : ""
                visible: text !== ""
                color: w.teinte
                opacity: 0.75
                font { family: w.police; pixelSize: 16 * w.u }
            }
        }
    }

    Grid {
        visible: w.cases.length > 0
        rows: 7
        flow: Grid.TopToBottom
        spacing: 3.5 * w.u
        Repeater {
            model: w.cases
            Rectangle {
                required property int modelData
                width: 13 * w.u
                height: width
                radius: 3.2 * w.u
                color: w.teinte
                opacity: modelData < 0 ? 0 : w.niveaux[modelData]
            }
        }
    }

    Txt {
        visible: w.g !== null
        text: w.g ? [Tokimy.tr(`Série : ${w.jours(w.g.serie)}`, `Streak: ${w.jours(w.g.serie)}`),
                     Tokimy.tr(`Record : ${w.jours(w.g.record)}`, `Best: ${w.jours(w.g.record)}`),
                     Tokimy.tr(`Aujourd'hui : ${w.g.aujourdhui}`, `Today: ${w.g.aujourdhui}`)].join("   ·   ") : ""
        color: w.teinte
        opacity: 0.8
        font { family: w.police; pixelSize: 15 * w.u; features: { "tnum": 1 } }
    }
}
