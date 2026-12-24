# Prayer Times — KDE Plasma 6 widget

Offline prayer times for Plasma 6 with a schema-driven layout customizer, system/custom themes, a bundled modern Arabic typeface, and a Follow System / العربية / English language switcher.

- Plugin id: `org.addaui.prayertimes`
- Category: Date and Time
- Current test build: **0.10.0**
- Research notes: [`docs/research/2026-12-23-prayer-times-widget-research.md`](docs/research/2026-12-23-prayer-times-widget-research.md)
- Design: [`docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md`](docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md)
- Working on the code: [`AGENTS.md`](AGENTS.md) (commands, rules, finish checklist) and [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) (architecture, contracts, gotchas, recipes)

## What works in 0.10.0

- **Local calculation only** with [Adhan.js](https://github.com/batoulapps/adhan-js) 4.4.6 (MIT): 12 calculation methods, Shafi/Hanafi Asr, per-prayer minute adjustments, high-latitude polar-circle fallback, Hijri date with ±2 day offset, and transient “prayer has entered” state. No network at runtime.
- **Panel + popup/desktop views** render from separate configurable layouts.
- **Layout editor**: your layout is shown as rows of blocks. Drag blocks to move them, drop one between two rows to give it a row of its own, drop it at the side of a row for a column beside it, or drag new ones in. One tall block can stand beside several rows ("Two columns" under Layouts shows it). The preview stays in view, and clicking something in it selects it. Settings of the selected block appear beside the layout, never in a dialog.
- **Exact control**: sizes, spacing, margins, position, box width, opacity, weight and color per block, in pixels. Text and duas can stand at the start, middle or end of their box. Undo, redo, and "go back to saved". The page always says whether what you see is saved or not applied yet.
- **Panel look**: the text stands directly on the panel, or on a rounded card with a shadow in your theme's colors. The card follows the time of day: the sky, the clay or the tile changes as the day passes, with a small picture of the theme beside the text. Choose it in Layout or Appearance.
- **14 elements**: next-prayer icon, name, time, countdown (short / clock / until / long / minutes), progress (sun path, bar or ring), prayer list/strip, labels, Hijri date, Gregorian date, location, custom text, ornaments, divider, and a dua that changes every hour.
- **Fonts**: the large prayer name is set in **Reem Kufi**, a geometric Kufic; other Arabic text uses **Noto Naskh Arabic**, and English text uses **Vazirmatn** because the naskh has no Latin letters. All three are bundled (OFL). Any installed family can replace them in Appearance; missing families fall back to the bundled fonts.
- **Themes**: Follow system / Plasma (including Breeze + Union when you enable it) or custom presets: light **Sahar** and **Fajr**, dark **Layl**, **Ufuq**, **Khatt** and **Zellij**, with preset gradient, solid card, or custom image with dim overlay. Custom mode draws its own card in the full view.
- **Languages**: `Follow System` (resolved from system UI languages, English fallback), `العربية` (RTL), `English` (LTR). Widget content, prayer names, countdown grammar (Arabic singular/dual/plural), dates, digits, and preview switch. Layout direction follows the widget language, not the desktop.
- **Athan** (off by default): plays a recording you choose from your computer when a prayer time enters, with an optional separate one for Fajr, a volume, and a choice of prayers. Stop it from the notification or the popup; the dua after the athan can follow. **No recording is included.** Needs Qt Multimedia; everything else works without it.
- **Dua reminders** (off by default): 1 to 12 random moments a day between the hours you choose. 24 duas are included, 16 from the Quran and 8 from hadiths graded sahih or hasan on [HadeethEnc](https://hadeethenc.com), each shown with its source.
- **Prayer notifications** (off by default; enable in Athan and reminders): native KDE notifications when a prayer time enters (not sunrise) and an optional pre-reminder (0–60 minutes, default 10). Titles/bodies follow the widget language, use Jumu'ah on Friday, and use “Fajr tomorrow” after Isha. Notifications respect Do Not Disturb and are not sent retroactively; the widget must be running.
- **Sun path**: the popup draws the sun at its real position for the day, from the actual sunrise and maghrib times. Each prayer is a dot on the curve, the stretch since the last prayer is lit, and the sun becomes an outline below the horizon.
- **Themes with their own popup**: these replace the popup layout with a complete design. Point at any prayer to preview it. Movement stops when the popup is closed or animations are off in System Settings. Appearance → "Use this theme's own popup design" switches back to your layout in the theme's colors.
  - **Sahar** (light): a clay wall with six triangular openings that light up as the prayers pass; their depth and the clay follow the sun.
  - **Fajr** (light): the time in slowly drifting dawn colors, different for every prayer, with the day as a glass strip.
  - **Layl** (dark): a 24-hour dial under twinkling stars. The gold arc is the wait, and it sweeps to the prayer you point at.
  - **Ufuq** (horizon): a landscape that follows the real time, with dawn, day, dusk and stars, the moon in its Hijri phase, and a town whose windows light up at Maghrib. Lanterns hang between the minarets in Ramadan.
  - **Khatt** (script): the prayer's name fills the card, and its letters fill with color as the wait passes.
  - **Zellij** (tilework): a bright tile for the next prayer with a rosette that fills petal by petal; each prayer has its own color.
- **Glyphs**: six original solid prayer glyphs, each with its own silhouette so they stay distinct at panel size. Ornaments: app badge, eight-point star, mihrab arch, crescent.
- **Resilient states**: invalid calculation settings show an explained error card with an “Open settings” button (and the same reason in the panel tooltip); an empty layout shows an empty-state card instead of a blank widget.
- **City presets**: choose from 55 offline cities instead of typing coordinates; custom coordinates and label live under **Advanced**.
- **Settings in Arabic or English**: the settings follow the widget's language, or can have their own.
- **Installer** + KDE Store-ready `.plasmoid` archive script.

Not here yet: iqamah times, Ramadan mode, monthly timetable, qibla, and theme import/export. The widget follows the [KDE HIG](https://develop.kde.org/hig/) where practical and uses only stable Plasma 6.0+ APIs; no Union imports or CSS.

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

Right-click the widget → **Configure Prayer Times…**. Settings has four pages:

### General

- **Languages**: one for the widget (follow the system, العربية, English) and one for these settings (same as the widget, or fixed). The window's own buttons, such as Apply, always use the system language.
- **Location & calculation**: location name, latitude/longitude (Makkah button resets to 21.4225, 39.8262), calculation method, Asr madhab. Times use the device's local time zone; no geolocation or network is used.
- **Display & adjustments**: 24-hour clock, digit style (follow language / Arabic-Indic / Western), Hijri offset, and per-prayer minute adjustments (−30…+30). If adjustments create an impossible timetable (e.g. Dhuhr pushed into Asr), the widget shows an invalid state rather than wrong times.

### Layout

- **Taskbar**, **Side panel** and **Popup** each have their own layout.
- The **preview** uses the widget's own renderer with an example time. The slider changes its size; the button beside it shows the other language. Neither changes your settings.
- **Blocks**: click one to select it, drag it to move it. The button at the end of a row opens the row's settings (direction, alignment, spacing). Keyboard: Tab, Enter to select, Delete to remove.
- Tabs beside the blocks: the **selected** block, row or whole layout; **Add**; and **Layouts**, four ready-made ones marked "In use" or "Selected".
- If a theme draws its own popup, the page says so and offers to use your layout instead.
- Nothing is saved until you press **Apply**.

### Appearance

- Font (bundled Reem Kufi + Noto Naskh Arabic (Vazirmatn in English), or any installed family), text size 80–135%. Choosing a font replaces all bundled families.
- Color source: Follow system / Plasma theme or Custom. Theme cards select Sahar/Fajr/Layl/Ufuq/Khatt/Zellij and switch to custom automatically.
- Custom background: preset gradient, solid card, or image with a dim overlay. The preview updates live.

### Athan and reminders

- **Athan**: choose a recording, listen to it, set the volume and the prayers.
- **Dua reminders**: how many a day, and between which hours.
- **Prayer notifications**: at prayer time, and optionally some minutes before.

The widget must be running. After sleep, an athan that is more than two minutes late is not played.

### Using Thmanyah

Thmanyah (ثمانية) is not bundled because its [licence](https://font.thmanyah.com/licenses-en) prohibits sharing the files. If you have the official files, install them with your font manager or `./scripts/install-thmanyah-font.sh /path/to/fonts`, then choose **thmanyah sans** in Appearance.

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
    config/*.qml                      the four settings pages and their parts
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
2. Add a manifest entry to `ElementRegistry.js` with `type`, `component`, `group`, `labelKey`, and `props` (enum/bool/text/size with defaults and label keys).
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
/usr/lib64/qt6/bin/qml tests/qml/DayHarness.qml        # popup through the day, presets, narrow widths
/usr/lib64/qt6/bin/qml tests/qml/GalleryHarness.qml    # every element type/variant
```

`tests/` (53 Node tests + 42 QML tests) covers: engine outputs for Makkah 2026-12-23, midnight/after-Isha boundaries, Jumu'ah, madhab/adjustments/Hijri offset, invalid locations/times, DST/date-line/polar cities, Arabic countdown grammar, Follow System resolution, manifest/catalog completeness, presets, layout normalization/corruption, theme contrast, notification due-events (at-time, pre-reminder, long jumps, tomorrow's Fajr before midnight, localized text), bundled icon/licence/metadata checks, conditional-prop visibility, city preset lookup/localization, QML engine smoke, the layout editor with real mouse drags in both directions, undo and saved state, dua schedule, athan rules, a translation for every settings text, and General page city/coordinate logic.

Adhan.js and font notices are in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). This project is GPL-3.0-or-later; see [`LICENSE`](LICENSE).
