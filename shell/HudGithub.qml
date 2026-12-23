import QtQuick
import QtQuick.Layouts

// GitHub, comme le HUD de Caelestia : 16 semaines de contributions, record, dépôts, étoiles,
// abonnés et activité récente. Compte connecté à gh, sinon le compte public choisi dans Réglages.
Column {
    id: w
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: false // ombre dessinée ici, celle du HUD
    property var teinteLigne: null // couleurs selon le fond derrière chaque morceau, données par Hote.qml
    property var ajusterLigne: null

    property string contenu: "" // « prives » : montrer aussi les projets privés dans l'activité
    readonly property var g: Tokimy.hudGithub
    readonly property bool ok: g !== null && !g.erreur
    readonly property date maintenant: Tokimy.date

    function depuis(iso: string): string {
        const t = Date.parse(iso);
        if (!iso || isNaN(t)) return "";
        const min = Math.floor(Math.max(0, maintenant - t) / 60000);
        if (min < 60) return `${Math.max(1, min)} min`;
        const h = Math.floor(min / 60);
        if (h < 24) return `${h} h`;
        const j = Math.floor(h / 24);
        return j < 30 ? `${j} ${Tokimy.tr("j", "d")}` : `${Math.floor(j / 30)} mo`;
    }
    function niveau(n: int, teinte: color, texte: color): color {
        if (n <= 0) return Qt.rgba(texte.r, texte.g, texte.b, 0.12);
        return n === 1 ? Qt.rgba(teinte.r, teinte.g, teinte.b, 0.32) : n === 2 ? Qt.rgba(teinte.r, teinte.g, teinte.b, 0.62) : teinte;
    }

    width: 560 * u

    HudTitre { hote: w; texte: w.ok ? `GitHub · @${w.g.login}` : "GitHub" }

    HudTexte {
        hote: w
        visible: !w.ok
        width: w.width
        wrapMode: Text.Wrap
        text: w.g === null ? Tokimy.tr("Chargement…", "Loading…")
            : w.g.erreur === "compte" ? Tokimy.tr("Connectez gh (gh auth login) ou choisissez un compte GitHub dans Réglages", "Log in with gh (gh auth login) or pick a GitHub account in Settings")
            : Tokimy.tr("GitHub injoignable", "GitHub unreachable")
        role: "texte2"
        font { pixelSize: 14 * w.u }
    }

    RowLayout {
        visible: w.ok
        width: w.width
        spacing: 22 * w.u

        // 16 semaines en colonnes, du dimanche au samedi
        Row {
            spacing: 4 * w.u
            Repeater {
                model: w.ok ? w.g.semaines : []
                Column {
                    id: semaine
                    readonly property HudEncre encre: HudEncre { hote: w; morceau: semaine }
                    layer.enabled: w.ombreLignes
                    layer.effect: OmbreHud { teinte: semaine.encre.teinte }
                    required property var modelData
                    spacing: 4 * w.u
                    Repeater {
                        model: semaine.modelData
                        Rectangle {
                            required property var modelData
                            width: 16 * w.u
                            height: width
                            radius: 4 * w.u
                            color: w.niveau(modelData.niveau ?? 0, semaine.encre.teinte, semaine.encre.texte)
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 6 * w.u
            Row {
                Layout.fillWidth: true // sans ligne qui remplit, la colonne ne peut pas s'élargir
                spacing: 8 * w.u
                HudTexte {
                    hote: w
                    id: total
                    text: w.ok ? String(w.g.total) : "0"
                    role: "teinte"
                    font { pixelSize: 40 * w.u; weight: Font.Bold }
                }
                HudTexte {
                    hote: w
                    anchors.baseline: total.baseline
                    text: Tokimy.tr("contrib. / an", "contrib. / yr")
                    role: "texte2"
                    font { pixelSize: 14 * w.u }
                }
            }
            Row {
                Layout.fillWidth: true
                spacing: 5 * w.u
                Icone {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "local_fire_department"
                    color: record.color
                    font.pixelSize: 20 * w.u
                }
                HudTexte {
                    id: record
                    hote: w
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tokimy.tr(`Record : ${w.g?.record ?? 0} jours`, `Best: ${w.g?.record ?? 0} days`)
                    role: "teinte"
                    font { pixelSize: 14 * w.u }
                }
            }
            Repeater {
                model: [
                    [w.g?.repos ?? 0, Tokimy.tr("repos", "repos")],
                    [w.g?.etoiles ?? 0, Tokimy.tr("étoiles", "stars")],
                    [w.g?.abonnes ?? 0, Tokimy.tr("abonnés", "followers")]
                ]
                Row {
                    id: chiffre
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 8 * w.u
                    HudTexte {
                        hote: w
                        id: nombre
                        text: String(chiffre.modelData[0])
                        role: "texte"
                        font { pixelSize: 22 * w.u; weight: Font.Bold }
                    }
                    HudTexte {
                        hote: w
                        anchors.baseline: nombre.baseline
                        text: chiffre.modelData[1]
                        role: "texte2"
                        font { pixelSize: 14 * w.u }
                    }
                }
            }
        }
    }

    Item { visible: w.ok; width: 1; height: 16 * w.u }
    HudTexte {
        hote: w
        visible: w.ok
        text: Tokimy.tr("Activité récente · 16 semaines", "Recent activity · 16 weeks")
        role: "texte2"
        font { pixelSize: 13 * w.u }
    }
    Item { visible: w.ok; width: 1; height: 8 * w.u }

    Column {
        visible: w.ok
        width: w.width
        spacing: 7 * w.u
        Repeater {
            model: w.ok ? ((w.contenu === "prives" ? w.g.activite_privee : null) ?? w.g.activite).slice(0, 4) : []
            RowLayout {
                id: action
                required property var modelData
                width: w.width
                spacing: 12 * w.u
                HudTexte {
                    hote: w
                    Layout.preferredWidth: 96 * w.u
                    text: action.modelData.depot
                    role: "teinte"
                    elide: Text.ElideRight
                    font { pixelSize: 13 * w.u }
                }
                HudTexte {
                    hote: w
                    Layout.fillWidth: true
                    text: action.modelData.titre
                    role: "texte"
                    elide: Text.ElideRight
                    font { pixelSize: 13 * w.u }
                }
                HudTexte {
                    hote: w
                    text: w.depuis(action.modelData.date)
                    role: "texte2"
                    font { pixelSize: 13 * w.u }
                }
            }
        }
    }

    Item { visible: w.ok; width: 1; height: 12 * w.u }
    RowLayout {
        visible: w.ok
        width: w.width
        HudTexte {
            hote: w
            visible: w.g?.commits !== null && w.g?.commits !== undefined
            text: `${w.g?.commits ?? 0} commits · ${w.g?.prs ?? 0} PRs · ${w.g?.issues ?? 0} issues`
            role: "texte2"
            font { pixelSize: 13 * w.u }
        }
        Item { Layout.fillWidth: true }
        HudTexte {
            hote: w
            text: w.g?.maj ? Tokimy.tr(`synchro il y a ${w.depuis(w.g.maj)}`, `synced ${w.depuis(w.g.maj)} ago`) : ""
            role: "texte2"
            font { pixelSize: 13 * w.u }
        }
    }
}
