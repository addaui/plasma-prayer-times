# Prayer Times Plasma Widget — Design

Date: 2026-12-23
Status: implemented as first testable drop (0.1.0). See `README.md` for what shipped, how to install/test, and known gaps (notifications/audio and translated settings chrome are deferred).
Research: [research brief](../../research/2026-12-23-prayer-times-widget-research.md)

## Intent

A fast, offline, Arabic-first prayer-times widget for KDE Plasma 6 that does not look like a system utility. It should be immediately useful in a panel (next prayer and remaining time), rich in the popup/desktop view (full timetable), and deeply customizable: layout, content, typography, theme, and language.

## Goals

- Calculate prayer times locally on the device: no account, no API, no network.
- Provide a responsive panel compact view and a full popup/desktop view.
- Make display choices data-driven so users can drag elements into sections and future elements require no customizer rewrite.
- Use a bundled modern Arabic typeface by default, and allow installed fonts (including Thmanyah) to be selected.
- Follow the system theme by default, including KDE Union when active, while offering self-contained custom themes with optional graphics.
- Provide a widget-level language switcher: Follow System, Arabic, English; adding a language later is a catalog addition.
- Work on Plasma 6.0+ with one package. No Plasma 5 support.

## Non-goals (v1)

- Following a specific mosque timetable or iqamah times.
- Accounts, sync, cloud services, web APIs.
- Audio adhan playback engine.
- Freeform absolute canvas layout.
- Quran player or other unrelated features.

## Key decisions

### Prayer data

- Vendor **Adhan.js 4.4.6** (MIT) as a QML-compatible JS library. Local calculation only.
- Settings: location name, latitude, longitude, calculation method (12 named Adhan methods), madhab (Shafi/Hanafi), per-prayer minute adjustments (fajr, sunrise, dhuhr, asr, maghrib, isha), device local timezone.
- Defaults: Makkah coordinates (21.4225, 39.8262), Umm al-Qura method, Shafi madhab, adjustments 0.
- Next/current prayer, progress between current prayer start and next prayer, countdown (whole minutes, rounded up), transient "entered" state for 60 seconds after a prayer begins. Sunrise is shown but is not a prayer and is never "next prayer". After Isha, next is tomorrow's Fajr.

### Localization

- Config key `languageMode`: `system` | `ar` | `en`; default `system`.
- `system` resolves from the system UI languages (`ar* → ar`, `en* → en`), fallback English. It stays a mode, so new catalogs apply automatically later.
- Widget content uses an explicit **L10n catalog** layer, not the desktop `i18n()`. Catalogs own strings, direction, prayer names, month/weekday names, digit defaults, and countdown grammar (Arabic singular/dual/plural).
- Adding a language = add a catalog module + register it in `L10n.js`. Switch list is generated from the registry.
- Settings chrome stays in the desktop language. Layout preview has a preview-only language toggle.
- Resolved widget language controls direction (Arabic RTL, English LTR), independent of the desktop. Rows mirror in RTL.
- `digitStyle`: `auto` (language default) | `arabic` (Arabic-Indic) | `western`; independent of language.

### Typography

- Bundle **IBM Plex Sans Arabic** (SIL OFL 1.1) Regular, Medium, SemiBold, Bold in the package; ship the OFL text. Covers Arabic and Latin.
- `fontFamily` empty = bundled. Any installed family can be chosen from `Qt.fontFamilies()`; missing families fall back to bundled/system and settings indicate this. Thmanyah is never bundled.
- Sizes use grid-relative tokens (xs…xxl) scaled by `fontScale` (0.85–1.30), default 1.0.
- UI text uses no letter-spacing, no faux-bold, generous line height. Time/countdown use tabular features and stable-width reservation.

### Layout model

