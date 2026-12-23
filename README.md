# Prayer Times — KDE Plasma 6 widget

Offline prayer times for Plasma 6 with a schema-driven layout customizer, system/custom themes, a bundled modern Arabic typeface, and a Follow System / العربية / English language switcher.

- Plugin id: `org.addaui.prayertimes`
- Category: Date and Time
- Current test build: **0.5.0**
- Research notes: [`docs/research/2026-12-23-prayer-times-widget-research.md`](docs/research/2026-12-23-prayer-times-widget-research.md)
- Design: [`docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md`](docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md)
- Working on the code: [`AGENTS.md`](AGENTS.md) (commands, rules, finish checklist) and [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) (architecture, contracts, gotchas, recipes)

## What works in 0.5.0

- **Local calculation only** with [Adhan.js](https://github.com/batoulapps/adhan-js) 4.4.6 (MIT): 12 calculation methods, Shafi/Hanafi Asr, per-prayer minute adjustments, high-latitude polar-circle fallback, Hijri date with ±2 day offset, and transient “prayer has entered” state. No network at runtime.
- **Panel + popup/desktop views** render from separate configurable layouts.
- **Layout customizer** with presets (Next Prayer, Minimal, All Prayers, Hero), real live preview, width slider, preview-only language switch, palette, draggable chips and palette tokens, arrow/remove buttons, per-section direction/alignment/gap, and a manifest-generated inspector.
- **13 elements**: next-prayer icon, name, time, countdown (short / clock / until / long / minutes), progress bar and ring, prayer list/strip, labels, Hijri date, Gregorian date, location, custom text, ornaments, divider.
- **Fonts**: **Arabic automatically uses Thmanyah Sans when it is installed locally** (the font is never bundled or redistributed — see below), otherwise it uses the bundled **IBM Plex Sans Arabic** (OFL, Regular/Medium/SemiBold/Bold). English uses the bundled family unless you pick a custom font. Any installed family can be selected in Appearance for all widget text; missing families fall back to the automatic font.
- **Themes**: Follow system / Plasma (including Breeze + Union when you enable it) or custom presets **Sahar**, **Layl**, **Nūr**, **Fajr**, with preset gradient + ornament, solid card, or custom image with dim overlay. Compact panels stay transparent; custom mode draws its own card in the full view.
- **Languages**: `Follow System` (resolved from system UI languages, English fallback), `العربية` (RTL), `English` (LTR). Widget content, prayer names, countdown grammar (Arabic singular/dual/plural), dates, digits, and preview switch. Layout direction follows the widget language, not the desktop.
- **Prayer notifications** (off by default; enable in General): native KDE notifications when a prayer time enters (not sunrise) and an optional pre-reminder (0–60 minutes, default 10). Titles/bodies follow the widget language, use Jumu'ah on Friday, and use “Fajr tomorrow” after Isha. Notifications respect Do Not Disturb and are not sent retroactively; the widget must be running.
- **Icons & brand**: prayer glyphs are the purpose-built **Islamicons** (MIT) set — a shared sun-path arc across Fajr/Sunrise/Dhuhr/Asr/Maghrib/Isha. The popup/desktop header uses the custom **app badge** (`app.svg`, built from the `prayer-times` glyph) instead of an ornament, and the background watermark is the matching `prayer-times-mihrab` line-art at low opacity. Ornament options are app badge / eight-point star / mihrab arch / crescent. UI actions stay on Breeze icons. Attribution is in `THIRD_PARTY_NOTICES.md`.
- **Resilient states**: invalid calculation settings show an explained error card with an “Open settings” button (and the same reason in the panel tooltip); an empty layout shows an empty-state card instead of a blank widget.
- **Friendlier General settings**: choose from 55 offline city presets instead of typing coordinates; custom coordinates/label live under **Advanced**. Adjustments and notification details are collapsed until needed, so the page reads as Language → Location → Calculation → Display → Adjustments → Notifications. City coordinates matching a preset display the localized city name in the widget.
- **Redesigned Layout editor**: preview first, then a visual preset gallery (Next Prayer / Minimal / All Prayers / Hero) with a “Customised” badge and reset. The separate palette is gone: each section has its own **Add element** button that opens a categorized chooser sheet. Clicking a chip opens a bottom-sheet inspector (including a “Section” move menu when there are multiple sections); chip drag-reorder, drop highlighting, keyboard-friendly arrows and conditional props remain.
- **Installer** + KDE Store-ready `.plasmoid` archive script.

Not in this drop yet: custom adhan audio, freeform canvas layout, theme pack import/export, time-of-day theming, and translated settings chrome (the settings pages are English on purpose for now). The widget follows the [KDE HIG](https://develop.kde.org/hig/) where practical and uses only stable Plasma 6.0+ APIs; no Union imports or CSS.

## Install

```bash
./scripts/install.sh
```

or manually:

```bash
kpackagetool6 --type Plasma/Applet --install package     # first time
kpackagetool6 --type Plasma/Applet --upgrade package     # later
```

Then right-click your panel or desktop → **Add Widgets…** → search **Prayer Times** → add it. The existing prayer widget on your panel is not modified.

To preview in a window:

```bash
plasmawindowed org.addaui.prayertimes
```

After upgrading, reload the widget or restart Plasma so existing instances pick up changes:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

Build a `.plasmoid` archive with `./scripts/package.sh` (output in `dist/`).

## Configure

Right-click the widget → **Configure Prayer Times…**. Settings has three pages:

### General

- **Language**: Follow System — English/العربية, العربية, English. The widget switches on Apply.
- **Location & calculation**: location name, latitude/longitude (Makkah button resets to 21.4225, 39.8262), calculation method, Asr madhab. Times use the device's local time zone; no geolocation or network is used.
- **Display & adjustments**: 24-hour clock, digit style (follow language / Arabic-Indic / Western), Hijri offset, and per-prayer minute adjustments (−30…+30). If adjustments create an impossible timetable (e.g. Dhuhr pushed into Asr), the widget shows an invalid state rather than wrong times.
- **Notifications**: enable desktop notifications, choose whether to notify at prayer time, and set a pre-reminder in minutes (0 turns it off; default 10). A **Send test notification** button uses the selected language, so you can verify notifications immediately. They use KDE's notification system (`org.kde.notification`) and follow the widget's language.

### Layout

- Tabs: **Horizontal panel**, **Vertical panel**, **Popup & desktop** — each has its own layout.
- **Preset** menu applies Next Prayer, Minimal, All Prayers, or Hero to the current surface. Editing any surface marks it **Custom**.
- **Preview** uses the same renderer as the applet with mock 15:20 Makkah data; the width slider shows responsive behaviour and the preview language menu lets you check Arabic/English fit without changing saved language.
- **Elements**: click a chip to add it to the active section, or drag it onto a section box. Each group:
  - Prayer: Prayer icon, Prayer name, Prayer time, Prayer list
  - Time: Time until, Label
  - Progress: Progress (line `1:23` etc. / ring)
  - Dates & place: Hijri date, Gregorian date, Location
  - Visual: Custom text, Ornament, Divider
- **Structure**: each section card shows its elements as chips. Drag a chip onto another section (or the same section) to move it; arrows move earlier/later (keyboard-friendly); × removes. Section header has orientation (row/column/auto), alignment (start/center/end/stretch), gap, move up/down, delete. **Add section** appends a row section.
- **Inspector**: select a chip to edit its manifest-defined options, plus “When space is tight: Keep / Hide when tight”. Inspector labels and option labels follow the preview language.
- Nothing is saved until you press **Apply**. **Cancel** discards the draft.

### Appearance

- Font (Bundled IBM Plex Sans Arabic or any installed family), text scale 85–130%. With no custom font selected, **Arabic automatically uses a locally installed `thmanyah sans`** and English uses the bundled IBM Plex Sans Arabic; choose a font explicitly to override both.
- Color source: Follow system / Plasma theme or Custom. Theme cards select Sahar/Layl/Nūr/Fajr and switch to custom automatically.
- Custom background: preset gradient + ornament, solid card, or image with a dim overlay. The preview updates live.

### Thmanyah font for Arabic

Thmanyah (ثمانية) is **not bundled or redistributed** by this widget because its [licence](https://font.thmanyah.com/licenses-en) prohibits sharing the font files or making them extractable. Instead:

1. Request the official download at <https://font.thmanyah.com/> (the site emails the font files) and extract them.
2. Install the Thmanyah Sans files for your user, either with your font manager or:

   ```bash
   ./scripts/install-thmanyah-font.sh /path/to/extracted/fonts
   ```

   The script only copies files you already have into `~/.local/share/fonts/thmanyah/` and runs `fc-cache`; it never downloads the font. If no directory is given it searches `~/Downloads`.
3. Reopen the widget's settings (or restart the widget). Arabic text now uses Thmanyah Sans automatically. Appearance shows whether Thmanyah was detected.

On this machine the Thmanyah Sans WOFF2 files already present in `~/my-projects/ai-course/public/fonts` were installed this way; no Thmanyah font file exists in the repo or package. If your system's font stack does not read WOFF2, use the TTF/OTF from the official download.

## Files

```text
package/                              the installable Plasma applet
  metadata.json
  contents/config/{main.xml, config.qml}
  contents/fonts/                     bundled OFL font files + OFL.txt
  contents/icons/                     original prayer/ornament SVGs
  contents/ui/
    main.qml, CompactRepresentation.qml, FullRepresentation.qml
    SurfaceView.qml, SectionView.qml, ElementHost.qml
    ThemeTokens.qml, FontBundle.qml
    elements/*.qml                    renderers selected by the manifest
    config/configGeneral.qml, configLayout.qml, configAppearance.qml
    code/
      Adhan.js                        generated wrapper around the vendored UMD bundle
      PrayerEngine.js                 Adhan -> state (next/current/progress/timeline)
      Hijri.js, HijriData.js          Umm al-Qura conversion (1356–1500 AH)
      L10n.js, L10nAr.js, L10nEn.js   language catalogs and formatters
      ElementRegistry.js              self-describing element manifests
      LayoutModel.js, Presets.js      validated versioned layout docs + presets
      ThemePresets.js                 custom theme token sets
      PreviewState.js                 mock state for the customizer preview
      Notifications.js                pure at-time / pre-reminder due-event logic
vendor/adhan.umd.min.js
scripts/                              install, package, vendor Adhan, generate Hijri table, install local Thmanyah font
tests/                                Node unit tests + QML tests + visual harnesses
docs/                                 research brief, design, implementation plan
```

Architecture in one line: pure JS data modules + a schema-driven layout renderer shared by the applet and the customizer preview; settings only mutate versioned JSON layout documents.

## Add an element later

1. Create `package/contents/ui/elements/YourElement.qml` accepting `element`, `prayerState`, `tokens`, and `l10n` properties (see existing elements).
2. Add a manifest entry to `ElementRegistry.js` with `type`, `component`, `group`, `labelKey`, and `props` (enum/bool/text with defaults and label keys).
3. Add label keys to `L10nAr.js` and `L10nEn.js`; add a catalog for a new language and register it in `L10n.js`.

The palette, inspector, validation, defaults, preview and presets pick it up automatically.

## Development & verification

```bash
node --test tests/*.test.mjs
QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_engine.qml
QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_layout_page.qml
QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_notification.qml
QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_general_page.qml
/usr/lib64/qt6/bin/qmllint package/contents/ui/main.qml
```

Visual checks used during development:

```bash
/usr/lib64/qt6/bin/qml tests/qml/VisualHarness.qml     # default layouts, themes, RTL/LTR, panels
/usr/lib64/qt6/bin/qml tests/qml/GalleryHarness.qml    # every element type/variant
```

`tests/` (38 Node tests + 21 QML tests) covers: engine outputs for Makkah 2026-12-23, midnight/after-Isha boundaries, Jumu'ah, madhab/adjustments/Hijri offset, invalid locations/times, DST/date-line/polar cities, Arabic countdown grammar, Follow System resolution, manifest/catalog completeness, presets, layout normalization/corruption, theme contrast, notification due-events (at-time, pre-reminder, long jumps, tomorrow's Fajr before midnight, localized text), bundled icon/licence/metadata checks, conditional-prop visibility, city preset lookup/localization, QML engine smoke, customizer page logic (add/drop/move/preset/remove/surface switching/preview language/external reload/inspector move), and General page city/coordinate logic.

Adhan.js and IBM Plex notices are in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). This project is GPL-3.0-or-later; see [`LICENSE`](LICENSE).
