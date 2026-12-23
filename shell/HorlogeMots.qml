import QtQuick

Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    spacing: -6 * u

    // Arrondi aux 5 minutes, comme à l'oral
    readonly property var lignes: {
        const total = Math.round((Tokimy.date.getHours() * 60 + Tokimy.date.getMinutes()) / 5) * 5;
        const m = total % 60, H = Math.floor(total / 60) % 24;
        return Tokimy.francais ? enFrancais(H, m) : enAnglais(H, m);
    }
    function enFrancais(H: int, m: int): var {
        const n = ["", "une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze"];
        const apres = m > 30;
        const k = (H + (apres ? 1 : 0)) % 24;
        const nom = k === 0 ? "minuit" : k === 12 ? "midi" : `${n[k % 12]} heure${k % 12 === 1 ? "" : "s"}`;
        const demi = k % 12 === 0 ? "et demi" : "et demie";
        const suite = ({ 0: "", 5: "cinq", 10: "dix", 15: "et quart", 20: "vingt", 25: "vingt-cinq", 30: demi,
            35: "moins vingt-cinq", 40: "moins vingt", 45: "moins le quart", 50: "moins dix", 55: "moins cinq" })[m];
        return ["il est", nom, suite].filter(s => s);
    }
    function enAnglais(H: int, m: int): var {
        const n = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"];
        const k = n[(H + (m > 30 ? 1 : 0)) % 12];
        if (m === 0)
            return ["it is", k, "o'clock"];
        const e = ({ 5: "five", 10: "ten", 15: "quarter", 20: "twenty", 25: "twenty-five", 30: "half" })[m > 30 ? 60 - m : m];
        return ["it is", `${e} ${m > 30 ? "to" : "past"}`, k];
    }

    Repeater {
        model: h.lignes
        Txt {
            required property string modelData
            required property int index
            text: modelData
            color: h.teinte
            opacity: index === 0 ? 0.7 : 1
            font { family: h.police; weight: index === 1 ? Font.Bold : Font.Light; pixelSize: (index === 0 ? 38 : 78) * h.u }
        }
    }
}
