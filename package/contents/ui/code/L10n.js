.pragma library
.import "L10nAr.js" as Ar
.import "L10nEn.js" as En
.import "L10nId.js" as Id
.import "L10nEs.js" as Es
.import "L10nFr.js" as Fr
.import "L10nTr.js" as Tr
.import "L10nFa.js" as Fa
.import "L10nUr.js" as Ur
.import "L10nHi.js" as Hi
.import "L10nZh.js" as Zh

var CATALOGS = [Ar, En, Id, Es, Fr, Tr, Fa, Ur, Hi, Zh];
var FALLBACK = "en";

function catalogFor(lang) {
    for (var i = 0; i < CATALOGS.length; i++) {
        if (CATALOGS[i].id === lang) {
            return CATALOGS[i];
        }
    }
    return En;
}

function supported() {
    var out = [];
    for (var i = 0; i < CATALOGS.length; i++) {
        out.push({ id: CATALOGS[i].id, nativeName: CATALOGS[i].nativeName });
    }
    return out;
}

function isSupported(lang) {
    return CATALOGS.some(function (cat) { return cat.id === lang; });
}

function isRtl(lang) {
    return catalogFor(lang).direction === "rtl";
}

function resolveLanguage(mode, uiLanguages) {
    if (isSupported(mode)) {
        return mode;
    }
    var langs = [];
    if (uiLanguages && typeof uiLanguages === "string") {
        langs = uiLanguages.split(":");
    } else if (uiLanguages && uiLanguages.length !== undefined) {
        for (var i = 0; i < uiLanguages.length; i++) {
            langs.push(String(uiLanguages[i]));
        }
    }
    for (var j = 0; j < langs.length; j++) {
        var base = langs[j].toLowerCase().split(/[-_.@]/)[0];
        if (isSupported(base)) {
            return base;
        }
    }
    return FALLBACK;
}

function convertDigits(text, set) {
    var out = "";
    for (var i = 0; i < text.length; i++) {
        var c = text.charAt(i);
        var code = c.charCodeAt(0);
        out += (code >= 48 && code <= 57) ? set.charAt(code - 48) : c;
    }
    return out;
}

function fill(pattern, values) {
    return pattern.replace(/\{(\w+)\}/g, function (hole, name) {
        return values[name] !== undefined ? String(values[name]) : hole;
    });
}

// A duration in a catalog's units. Arabic and English bring their own rules.
function formatUnits(units, hours, minutes, short, digits) {
    var part = function (n, one, many) { return fill(n === 1 ? one : many, { n: digits(n) }); };
    // A single part has room for the whole word; pairs are abbreviated.
    if (short && hours > 0 && minutes > 0) {
        return part(hours, units.hourShort, units.hourShort) + (units.joiner === "" ? "" : " ") + part(minutes, units.minuteShort, units.minuteShort);
    }
    var parts = [];
    if (hours > 0) {
        parts.push(part(hours, units.hour, units.hours));
    }
    if (minutes > 0 || hours === 0) {
        parts.push(part(minutes, units.minute, units.minutes));
    }
    return parts.join(units.joiner);
}

