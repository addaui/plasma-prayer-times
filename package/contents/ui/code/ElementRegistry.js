.pragma library

var GROUPS = ["prayer", "time", "meta", "visual"];

var SIZES = [
    { value: "xs", labelKey: "opt.xs" },
    { value: "s", labelKey: "opt.s" },
    { value: "m", labelKey: "opt.m" },
    { value: "l", labelKey: "opt.l" },
    { value: "xl", labelKey: "opt.xl" },
    { value: "xxl", labelKey: "opt.xxl" }
];

var EMPHASES = [
    { value: "primary", labelKey: "opt.primary" },
    { value: "muted", labelKey: "opt.muted" },
    { value: "accent", labelKey: "opt.accent" }
];

function sizeProp(defaultSize) {
    // Names are defaults that follow the system font; the editor stores px numbers.
    return { key: "size", labelKey: "prop.size", type: "size", options: SIZES, default: defaultSize };
}

function emphasisProp(defaultEmphasis) {
    return { key: "emphasis", labelKey: "prop.emphasis", type: "enum", options: EMPHASES, default: defaultEmphasis };
}

var ELEMENTS = [
    {
        type: "next.icon",
        component: "NextIcon.qml",
        labelKey: "el.nextIcon",
        group: "prayer",
        defaultFit: "keep",
        fillWidth: false,
        props: [sizeProp("m")]
    },
    {
        type: "next.name",
        component: "NextName.qml",
        labelKey: "el.nextName",
        group: "prayer",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            { key: "showTomorrowHint", labelKey: "prop.showTomorrowHint", type: "bool", default: true },
            sizeProp("m"),
            emphasisProp("primary")
        ]
    },
    {
        type: "next.time",
        component: "NextTime.qml",
        labelKey: "el.nextTime",
        group: "prayer",
        defaultFit: "keep",
        fillWidth: false,
        props: [sizeProp("m"), emphasisProp("primary")]
    },
    {
        type: "countdown",
        component: "Countdown.qml",
        labelKey: "el.countdown",
        group: "time",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            {
                key: "format", labelKey: "prop.format", type: "enum", default: "short",
                options: [
                    { value: "short", labelKey: "opt.countShort" },
                    { value: "clock", labelKey: "opt.countClock" },
                    { value: "until", labelKey: "opt.countUntil" },
                    { value: "long", labelKey: "opt.countLong" },
                    { value: "minutes", labelKey: "opt.countMinutes" }
                ]
            },
            {
                key: "prefix", labelKey: "prop.prefix", type: "bool", default: true,
                visibleWhen: { key: "format", in: ["short", "long", "minutes"] }
            },
            sizeProp("m"),
            emphasisProp("accent")
        ]
    },
    {
        type: "progress",
        component: "Progress.qml",
        labelKey: "el.progress",
        group: "time",
        defaultFit: "keep",
        fillWidth: true,
        props: [
            {
                key: "variant", labelKey: "prop.variant", type: "enum", default: "line",
                options: [
                    { value: "line", labelKey: "opt.line" },
                    { value: "ring", labelKey: "opt.ring" },
                    { value: "arc", labelKey: "opt.arc" }
                ]
            },
            {
                key: "size", labelKey: "prop.size", type: "size", options: SIZES, default: "l",
                visibleWhen: { key: "variant", equals: "ring" }
            },
            {
                key: "thickness", labelKey: "prop.thickness", type: "size", default: "m",
                options: [
                    { value: "s", labelKey: "opt.s" },
                    { value: "m", labelKey: "opt.m" },
                    { value: "l", labelKey: "opt.l" }
                ]
            },
            {
                key: "showPercent", labelKey: "prop.showPercent", type: "bool", default: false,
                visibleWhen: { key: "variant", equals: "ring" }
            }
        ]
    },
    {
        type: "prayer.list",
        component: "PrayerList.qml",
        labelKey: "el.prayerList",
        group: "prayer",
        defaultFit: "keep",
        fillWidth: true,
        props: [
            {
                key: "orientation", labelKey: "prop.orientation", type: "enum", default: "auto",
                options: [
                    { value: "auto", labelKey: "opt.auto" },
                    { value: "horizontal", labelKey: "opt.horizontal" },
                    { value: "vertical", labelKey: "opt.vertical" }
                ]
            },
            {
                key: "content", labelKey: "prop.content", type: "enum", default: "nameTime",
                options: [
                    { value: "nameTime", labelKey: "opt.nameTime" },
                    { value: "iconNameTime", labelKey: "opt.iconNameTime" },
                    { value: "name", labelKey: "opt.name" },
                    { value: "time", labelKey: "opt.time" },
                    { value: "icon", labelKey: "opt.icon" },
                    { value: "iconTime", labelKey: "opt.iconTime" }
                ]
            },
            { key: "showSunrise", labelKey: "prop.showSunrise", type: "bool", default: true },
            { key: "highlightNext", labelKey: "prop.highlightNext", type: "bool", default: true },
            sizeProp("s")
        ]
    },
    {
        type: "label",
        component: "Label.qml",
        labelKey: "el.label",
        group: "visual",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            {
                key: "variant", labelKey: "prop.variant", type: "enum", default: "status",
                options: [
                    { value: "status", labelKey: "opt.labelStatus" },
                    { value: "next", labelKey: "opt.labelNext" },
                    { value: "remaining", labelKey: "opt.labelRemaining" },
                    { value: "title", labelKey: "opt.labelTitle" }
                ]
            },
            sizeProp("s"),
            emphasisProp("muted")
        ]
    },
    {
        type: "hijri.date",
        component: "HijriDate.qml",
        labelKey: "el.hijriDate",
        group: "meta",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            {
                key: "style", labelKey: "prop.style", type: "enum", default: "long",
                options: [
                    { value: "long", labelKey: "opt.fmtLong" },
                    { value: "short", labelKey: "opt.fmtShort" },
                    { value: "numeric", labelKey: "opt.fmtNumeric" }
                ]
            },
            sizeProp("s"),
            emphasisProp("muted")
        ]
    },
    {
        type: "gregorian.date",
        component: "GregorianDate.qml",
        labelKey: "el.gregorianDate",
        group: "meta",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            {
                key: "style", labelKey: "prop.style", type: "enum", default: "date",
                options: [
                    { value: "weekday", labelKey: "opt.weekday" },
                    { value: "date", labelKey: "opt.date" },
                    { value: "full", labelKey: "opt.full" }
                ]
            },
            sizeProp("xs"),
            emphasisProp("muted")
        ]
    },
    {
        type: "location",
        component: "LocationName.qml",
        labelKey: "el.location",
        group: "meta",
        defaultFit: "keep",
        fillWidth: false,
        props: [sizeProp("xs"), emphasisProp("muted")]
    },
    {
        type: "custom.text",
        component: "CustomText.qml",
        labelKey: "el.customText",
        group: "visual",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            { key: "text", labelKey: "prop.text", type: "text", default: "" },
            sizeProp("l"),
            emphasisProp("primary")
        ]
    },
    {
        type: "dua",
        component: "Dua.qml",
        labelKey: "el.dua",
        group: "visual",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            { key: "showSource", labelKey: "prop.showSource", type: "bool", default: true },
            {
                key: "width", labelKey: "prop.boxWidth", type: "enum", default: "content",
                options: [
                    { value: "content", labelKey: "opt.asText" },
                    { value: "full", labelKey: "opt.fullWidth" }
                ]
            },
            sizeProp("s"),
            emphasisProp("primary")
        ]
    },
    {
        type: "ornament",
        component: "Ornament.qml",
        labelKey: "el.ornament",
        group: "visual",
        defaultFit: "keep",
        fillWidth: false,
        props: [
            {
                key: "variant", labelKey: "prop.variant", type: "enum", default: "badge",
                options: [
                    { value: "badge", labelKey: "opt.badge" },
                    { value: "star", labelKey: "opt.star" },
                    { value: "arch", labelKey: "opt.arch" },
                    { value: "crescent", labelKey: "opt.crescent" }
                ]
            },
            sizeProp("l")
        ]
    },
    {
        type: "divider",
        component: "Divider.qml",
        labelKey: "el.divider",
        group: "visual",
        defaultFit: "keep",
        fillWidth: true,
        props: []
    }
];

