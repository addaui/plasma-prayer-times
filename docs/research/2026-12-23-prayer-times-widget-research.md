# Prayer times KDE widget — research brief

Date: 2026-12-23
Status: research notes for discussion, not an approved design.

## Starting point

- The project folder was empty.
- Local environment: KDE Plasma **6.8.4**, `kpackagetool6`, `cmake`, and Node are available. `plasmoidviewer`, `qmltestrunner`, `qmllint`, and PySide6 are not on `PATH`.
- No code has been written yet.

## 1. How a Plasma 6 widget is put together

Primary source: [KDE Plasma widget tutorial — Setup](https://develop.kde.org/docs/plasma/widget/setup/), [Widget Properties](https://develop.kde.org/docs/plasma/widget/properties/), and [Configuration](https://develop.kde.org/docs/plasma/widget/configuration/).

- A widget is a `package/` folder installed to `~/.local/share/plasma/plasmoids/<id>/` (or `/usr/share/plasma/plasmoids/`). `kpackagetool6 --type Plasma/Applet --install package` installs it.
- `metadata.json` needs `KPackageStructure: "Plasma/Applet"`, a unique `KPlugin.Id`, category `Date and Time`, and `X-Plasma-API-Minimum-Version: "6.0"`.
- The entry point is `contents/ui/main.qml`. In Plasma 6 the root is a `PlasmoidItem` (import `org.kde.plasma.plasmoid`).
- `Plasmoid.compactRepresentation` is the panel / small view; `Plasmoid.fullRepresentation` is the popup or desktop view. `Plasmoid.preferredRepresentation` can force one when there is enough room.
- User settings are declared in `contents/config/main.xml`, exposed as `plasmoid.configuration.<key>`, and edited through `contents/config/config.qml` + page QML files. Config pages use `Kirigami.FormLayout` and plain `QtQuick.Controls`, not Plasma-styled controls.
- KDE widgets are distributed by zipping the plain contents of `package/` (KDE tutorial, Setup). This matters for the font licence below.
- KNotifications has a QML API (`org.kde.notifications`), so native "prayer time entered" / "X minutes before" notifications do not by themselves require a C++ plugin. Source: [KNotifications QML Types](https://api.kde.org/org-kde-notifications-qmlmodule.html).

## 2. Prayer time data: the main architecture choice

### A. Calculate locally on the device (recommended primary source)

[Adhan.js](https://github.com/batoulapps/adhan-js) is an MIT-licensed, high-precision prayer-time library (Meeus astronomical equations). Its README says it targets Node and browsers and ships ESM and UMD bundles. The current package is `4.4.6`; `lib/bundles/adhan.umd.min.js` is **15,356 bytes**.

Relevant capabilities, from [README](https://github.com/batoulapps/adhan-js/blob/master/README.md) and [METHODS.md](https://github.com/batoulapps/adhan-js/blob/master/METHODS.md):

- 12 named calculation methods plus `Other` for custom angles: Muslim World League, Egyptian, Karachi, Umm al-Qura, Dubai, Qatar, Kuwait, Moonsighting Committee, Singapore, Turkey (Diyanet approximation), Tehran, and North America (ISNA).
- `madhab`: Shafi (earlier Asr) or Hanafi (later Asr).
- Per-prayer minute adjustments, rounding mode, high-latitude rules, polar-circle resolution (default `AqrabBalad`), elevation above the horizon.
- Qibla bearing and Sunnah times (middle of night, last third).
- Umm al-Qura uses a fixed 90-minute Isha interval; METHODS.md explicitly notes adding a **+30 minute** Isha adjustment during Ramadan.
- Outputs are absolute `Date` objects. The docs warn not to assume the device time zone matches the calculation location.

Integration caveat: Adhan.js is built for JS runtimes, not specifically for Qt's QML engine. A QML-compatible wrapper around the UMD bundle must be smoke-tested under Qt 6.8 before relying on it. Also do not assume browser-only APIs such as full `Intl` time-zone formatting are available in QML; format with Qt date/time helpers for the device's local time zone.

### B. Fetch from a timetable API

Example: [AlAdhan](https://aladhan.com/calculation-methods). This is the least code, but adds a network dependency, privacy considerations (location sent to a third party), outages, and caching. It mostly fetches numbers that can be computed offline.

### C. Follow a specific mosque's published timetable

Exact local times, including iqamah, but needs an import/caching model and a trustworthy data source. Mawaqit exposes an annual `confData` timetable and the existing KDE widget already does this. Scraping a third-party site is brittle; a user-supplied CSV/JSON import is the safer version.

## 3. Existing landscape

- [Mawaqit Prayer Times](https://github.com/medaminezghal/plasma6-applets-mawaqit-prayer-times) is an existing GPL-3.0 Plasma 6 widget. It follows a mosque's Mawaqit timetable, caches a year offline, supports panel/desktop layouts, custom fonts, Hijri date, localized prayer names, and mosque search.
- This means "another timetable widget" needs a point of view. A focused, offline, modern-Arabic-typography widget with a very clean panel/popup and local calculation is a different bet from "exact mosque timetable".
- Its README also notes that KDE location lookup via GeoClue is commonly refused or approximate. Manual location should be the reliable primary path.

## 4. The Arabic font question

### Thmanyah, not "Thamaniyah"

Official site: [font.thmanyah.com](https://font.thmanyah.com/). The family is **thmanyah** (ثمانية), designed for Thmanyah Publishing. It ships three families, five weights each:

- **thmanyah Sans** — digital/screen use, low contrast, simple.
- **thmanyah Serif Text** — body text.
- **thmanyah Serif Display** — headlines.

For a widget, **thmanyah Sans** is the relevant family. The site describes free use for personal and commercial work including web/app interfaces, subject to its licence.

### Licence: cannot be bundled in a public QML widget

Primary source: [Thmanyah Font License (English)](https://font.thmanyah.com/licenses-en).

- Allowed: personal and commercial design use; embedding in documents, applications, and products; embedding in software "only as part of a compiled, packaged, or obfuscated product".
- Prohibited: redistributing, sharing, uploading, or hosting the font files; making them available for download on any website/server/platform; making them available in any way that lets end users extract or reuse the font files independently; modifying or creating derivative fonts.
- A Plasma widget package is a zip of readable QML / JS / asset files. Bundling the TTF/OTF would redistribute it and leave it trivially extractable, so it should **not** ship inside the widget without written permission from Thmanyah.
- Compliant approach: the user installs Thmanyah from the official site; the widget's font picker lists installed families and applies `thmanyah Sans` when selected. The widget does not use Thmanyah branding or imply endorsement.

### Bundled default font (OFL)

Fonts under the SIL Open Font License 1.1 may be bundled and redistributed with software, provided the copyright notice and OFL text ship with them. Sources: [IBM Plex licence](https://github.com/IBM/plex/blob/master/LICENSE.txt), [Readex Pro OFL](https://github.com/google/fonts/blob/main/ofl/readexpro/OFL.txt), [SIL OFL text](https://openfontlicense.org/).

Candidates with a similar modern, screen-first role to thmanyah Sans:

| Font | Licence | Why it fits | Notes |
|---|---|---|---|
| **IBM Plex Sans Arabic** | SIL OFL 1.1 | Neutral modern sans, Arabic + Latin, 7 weights, excellent small-size legibility | Official Google Fonts files are ~236–247 KB per static weight; Regular/Medium/SemiBold/Bold ≈ 1 MB. [Files](https://github.com/google/fonts/tree/main/ofl/ibmplexsansarabic) |
| Readex Pro | SIL OFL 1.1 | Contemporary, highly readable, Arabic + Latin | Softer/wider feel; also a good default. |
| Noto Kufi Arabic | SIL OFL 1.1 | Geometric Kufi display feel | Stronger personality, less neutral for UI body text. |
| Noto Naskh Arabic / Amiri | SIL OFL 1.1 | Traditional Naskh | Better for a verse/dua than for dense UI chrome. |

Recommendation: bundle **IBM Plex Sans Arabic** (Regular, Medium, SemiBold, Bold) as the guaranteed default; optionally pair it with **Noto Naskh Arabic** or **Amiri** for one small devotional line if the design wants it. Let the user pick any installed font, including Thmanyah, in settings.

### QML font mechanics

- `FontLoader { source: "../fonts/..." }` loads a font file with the widget and exposes `.font` / `.name` ([Qt docs](https://doc.qt.io/qt-6/qml-qtquick-fontloader.html)).
- Installed system families can be listed at runtime with `Qt.fontFamilies()` (the KDE digital clock and Zren's `FontFamily.qml` both use this). Re-scan when the settings page opens so a freshly installed Thmanyah appears.
- QML's `font.family` takes one family name. A missing custom family falls back to the system font, so settings should show whether the chosen family was found.
- Arabic typography rules for the UI: no letter-spacing on connected script, no faux-bold, generous line height, right alignment in RTL, optional Arabic-Indic digits, and stable-width countdown digits to prevent layout jump.

## 5. Union theming system and compatibility

Sources: [Union README](https://github.com/KDE/union) · [Plasma 6.7 announcement](https://kde.org/announcements/plasma/6/6.7.0/) · [Plasma 6.8 announcement](https://kde.org/announcements/plasma/6/6.8.0/) · [Union Spring 2026 update](https://planet.kde.org/arjen-hiemstra-2026-05-04-union-spring-2026-update/) · [Union FAQ](https://discuss.kde.org/t/get-started-with-union-plasmas-new-theming-engine-in-2-minutes-or-less-a-faq/47883) · [Porting Plasmoids to KF6](https://develop.kde.org/docs/plasma/widget/porting_kf6/)

What Union actually is:

- Union is a **style engine / theming system**, not a widget toolkit. It parses CSS style rules into an abstract style description, then feeds output plugins such as the QtQuick Controls style, the QtWidgets style, and the Kirigami platform plugin. [Union overview](https://api.kde.org/overview.html)
- A QtQuick/Kirigami app opts in with the application style `org.kde.union` (`QT_QUICK_CONTROLS_STYLE=org.kde.union`). It is not something a plasmoid imports in QML.
- Timeline: **Plasma 6.7** (June 2026) shipped the first tech preview of the QtQuick output, off by default. **Plasma 6.8** (October 2026) expanded it to a beta preview with QtWidgets support, still off by default (`Breeze (Union)` in Application Style). The target look is nearly identical to Breeze.
- Union styling for **panels and widget popups** is explicitly future work ("Panel and applet styling is one thing we will add in the future", Spring 2026 update). There is no stable Union-specific API for custom-painted applet content to depend on.
- A separate design-system component effort exists (Union issue #2 lists foundations, colors, typography, progress indicators, etc. in a Figma design file), but it is not a shipped QML component library.

What this means for the widget:

- Author against standard Plasma 6 / Kirigami APIs, not Union internals: import `Kirigami.Theme` (Plasma 6 uses Kirigami equivalents instead of the old `PlasmaCore.Theme`), `Kirigami.Units`, and `org.kde.plasma.components` / QtQuick Controls. Standard controls then automatically pick up whatever application style is active, including Breeze (Union) in 6.7/6.8+, and config pages are styled the same way.
- For custom-painted pieces (progress ring/bar, prayer glyphs, arches, backgrounds), resolve **semantic theme roles** at runtime (`Kirigami.Theme.textColor`, `highlightColor`, `disabledTextColor`, etc.), never hard-coded colors. That works identically on Plasma 6.0–6.6 with Breeze/third-party colour schemes and on 6.7/6.8 with Union.
- **Backward compatibility target: Plasma 6.0+** in one package (`X-Plasma-API-Minimum-Version: "6.0"`). Plasma 6.0 already requires Qt 6.6, and features like `Text.font.features: { "tnum": 1 }` exist since Qt 6.6. Avoid APIs introduced in later Plasma/Qt releases without a runtime guard. Plasma 5 would need a separate legacy package.
- Config pages in Plasma 6 should use a KCM root (`org.kde.kcmutils`: `SimpleKCM`, `ScrollViewKCM`, etc.), per the KF6 porting guide.
- Not enabled by default anywhere; test matrix should cover Breeze light/dark, Breeze (Union) on 6.8.4, a third-party color scheme, and the widget's own theme.

## 6. Implications for the build

- **Pure QML/JS widget, no C++ plugin for v1.** It installs with `kpackagetool6` and is easy to package. A C++ plugin would only be justified later for reliable system geolocation, sensors, or richer calendar work.
- Keep the prayer engine as a **pure JS module** independent of QML. Test it with Node against published timetables, DST boundaries, high latitudes, date-line locations, and invalid adjustment gaps. The same module is then imported by QML.
- Split UI into `CompactRepresentation` and `FullRepresentation`, with shared typography/formatting components. Use `PlasmoidItem`, `plasmoid.configuration`, and KConfig pages as documented.
- Recalculate from wall-clock time each tick / on config change and at midnight; do not trust accumulated timer ticks across suspend.
- Native notifications via KNotifications QML; play a custom adhan audio file only if needed (separate concern from a silent notification).
- Default bundled OFL font; user-selected installed fonts (including Thmanyah) are an enhancement, not a shipped dependency.

## 7. Language switcher notes

Requirement: a widget-level language switcher with `Follow System`, `Arabic`, and `English`, designed so more languages are catalog additions.

- KDE plasmoid strings normally use `i18n()` with translation catalogs and follow the system language. That does not by itself give one widget an independent language override.
- Qt exposes `Qt.uiLanguage` (writable, for Qt translation machinery) and `Qt.locale()` (locale formatting); the system UI language list is `Qt.locale().uiLanguages`. [`Qt` QML docs](https://doc.qt.io/qt-6/qml-qtqml-qt.html)
- For predictable per-widget switching, use a small **L10n module/catalog layer**: `languageMode = "system" | "ar" | "en"`, resolve to a language code at runtime, and look up every user-facing string/format from that language's catalog. Do not scatter `i18n()`/`qsTr()` calls through widget content for strings that must switch.
- Each catalog should carry: BCP 47 code, native name, text direction, prayer names, countdown plural forms (Arabic needs singular/dual/3–10/11+ handling), date/month names, and default numeral style. Layout direction comes from the resolved widget language, not the desktop's.
- Formatters for times/dates/countdowns must use the selected catalog rather than system-locale formatting; do not assume browser `Intl` APIs are available or follow the widget override.
- `Follow System` resolves from the system UI language; unsupported languages fall back to English. Re-evaluate at widget start / config apply (system language changes normally need a Plasma restart or re-login).
- UI language list and switcher entries are generated from the catalog registry, so adding a language means adding one catalog and registering it. "Follow System" is stored as a mode, not as a copied language code.

## Sources

- KDE: [Setup](https://develop.kde.org/docs/plasma/widget/setup/) · [Widget Properties](https://develop.kde.org/docs/plasma/widget/properties/) · [Configuration](https://develop.kde.org/docs/plasma/widget/configuration/) · [KNotifications QML](https://api.kde.org/org-kde-notifications-qmlmodule.html) · [Translations / i18n](https://develop.kde.org/docs/plasma/widget/translations-i18n)
- Qt: [FontLoader](https://doc.qt.io/qt-6/qml-qtquick-fontloader.html) · [font.features (Qt 6.6+)](https://doc.qt.io/qt-6/qml-font.html#features-prop) · [Qt QML singleton (uiLanguage, locale, formatting)](https://doc.qt.io/qt-6/qml-qtqml-qt.html)
- Union: [GitHub mirror](https://github.com/KDE/union) · [API overview](https://api.kde.org/overview.html) · [Plasma 6.7](https://kde.org/announcements/plasma/6/6.7.0/) · [Plasma 6.8](https://kde.org/announcements/plasma/6/6.8.0/) · [Spring 2026 update](https://planet.kde.org/arjen-hiemstra-2026-05-04-union-spring-2026-update/) · [FAQ](https://discuss.kde.org/t/get-started-with-union-plasmas-new-theming-engine-in-2-minutes-or-less-a-faq/47883) · [Design system components issue](https://invent.kde.org/plasma/union/-/issues/2)
- Plasma 6 config UI / KF6 porting: [Porting Plasmoids to KF6](https://develop.kde.org/docs/plasma/widget/porting_kf6/)
- Adhan.js: [repository](https://github.com/batoulapps/adhan-js) · [README](https://github.com/batoulapps/adhan-js/blob/master/README.md) · [METHODS.md](https://github.com/batoulapps/adhan-js/blob/master/METHODS.md) · [package.json](https://github.com/batoulapps/adhan-js/blob/master/package.json)
- AlAdhan: [calculation methods](https://aladhan.com/calculation-methods)
- Thmanyah: [official font site](https://font.thmanyah.com/) · [font licence (EN)](https://font.thmanyah.com/licenses-en)
- Existing widget: [Mawaqit Prayer Times](https://github.com/medaminezghal/plasma6-applets-mawaqit-prayer-times)
- Font licences: [IBM Plex](https://github.com/IBM/plex/blob/master/LICENSE.txt) · [Readex Pro OFL](https://github.com/google/fonts/blob/main/ofl/readexpro/OFL.txt) · [IBM Plex Sans Arabic files](https://github.com/google/fonts/tree/main/ofl/ibmplexsansarabic)
