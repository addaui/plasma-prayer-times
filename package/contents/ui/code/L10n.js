.pragma library
.import "L10nAr.js" as Ar
.import "L10nEn.js" as En

var CATALOGS = [Ar, En];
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

function resolveLanguage(mode, uiLanguages) {
    if (mode === "ar" || mode === "en") {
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
        for (var k = 0; k < CATALOGS.length; k++) {
            if (CATALOGS[k].id === base) {
                return base;
            }
        }
    }
    return FALLBACK;
}

function toArabicDigits(text) {
    var arabic = "٠١٢٣٤٥٦٧٨٩";
    var out = "";
    for (var i = 0; i < text.length; i++) {
        var c = text.charAt(i);
        var code = c.charCodeAt(0);
        out += (code >= 48 && code <= 57) ? arabic.charAt(code - 48) : c;
    }
    return out;
}

function make(lang, digitStyle, use24) {
    var cat = catalogFor(lang);
    var style = digitStyle || "auto";
    var arabicDigits = style === "arabic" || (style !== "western" && cat.id === "ar");
    var use24 = !!use24;
    var strings = cat.strings;

    function digits(value) {
        var s = String(value);
        return arabicDigits ? toArabicDigits(s) : s;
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
        return digits(h12) + ":" + digits(pad2(m)) + " " + suffix;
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
            return t("until") + " " + time(state.next.time);
        case "now":
            return t("now");
        case "minutes":
            return (prefix ? t("inPrefix") : "") + cat.formatHM(0, total, false, digits);
        case "long":
            return (prefix ? t("inPrefix") : "") + cat.formatHM(hours, minutes, false, digits);
        case "short":
        default:
            return (prefix ? t("inPrefix") : "") + cat.formatHM(hours, minutes, true, digits);
        }
    }

    function timeSample() {
        if (use24) {
            return digits("23") + ":" + digits("59");
        }
        return digits("12") + ":" + digits("59") + " " + t("pm");
    }

    // A string at least as wide as any real countdown in this format.
    // Used to reserve a stable width so the panel does not jitter every minute.
    function countdownSample(format, prefix) {
        switch (format) {
        case "clock":
            return digits("23") + ":" + digits("59");
        case "until":
            return t("until") + " " + timeSample();
        case "now":
            return t("now");
        case "minutes":
            return (prefix ? t("inPrefix") : "") + cat.formatHM(0, 1439, false, digits);
        case "long":
            return (prefix ? t("inPrefix") : "") + cat.formatHM(23, 59, false, digits);
        case "short":
        default:
            return (prefix ? t("inPrefix") : "") + cat.formatHM(23, 59, true, digits);
        }
    }

    function hijri(h, style) {
        if (!h) {
            return "";
        }
        var which = style || "long";
        var month = strings.hijriMonths[h.month - 1];
        if (which === "numeric") {
            return digits(h.day) + "/" + digits(h.month) + "/" + digits(h.year);
        }
        if (which === "short") {
            return month + " " + digits(h.year) + " " + t("hijriSuffix");
        }
        return digits(h.day) + " " + month + " " + digits(h.year) + " " + t("hijriSuffix");
    }

    function gregorian(ms, style) {
        var which = style || "date";
        var d = new Date(ms);
        var weekday = strings.weekdays[d.getDay()];
        var dateStr = digits(d.getDate()) + " " + strings.gregorianMonths[d.getMonth()] + " " + digits(d.getFullYear());
        if (which === "weekday") {
            return weekday;
        }
        if (which === "date") {
            return dateStr;
        }
        return weekday + strings.dateSeparator + dateStr;
    }

    function percent(fraction) {
        var clamped = Math.max(0, Math.min(1, Number(fraction) || 0));
        return digits(Math.round(clamped * 100)) + "%";
    }

    // Duration in minutes, e.g. "10 minutes" / "١٠ دقائق".
    function duration(minutes, short) {
        var n = Math.max(0, Math.round(Number(minutes) || 0));
        return cat.formatHM(0, n, short === true, digits);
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
