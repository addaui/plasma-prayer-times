# Prayer Times Plasma Widget Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship and install a testable Plasma 6 prayer-times widget (`org.addaui.prayertimes`) with offline Adhan.js calculation, data-driven customizable layouts, system/custom themes, bundled Arabic font, and a Follow System/Arabic/English language switcher.

**Architecture:** Pure QML/JS KPackage. `.pragma library` JS modules own prayer calculation/Hijri/localization/layout/theme data; QML components render a schema-driven section layout and a drag-and-drop KCM customizer through the same renderer.

**Tech Stack:** Qt 6.12 / Plasma 6.8 runtime, QML, JavaScript, Adhan.js 4.4.6 (MIT), Kirigami, KConfig, IBM Plex Sans Arabic (OFL), Node test runner, qmltestrunner, plasmawindowed.

**Spec:** `docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md`

## Global Constraints

- Package id: `org.addaui.prayertimes`; category `Date and Time`; `X-Plasma-API-Minimum-Version: "6.0"`.
- No network at runtime; no API; no Thmanyah font files bundled; no Union imports.
- Arabic/English catalogs; Follow System fallback English; Arabic RTL.
- Defaults: Makkah 21.4225/39.8262, UmmAlQura, Shafi, adjustments 0, languageMode `system`, colorSource `system`, fontScale 1.0, amount layout from Presets.
- Local Docker/dev environment: `/usr/lib64/qt6/bin/{qml,qmltestrunner,qmllint}`, `kpackagetool6`, `plasmawindowed`, `node`, `spectacle`; no `plasmoidviewer`.

## Review Focus

- 1 Hz recomputation and invalid adjustment gaps: engine must return invalid state without throwing.
- After Isha/before Fajr: next/current/progress must cross midnight correctly and mark `isTomorrow`.
- Arabic countdown grammar for 0/1/2/3–10/11+ hours and minutes.
- Unknown/corrupt `layoutJson` or removed element types: widget must still render defaults without errors.
- RTL/LTR switching and preview language override must not mutate saved config.
- Font absent/not loaded: fall back to bundled family without blank text.

---

### Task 1: Vendor Adhan.js and build QML wrapper

**Files:**
- Create: `package/contents/ui/code/Adhan.js` (generated), `scripts/vendor-adhan.mjs`, `tests/helpers/loadQmlJs.mjs`

**Interfaces:**
- Produces: `Adhan.js` top-level `var lib` + `function createCalculator()` returning the Adhan namespace, usable from other `.pragma library` modules via `import "Adhan.js" as Adhan` and from Node through the QML-JS test loader.

- [ ] Download `adhan@4.4.6` UMD bundle to `vendor/adhan.umd.min.js`; script wraps it in a `.pragma library` file with `var lib = (function(){ ... })(); function getLibrary(){ return lib; }`.
- [ ] Add `loadQmlJs(path, deps)` helper that strips `.pragma library`, translates `import "x.js" as X` to injected deps, and returns exports from a `vm` context.
- [ ] Test in Node and QML that `CalculationMethod.UmmAlQura()` and `PrayerTimes` work.

### Task 2: Hijri Umm al-Qura module

**Files:**
- Create: `package/contents/ui/code/HijriData.js`, `package/contents/ui/code/Hijri.js`, `scripts/generate-hijri-data.mjs`
- Test: `tests/hijri.test.mjs`

**Interfaces:**
- `Hijri.fromDate(dateMs, offsetDays)` → `{year, month, day}` or `null`.
- `Hijri.today(dateMs, offsetDays)` same; range 1356–1500 AH.

- [ ] Generate month-length table from Node ICU `en-u-ca-islamic-umalqura` for 1356–1500 AH; store start year, epoch day of 1 Muharram 1356, lengths array.
- [ ] Write conversion using local civil day number and cumulative month starts; apply offset; test 1 Ramadan 1447, 1 Muharram 1448, offset ±1, out-of-range.
- [ ] Verify with QML loader.

### Task 3: Localization catalogs and formatters

**Files:**
- Create: `package/contents/ui/code/L10nAr.js`, `L10nEn.js`, `L10n.js`
- Test: `tests/l10n.test.mjs`

**Interfaces:**
- `L10n.resolveLanguage(mode, uiLanguages)` → `"ar"|"en"`.
- `L10n.supported()` → `[{id, nativeName}]`.
- `L10n.make(lang, digitStyle, use24)` → object with `lang`, `isRtl`, `digitStyle`, `use24`, `strings`, `t(key)`, `prayer(id, opts)`, `time(ms)`, `countdown(state, format, prefix)`, `countdownSample(format, prefix)`, `percent(fraction)`, `hijri(hijri, style)`, `gregorian(ms, style)`, `status(state)`, `digits(value)`.
- Catalog contract: `id`, `nativeName`, `direction`, `strings`, `formatHM(hours, minutes, short, digits)`, `ampm(hour24, digits)`.

- [ ] Arabic grammar: 0/1/2/3–10/11+ hour and minute forms; combine with `و`; prefix `بعد`.
- [ ] English short/long forms; minutes format uses full plural; `clock`, `until`, `now`.
- [ ] Prayer names incl. Jumu'ah and Fajr-tomorrow; Hijri/Gregorian months/weekdays; element/prop labels for customizer.
- [ ] Test digit styles, 12/24 time, system resolution fallback, countdown samples, Arabic plurals.

### Task 4: Prayer engine

