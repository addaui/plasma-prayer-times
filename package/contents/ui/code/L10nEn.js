.pragma library

var id = "en";
var nativeName = "English";
var direction = "ltr";

var strings = {
    title: "Prayer Times",
    nextPrayer: "Next prayer",
    timeRemaining: "Time remaining",
    entered: "{prayer} time has entered",
    now: "Now",
    until: "until",
    inPrefix: "in ",
    ago: "{duration} ago",
    tomorrow: "tomorrow",
    defaultLocation: "Makkah",
    myLocation: "My location",
    hijriSuffix: "AH",
    am: "AM",
    pm: "PM",
    dateSeparator: ", ",

    "notify.atTitle": "{prayer} time",
    "notify.atBody": "The prayer time has entered.",
    "notify.preTitle": "{prayer} in {duration}",
    "notify.preBody": "Prayer time reminder.",
    "notify.duaTitle": "Dua",
    "notify.afterAthan": "Dua after the athan",
    "athan.stop": "Stop the athan",
    "athan.playing": "{prayer} athan",
    "notify.testTitle": "Prayer Times test notification",
    "notify.testBody": "Notifications are working. You can enable prayer reminders in the widget settings.",

    "status.errorTitle": "Couldn't calculate prayer times",
    "status.invalid_times": "The minute adjustments leave too little time between prayers. Check the prayer adjustments in settings.",
    "status.invalid_location": "The saved location is invalid. Enter a valid latitude and longitude in settings.",
    "status.invalid_date": "The current date could not be read.",
    "status.generic": "Check the prayer settings and try again.",
    "status.emptyTitle": "Nothing to show yet",
    "status.emptyBody": "Add elements in the widget settings → Layout.",
    "status.openSettings": "Open settings",

    "prayer.fajr": "Fajr",
    "prayer.sunrise": "Sunrise",
    "prayer.dhuhr": "Dhuhr",
    "prayer.jumuah": "Jumu'ah",
    "prayer.asr": "Asr",
    "prayer.maghrib": "Maghrib",
    "prayer.isha": "Isha",
    "prayer.fajrTomorrow": "Fajr tomorrow",

    hijriMonths: [
        "Muharram", "Safar", "Rabi al-Awwal", "Rabi al-Thani",
        "Jumada al-Ula", "Jumada al-Akhirah", "Rajab", "Sha'ban",
        "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"
    ],
    gregorianMonths: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ],
    weekdays: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"],

    "method.UmmAlQura": "Umm al-Qura, Makkah",
    "method.MuslimWorldLeague": "Muslim World League",
    "method.Egyptian": "Egyptian General Authority",
    "method.Karachi": "University of Karachi",
    "method.Dubai": "Dubai",
    "method.Qatar": "Qatar",
    "method.Kuwait": "Kuwait",
    "method.MoonsightingCommittee": "Moonsighting Committee",
    "method.Singapore": "Singapore",
    "method.Turkey": "Turkey (Diyanet)",
    "method.Tehran": "Tehran",
    "method.NorthAmerica": "ISNA (North America)",

    "group.prayer": "Prayer",
    "group.time": "Time",
    "group.progress": "Progress",
    "group.meta": "Dates & place",
    "group.visual": "Visual",

    "el.nextIcon": "Prayer icon",
    "el.nextName": "Prayer name",
    "el.nextTime": "Prayer time",
    "el.countdown": "Time until",
    "el.progress": "Progress",
    "el.prayerList": "Prayer list",
    "el.label": "Label",
    "el.hijriDate": "Hijri date",
    "el.gregorianDate": "Gregorian date",
    "el.location": "Location",
    "el.customText": "Custom text",
    "el.ornament": "Ornament",
    "el.divider": "Divider",
    "el.dua": "Dua",

    "prop.size": "Size",
    "prop.emphasis": "Emphasis",
    "prop.format": "Format",
    "prop.prefix": "Include \"in\"",
    "prop.variant": "Style",
    "prop.thickness": "Thickness",
    "prop.showPercent": "Show percentage",
    "prop.orientation": "Orientation",
    "prop.content": "Content",
    "prop.showSunrise": "Show sunrise",
    "prop.highlightNext": "Highlight next prayer",
    "prop.showTomorrowHint": "Say \"Fajr tomorrow\" after Isha",
    "prop.style": "Style",
    "prop.text": "Text",
    "prop.showSource": "Show the source",
    "prop.fit": "When space is tight",
    "prop.direction": "Direction",
    "prop.align": "Alignment",
    "prop.gap": "Gap",

    "opt.xs": "Tiny",
    "opt.s": "Small",
    "opt.m": "Medium",
    "opt.l": "Large",
    "opt.xl": "Extra large",
    "opt.xxl": "Huge",
    "opt.primary": "Primary",
    "opt.muted": "Muted",
    "opt.accent": "Accent",
    "opt.countShort": "Short · 1h 23m",
    "opt.countClock": "Clock · 1:23",
    "opt.countUntil": "Until time · until 3:47 PM",
    "opt.countLong": "Long · 1 hour 23 minutes",
    "opt.countMinutes": "Total minutes · 83 minutes",
    "opt.line": "Line",
    "opt.ring": "Ring",
    "opt.arc": "Sun path",
    "opt.auto": "Auto",
    "opt.horizontal": "Horizontal",
    "opt.vertical": "Vertical",
    "opt.nameTime": "Name + time",
    "opt.iconNameTime": "Icon + name + time",
    "opt.name": "Name only",
    "opt.time": "Time only",
    "opt.icon": "Icon only",
    "opt.iconTime": "Icon + time",
    "opt.keep": "Keep",
    "opt.hideTight": "Hide when tight",
    "opt.labelNext": "Next prayer",
    "opt.labelRemaining": "Time remaining",
    "opt.labelTitle": "Title",
    "opt.labelStatus": "Status · changes on entry",
    "opt.fmtLong": "Long",
    "opt.fmtShort": "Short",
    "opt.fmtNumeric": "Numeric",
    "opt.weekday": "Weekday",
    "opt.date": "Date",
    "opt.full": "Weekday + date",
    "opt.badge": "App badge",
    "opt.star": "Eight-point star",
    "opt.arch": "Mihrab arch",
    "opt.crescent": "Crescent",
    "opt.row": "Row",
    "opt.column": "Column",
    "opt.start": "Start",
    "opt.center": "Center",
    "opt.end": "End",
    "opt.stretch": "Stretch"
};

function plural(n, one, other, digits) {
    return digits(n) + " " + (n === 1 ? one : other);
}

// Returns the duration without a leading "in". Used by L10n.js.
function formatHM(hours, minutes, short, digits) {
    var parts = [];
    if (hours > 0) {
        parts.push(short ? digits(hours) + "h" : plural(hours, "hour", "hours", digits));
    }
    if (minutes > 0) {
        parts.push(short ? digits(minutes) + "m" : plural(minutes, "minute", "minutes", digits));
    }
    if (parts.length === 0) {
        parts.push(short ? "0m" : "0 minutes");
    }
    return parts.join(" ");
}