- Three independently editable surfaces: `panelHorizontal`, `panelVertical`, `full` (popup + desktop).
- A layout document is versioned JSON: `{version: 1, surfaces: {surface: {sections: [...]}}}`.
- A section: `{direction: "row"|"column"|"auto", align: "start"|"center"|"end"|"stretch", gap: "xs"|"s"|"m"|"l", items: [...]}`.
- An item: `{type, props, fit}`; `fit` is `keep` or `hideTight`. Props are validated/merged with manifest defaults.
- "auto" direction: panelHorizontal → row; panelVertical → column; full → row when width ≥ 320, else column.
- Sections stack vertically in a surface. Elements stretch or align per section. Full layouts fill available width; compact layouts size to content.
- Registry (`ElementRegistry.js`) manifests drive palette, inspector, defaults, validation, palette labels/keys, and prop metadata. Adding an element = component + manifest entry.
- Versioned loader (`LayoutModel.js`) validates, merges missing surfaces with defaults, fills defaults for missing props, preserves unknown items, and falls back safely.

### Elements (v1)

Atoms:

- `next.icon`: original SVG glyph for next prayer; size; uses theme color.
- `next.name`: localized name; Friday Dhuhr → Jumu'ah; optional "Fajr tomorrow" hint.
- `next.time`: localized clock time, 12/24 and digit style.
- `countdown`: formats `short`, `clock`, `until`, `long`, `minutes`; optional prefix; "now" during entered state; stable width.
- `progress`: `line` (fill width) or `ring` (fixed); track + accent progress; optional percent text for ring.
- `label`: variants `next`, `remaining`, `title`, `status` (dynamic entered label during first minute).
- `hijri.date`: styles `long`, `short`, `numeric`; global hijriOffset −2…+2.
- `gregorian.date`: styles `weekday`, `date`, `full`.
- `location`: configured location name or localized default.
- `custom.text`: user-provided text.
- `ornament`: original SVG (`star`, `arch`, `crescent`), accent-colored.
- `divider`: subtle line; fill width.
- `prayer.list`: block showing today's six times (sunrise optional). Props: orientation `auto`/`horizontal`/`vertical`; content `nameTime`, `iconNameTime`, `name`, `time`, `icon`, `iconTime`; showSunrise; highlightNext. Friday Dhuhr localized as Jumu'ah; sunrise muted; next highlighted with accent/weight.
- Common style: props `size` and `emphasis` where applicable. Inspector labels and option labels come from the active preview-language catalog.

### Presets

Built-in presets are ordinary layout documents, per surface:

- **Next Prayer** (default)
- **Minimal**
- **All Prayers**
- **Hero**

Preset menu applies to the current surface. Editing marks the surface as custom. Reset restores the current surface preset.

### Layout customizer

- KCM config page with surface tabs, preset selector, live preview, palette, structure builder, and inspector.
- Preview uses the real renderer with mock prayer data and the saved appearance and chosen preview language; preview has a width slider for responsiveness checks.
- Structure board shows each section as a box with header controls (direction, alignment, gap, move up/down, delete). Element chips are draggable; dropping a palette token or chip on a section box appends it. Chips have move-left/move-right, select, and remove buttons for keyboard accessibility. Palette tokens can also be clicked to append to the active/last section.
- Selecting a chip shows inspector controls generated from the element manifest (enum, bool, text). Mutations clone the draft, update the preview, and serialize to `cfg_layoutJson`. Apply/Cancel remain governed by the KCM dialog.
- "Add section" adds a row section. Empty sections render nothing in the applet.

### Theme system

- `colorSource`: `system` | `custom`; default system.
- System: tokens resolve from `Kirigami.Theme` / `Kirigami.Units`. Standard controls inherit Breeze, third-party styles, and Breeze (Union) automatically. Desktop background uses Plasma's standard configurable background; panel compact is transparent.
- Custom: built-in presets **Sahar**, **Layl**, **Nūr**, **Fajr** provide full token sets: text, muted, accent, onAccent, card, gradient top/bottom, track, ornament color. Custom mode uses `NoBackground` and draws its own rounded card in the full view; compact panels remain transparent.
- Custom background mode: `theme` (preset gradient + subtle ornament watermark), `plain` (solid card), `image` (user image URL/path + scrim using `backgroundDim`). Panel compact ignores background graphics.
- Font family and `fontScale` are independent of color source.
- Future (not v1): time-of-day tints, theme pack import/export.