**Files:**
- Create: `package/contents/ui/code/PrayerEngine.js`
- Test: `tests/prayer-engine.test.mjs`

**Interfaces:**
- `PrayerEngine.METHODS` → ordered method ids: `UmmAlQura`, `MuslimWorldLeague`, `Egyptian`, `Karachi`, `Dubai`, `Qatar`, `Kuwait`, `MoonsightingCommittee`, `Singapore`, `Turkey`, `Tehran`, `NorthAmerica`.
- `PrayerEngine.computeState(nowMs, cfg)` with cfg `{latitude, longitude, method, madhab, adjustments:{fajr,sunrise,dhuhr,asr,maghrib,isha}, hijriOffset}` → `{now, dateKey, isValid, error, today, tomorrow, timeline, next:{id,time,dateKey,isTomorrow}, current:{id,time,dateKey}, progress, remainingMin, justEntered, isFriday, hijri}`.
- Invalid input/gaps → `isValid:false`, no throw.

- [ ] Wrap Adhan params, madhab, adjustments; calculate yesterday/today/tomorrow.
- [ ] Select next/current across midnight; progress fraction; ceil remaining minutes; justEntered < 60 s; timeline flags; Friday; Hijri.
- [ ] Tests: Umm al-Qura known values for Makkah, midnight boundary, after Isha next=Fajr tomorrow, DST city, polar city validity, invalid gaps.

### Task 5: Layout/theme data modules

**Files:**
- Create: `package/contents/ui/code/ElementRegistry.js`, `Presets.js`, `LayoutModel.js`, `ThemePresets.js`, `PreviewState.js`
- Test: `tests/layout.test.mjs`, `tests/theme.test.mjs`

**Interfaces:**
- Registry: `list()`, `get(type)`, `componentFor(type)`, `defaultProps(type)`, `wantsFillWidth(element)`, `groups()`.
- LayoutModel: `load(jsonString)`, `clone(obj)`, `validate(doc)`, `defaults()`, `surfaceDefaults()`.
- Presets: `list()`, `get(name)` → full doc; each preset has all 3 surfaces.
- ThemePresets: `list()`, `get(id)` → tokens `{nameKey, card, gradientTop, gradientBottom, text, muted, accent, onAccent, track, ornamentColor}`.
- PreviewState: `state(l10n)` sample state for preview.

- [ ] Define manifests/props for all 12 elements; component filenames.
- [ ] Implement 4 presets × 3 surfaces, layout sanitizer/defaults/unknown preservation; tests.
- [ ] Implement 4 theme presets; contrast sanity tests.

### Task 6: Fonts and icons

**Files:**
- Create: `package/contents/fonts/IBMPlexSansArabic-{Regular,Medium,SemiBold,Bold}.ttf`, `OFL.txt`
- Create: `package/contents/icons/{prayer-fajr,prayer-sunrise,prayer-dhuhr,prayer-asr,prayer-maghrib,prayer-isha,ornament-star,ornament-arch,ornament-crescent}.svg`

- [ ] Download OFL fonts from Google Fonts; verify names/sizes.
- [ ] Author simple original stroke icons and ornaments (black stroke, transparent background) for mask/tint rendering.

### Task 7: Package metadata, config schema, QML rendering components

**Files:**
- Create: `package/metadata.json`, `contents/config/main.xml`, `contents/config/config.qml`
- Create: `ui/main.qml`, `CompactRepresentation.qml`, `FullRepresentation.qml`, `FontBundle.qml`, `ThemeTokens.qml`, `SurfaceView.qml`, `SectionView.qml`, `ElementHost.qml`
- Create: `ui/elements/*.qml` for the 12 elements

- [ ] `main.qml`: `PlasmoidItem`, timer, config bindings, l10n/theme/state, tooltip, compact/full reps, background hints.
- [ ] SurfaceView/SectionView/ElementHost responsive layout via RowLayout/ColumnLayout, auto direction, align, gap, fit, mirroring.
- [ ] Elements rendering from state/l10n/tokens; stable countdown width; progress line/ring.
- [ ] `qmllint` and `plasmawindowed` smoke run; fix runtime errors.

### Task 8: Settings pages and customizer

**Files:**
- Create: `ui/config/configGeneral.qml`, `configAppearance.qml`, `configLayout.qml`

- [ ] General: language (Follow System/العربية/English), location, method, madhab, 12/24, digits, hijri offset, 6 adjustments.
- [ ] Appearance: color source, preset, background mode/image/dim, font family + installed list, scale; live preview label.
- [ ] Layout: surface tabs, presets, real preview with mock state + width slider + preview language toggle, palette tokens, sections board with drag/drop + chips actions, inspector generated from registry, add section, reset.
- [ ] Verify cfg sync (JSON round-trip), keyboard fallback, no config write until Apply.

### Task 9: Install, tests, docs, visual verification

**Files:**
- Create: `scripts/install.sh`, `README.md`, `tests/qml/tst_engine.qml`, maybe `LICENSE`/third-party notices.

- [ ] `node --test tests/*.test.mjs` passes; QML test with qmltestrunner passes.
- [ ] `kpackagetool6 --type Plasma/Applet --install package` (or upgrade) succeeds; `kpackagetool6 --show org.addaui.prayertimes`.
- [ ] Run `plasmawindowed org.addaui.prayertimes`; inspect stderr; capture screenshot; check default Arabic/English and custom theme preview via config pages if feasible.
- [ ] Write README with install/test steps, settings, how to add widget, known gaps.
- [ ] Do not modify user's panel or existing prayer widget.