function make(lang, digitStyle, use24) {
    var cat = catalogFor(lang);
    var style = digitStyle || "auto";
    var arabicDigits = style === "arabic" || (style !== "western" && cat.nativeDigits === true);
    var use24 = !!use24;
    var digitSet = cat.digitSet || "٠١٢٣٤٥٦٧٨٩";
    var strings = cat.strings;
    var formats = cat.formats;
    var formatHM = cat.formatHM || function (hours, minutes, short, digits) {
        return formatUnits(cat.units, hours, minutes, short, digits);
    };

    function digits(value) {
        var s = String(value);
        return arabicDigits ? convertDigits(s, digitSet) : s;
    }

    function pad2(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    function t(key) {
        return strings[key] !== undefined ? strings[key] : key;
    }

    function prayer(id, opts) {
        opts = opts || {};
        if (id === "dhuhr" && opts.isJumuah) {
            return t("prayer.jumuah");
        }
        if (id === "fajr" && opts.tomorrow && opts.withTomorrowHint) {
            return t("prayer.fajrTomorrow");
        }
        return t("prayer." + id);
    }

    // Clock time without AM/PM, for lists where the order makes it obvious.
    function clock(ms) {
        var d = new Date(ms);
        var h = d.getHours();
        return digits(use24 ? pad2(h) : (h % 12 || 12)) + ":" + digits(pad2(d.getMinutes()));
    }

    function time(ms) {
        var d = new Date(ms);
        var h = d.getHours();
        var m = d.getMinutes();
        if (use24) {
            return digits(pad2(h)) + ":" + digits(pad2(m));
        }
        var suffix = h < 12 ? t("am") : t("pm");
        var h12 = h % 12;
        if (h12 === 0) {
            h12 = 12;
        }
        return fill(formats.time, { t: digits(h12) + ":" + digits(pad2(m)), ap: suffix });
    }

    function wait(prefix, duration) {
        return prefix ? template("inTime", { duration: duration }) : duration;
    }

    function countdown(state, format, prefix) {
        if (state.justEntered || !(state.remainingMin > 0)) {
            return t("now");
        }
        var total = state.remainingMin;
        var hours = Math.floor(total / 60);
        var minutes = total % 60;
        switch (format) {
        case "clock":
            return digits(hours) + ":" + digits(pad2(minutes));
        case "until":
            return template("untilTime", { time: time(state.next.time) });
        case "now":
            return t("now");
        case "minutes":
            return wait(prefix, formatHM(0, total, false, digits));
        case "long":
            return wait(prefix, formatHM(hours, minutes, false, digits));
        case "short":
        default:
            return wait(prefix, formatHM(hours, minutes, true, digits));
        }
    }

    function timeSample() {
        if (use24) {
            return digits("23") + ":" + digits("59");
        }
        return fill(formats.time, { t: digits("12") + ":" + digits("59"), ap: t("pm") });
    }

    // A string at least as wide as any real countdown in this format.
    // Used to reserve a stable width so the panel does not jitter every minute.
    function countdownSample(format, prefix) {
        switch (format) {
        case "clock":
            return digits("23") + ":" + digits("59");
        case "until":
            return template("untilTime", { time: timeSample() });
        case "now":
            return t("now");
        case "minutes":
            return wait(prefix, formatHM(0, 1439, false, digits));
        case "long":
            return wait(prefix, formatHM(23, 59, false, digits));
        case "short":
        default:
            return wait(prefix, formatHM(23, 59, true, digits));
        }
    }

    function hijri(h, style) {
        if (!h) {
            return "";
        }
        var which = style || "long";
        var month = strings.hijriMonths[h.month - 1];
        if (which === "numeric") {
            return fill(formats.hijriNumeric || "{d}/{m}/{y}", { d: digits(h.day), m: digits(h.month), y: digits(h.year) });
        }
        if (which === "short") {
            return fill(formats.hijriMonth, { m: digits(month), y: digits(h.year) });
        }
        return fill(formats.hijri, { d: digits(h.day), m: digits(month), y: digits(h.year) });
    }

    function gregorian(ms, style) {
        var which = style || "date";
        var d = new Date(ms);
        var weekday = strings.weekdays[d.getDay()];
        var dateStr = fill(formats.date, { d: digits(d.getDate()), m: digits(strings.gregorianMonths[d.getMonth()]), y: digits(d.getFullYear()) });
        if (which === "weekday") {
            return weekday;
        }
        if (which === "date") {
            return dateStr;
        }
        return fill(formats.weekdayDate, { w: weekday, date: dateStr });
    }

    function percent(fraction) {
        var clamped = Math.max(0, Math.min(1, Number(fraction) || 0));
        return fill(formats.percent, { n: digits(Math.round(clamped * 100)) });
    }

    // Duration in minutes, e.g. "10 minutes" / "١٠ دقائق".
    function duration(minutes, short) {
        var n = Math.max(0, Math.round(Number(minutes) || 0));
        return formatHM(0, n, short === true, digits);
    }

    function template(key, replacements) {
        var out = t(key);
        if (replacements) {
            for (var name in replacements) {
                if (Object.prototype.hasOwnProperty.call(replacements, name)) {
                    out = out.split("{" + name + "}").join(String(replacements[name]));
                }
            }
        }
        return out;
    }

    function status(state) {
        if (state.justEntered && state.current) {
            var name = prayer(state.current.id, {
                isJumuah: state.isFriday && state.current.id === "dhuhr"
            });
            return t("entered").replace("{prayer}", name);
        }
        return t("nextPrayer");
    }

    return {
        lang: cat.id,
        isRtl: cat.direction === "rtl",
        digitStyle: style,
        use24: use24,
        strings: strings,
        t: t,
        prayer: prayer,
        time: time,
        clock: clock,
        countdown: countdown,
        countdownSample: countdownSample,
        percent: percent,
        duration: duration,
        template: template,
        hijri: hijri,
        gregorian: gregorian,
        status: status,
        digits: digits
    };
}
