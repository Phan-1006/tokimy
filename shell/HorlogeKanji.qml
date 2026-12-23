import QtQuick

// Heure et date en japonais, à la verticale, de droite à gauche
Row {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // Rubik n'a pas de kanji
    readonly property string famille: police && police !== "Rubik" ? police : "Noto Sans CJK JP"
    spacing: 14 * u

    function nombre(n: int): string {
        const c = "〇一二三四五六七八九", d = Math.floor(n / 10);
        return n === 0 ? c[0] : (d > 1 ? c[d] : "") + (d ? "十" : "") + (n % 10 ? c[n % 10] : "");
    }

    component Colonne: Column {
        id: colonne
        property string mots
        property real taille
        property int graisse: Font.Bold
        spacing: -taille * 0.32
        Repeater {
            model: colonne.mots.split("")
            Txt {
                required property string modelData
                anchors.horizontalCenter: parent?.horizontalCenter
                text: modelData
                color: h.teinte
                font { family: h.famille; weight: colonne.graisse; pixelSize: colonne.taille }
            }
        }
    }

    Colonne {
        mots: `${h.nombre(Tokimy.date.getMonth() + 1)}月${h.nombre(Tokimy.date.getDate())}日${"日月火水木金土"[Tokimy.date.getDay()]}曜日`
        taille: 28 * h.u
        graisse: Font.Medium
        opacity: 0.85
        topPadding: 14 * h.u
    }
    Colonne { mots: `${h.nombre(Tokimy.date.getMinutes())}分`; taille: 88 * h.u; graisse: Font.Light }
    Colonne { mots: `${h.nombre(Tokimy.heure24 ? Tokimy.date.getHours() : Tokimy.date.getHours() % 12 || 12)}時`; taille: 88 * h.u }
}
