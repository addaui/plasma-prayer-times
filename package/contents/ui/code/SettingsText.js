.pragma library
.import "L10n.js" as L10n
.import "SettingsAr.js" as Ar
.import "SettingsId.js" as Id
.import "SettingsEs.js" as Es
.import "SettingsFr.js" as Fr
.import "SettingsTr.js" as Tr
.import "SettingsFa.js" as Fa
.import "SettingsUr.js" as Ur
.import "SettingsHi.js" as Hi
.import "SettingsZh.js" as Zh

// Text of the settings pages. The English wording is the key, so a page reads
// normally and a missing translation still shows something sensible.
var TABLES = { ar: Ar.TEXTS, id: Id.TEXTS, es: Es.TEXTS, fr: Fr.TEXTS, tr: Tr.TEXTS, fa: Fa.TEXTS, ur: Ur.TEXTS, hi: Hi.TEXTS, zh: Zh.TEXTS };

function languageFor(settingsMode, widgetMode, uiLanguages) {
    return L10n.resolveLanguage(L10n.isSupported(settingsMode) ? settingsMode : widgetMode, uiLanguages);
}

function translate(lang, text, values) {
    var table = TABLES[lang];
    var out = table && table[text] !== undefined ? table[text] : text;
    for (var name in values || {}) {
        out = out.split("{" + name + "}").join(String(values[name]));
    }
    return out;
}