function groups() {
    return GROUPS;
}

function get(type) {
    for (var i = 0; i < ELEMENTS.length; i++) {
        if (ELEMENTS[i].type === type) {
            return ELEMENTS[i];
        }
    }
    return null;
}

function has(type) {
    return get(type) !== null;
}

function list() {
    return ELEMENTS;
}

// Elements that are a single line of text and can share a baseline.
var TEXT_TYPES = ["next.name", "next.time", "countdown", "label", "hijri.date", "gregorian.date", "location", "custom.text"];

// A box that is only as wide as its words, also in a row that fills the width.
function hugs(item) {
    return !!item && item.type === "dua" && item.props.width !== "full";
}

// Needs the free space of its row: to place its words in, or because it was asked to.
function spreads(item) {
    return !hugs(item) && (item.type === "dua" || (!!item.style && !!item.style.align));
}

// Elements whose words can stand at the start, middle or end of their box.
function takesAlign(type) {
    return isText(type) || type === "dua";
}

function isText(type) {
    return TEXT_TYPES.indexOf(type) >= 0;
}

function componentFor(type) {
    var m = get(type);
    return m ? "elements/" + m.component : "";
}

function defaultProps(type) {
    var m = get(type);
    var out = {};
    if (!m) {
        return out;
    }
    for (var i = 0; i < m.props.length; i++) {
        out[m.props[i].key] = m.props[i].default;
    }
    return out;
}

// Which exact-value controls make sense for a type.
function takesColor(type) {
    return type === "next.icon" || type === "ornament" || type === "progress" || type === "dua" || isText(type);
}

function propsFor(type) {
    var m = get(type);
    return m ? m.props : [];
}

// Conditional inspector visibility: a prop can depend on another prop's value.
function propConditionMet(condition, props) {
    if (!condition) {
        return true;
    }
    var value = props ? props[condition.key] : undefined;
    if (condition.equals !== undefined) {
        return value === condition.equals;
    }
    if (condition.in) {
        return condition.in.indexOf(value) >= 0;
    }
    return true;
}