### Union

- Union is a styling engine, not a component library. Plasma 6.7 tech preview (QtQuick), 6.8 beta preview including QtWidgets; opt-in, off by default; panel/applet CSS is future work.
- Widget imports no Union types. Uses `Kirigami.Theme`/`Kirigami.Units` and standard Plasma/Qt controls; custom-painted parts use semantic tokens. Union styles standard controls automatically when selected.
- Minimum Plasma 6.0 (Qt 6.6). Features like `font.features` are safe at that floor. No hard dependency on newer APIs.

### Notifications

Implemented in 0.2.0 via the `org.kde.notification` QML API. General settings: enable notifications (default off), notify at prayer time (default on), and pre-reminder minutes (0–60, default 10). Only the five prayers notify (not sunrise). Due-event detection lives in `Notifications.js` and is unit tested; at-time notifications use the prayer name (Jumu'ah on Friday), pre-reminders use the localized duration and "Fajr tomorrow" after Isha.

## Architecture

```
package/
  metadata.json
  contents/
    config/{main.xml, config.qml}
    fonts/ (IBM Plex Sans Arabic + OFL.txt)
    icons/ (prayer and ornament SVGs)
    ui/
      main.qml, CompactRepresentation.qml, FullRepresentation.qml, FontBundle.qml
      ThemeTokens.qml, SurfaceView.qml, SectionView.qml, ElementHost.qml
      elements/*.qml
      config/{configGeneral.qml, configLayout.qml, configAppearance.qml}
      code/
        Adhan.js (generated UMD wrapper), PrayerEngine.js
        Hijri.js, HijriData.js
        L10n.js, L10nAr.js, L10nEn.js
        ElementRegistry.js, LayoutModel.js, Presets.js, ThemePresets.js, PreviewState.js
tests/ (Node tests + QML smoke test)
scripts/ (vendor build, install/package)
docs/
```

- Pure JS modules are `.pragma library` QML JS libraries, imported by QML with `import "code/X.js" as X`. Node tests load them through a small QML-JS loader that strips `.pragma library`, resolves `import "..." as` against injected dependencies, and runs in `vm`.
- Applet root computes `l10n`, `tokens`, `state` (reacting to 1 Hz wall-clock timer and config changes) and passes them to `CompactRepresentation`/`FullRepresentationData` via `SurfaceView`.
- Applet stays a single pure-QML package installed with `kpackagetool6`.
- Preview uses the same `SurfaceView`/element components with `PreviewState.js` mock data (today at 15:20 Makkah) so customizer and applet cannot drift.

## Config keys (`main.xml`)

General: `languageMode`, `locationName`, `latitude`, `longitude`, `method`, `madhab`, `use24Hour`, `digitStyle`, `hijriOffset`, `adjFajr`, `adjSunrise`, `adjDhuhr`, `adjAsr`, `adjMaghrib`, `adjIsha`.

Appearance: `fontFamily`, `fontScale`, `colorSource`, `customTheme`, `backgroundMode`, `backgroundImage`, `backgroundDim`.

Layout: `layoutJson`.

## Acceptance for first runnable drop

- Installs with `kpackagetool6 --type Plasma/Applet --install package` under id `org.addaui.prayertimes`.
- Opens in `plasmawindowed org.addaui.prayertimes` without QML errors and renders the default full layout in Arabic and English.
- Settings show General, Layout, Appearance pages; layout drag/drop, presets, inspector, language, fonts, and theme switch all work and persist.
- Node tests cover engine logic, Hijri conversion, L10n formatting, layout loading/presets, and theme presets.
- QML test confirms Adhan wrapper and engine work inside Qt's QML JS engine.
- README documents install, test, configuration, and known gaps.
