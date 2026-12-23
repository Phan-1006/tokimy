import QtQuick

// Texte d'un widget du HUD, avec sa propre couleur et sa propre ombre
Txt {
    id: t
    required property Item hote
    property string role: "texte" // texte, texte2 ou teinte
    readonly property HudEncre encre: HudEncre { hote: t.hote; morceau: t }
    color: encre[role]
    font.family: hote.police
    layer.enabled: hote.ombreLignes && text !== ""
    layer.effect: OmbreHud { teinte: t.color }
}
