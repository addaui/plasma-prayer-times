# Developer guide — Prayer Times Plasma widget

Deep reference for agents working in this repository. Start with [`AGENTS.md`](../AGENTS.md) for commands, rules, and the read order. This file explains how the pieces connect, the contracts and gotchas that are not obvious from the code, and the recipes for common changes.

Last updated for **v0.13.0** (2026-12-24).

## 1. What exists

- Pure QML/JS Plasma 6 applet, package id `org.addaui.prayertimes`.
- **Offline** prayer calculation with Adhan.js 4.4.6 (vendored UMD bundle), 12 named methods, Shafi/Hanafi Asr, per-prayer minute adjustments, polar-circle fallback, Hijri date conversion, notifications, localized widget content (Arabic/English), bundled OFL fonts (Reem Kufi, Vazirmatn), data-driven customizable layouts with a preset gallery + section builder + inspector sheets, system/custom themes, offline city presets.
- No C++ plugin, no build system, no runtime dependencies besides Plasma 6 / Qt 6.
- Local git repository, no remote yet.
- Installed for the current user at `~/.local/share/plasma/plasmoids/org.addaui.prayertimes/`; archived package in `dist/`.

Document map:

| File | Role |
|---|---|
| `README.md` | User-facing behavior, settings, install, licensing, font instructions. Keep in sync with user-facing changes. |
| `AGENTS.md` | Agent entry point: commands, hard rules, read order, finish checklist. |
| `docs/DEVELOPMENT.md` | This file: architecture, contracts, gotchas, recipes. |
| `docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md` | Original design decisions (some later details changed — see §10). |
| `docs/superpowers/plans/2026-12-23-prayer-times-widget.md` | Original implementation plan/history, not a live task list. |
| `docs/reviews/2026-12-23-ui-ux-review.md` | UI/UX audit, icon research, backlog, implementation status. |
| `docs/reviews/icon-comparison.png` | Rendered icon comparison used to choose Islamicons for v0.3 (replaced in v0.6). |
| `docs/research/2026-12-23-prayer-times-widget-research.md` | Primary-source research: Plasma 6 widget APIs, Adhan.js, Union, Thmanyah licence. |

## 2. Architecture and data flow

```text
plasmoid.configuration (KConfig keys from contents/config/main.xml)
        │
        ▼
main.qml (PlasmoidItem)
  ├─ CityPresets.find(lat, lon) ──► matchedCity / localized locationName
  ├─ PrayerEngine.computeState(now, engineConfig) ──► prayerState (recomputed every tick)
  ├─ L10n.resolveLanguage(cfg.languageMode, system UI languages) ──► l10n = L10n.make(...)
  ├─ LayoutModel.load(cfg.layoutJson) ──► layoutDoc.surfaces.{panelHorizontal,panelVertical,full}
  ├─ ThemeTokens(appearanceCfg, bundledFamily, resolvedLanguage)
  ├─ Timer(1 s): update `now`, run checkNotifications(prevMs, nowMs)
  ├─ CompactRepresentation ─► SurfaceView(surface = panelHorizontal | panelVertical, compact)
  └─ FullRepresentation    ─► SurfaceView(surface = "full") or status card
                                 │
                                 ▼
                     SurfaceView (ColumnLayout, layout sections)
                         └─ SectionView (row/column, alignment, gap)
                               └─ ElementHost (Loader by manifest component)
                                     └─ elements/*.qml
```

`FullRepresentation` is reused verbatim by config previews with `preview: true`, `appletMode: false`, mock state (`PreviewState.make()`), and draft appearance props. Keep previews on the real renderer so the customizer cannot drift from the applet.

QML files and their responsibilities:

| File | Responsibility |
|---|---|
| `ui/main.qml` | Reads config, computes state/l10n/theme/layout each tick, tooltips, background hints, compact/full reps, notifications dispatch, `openConfiguration()`. |
| `ui/CompactRepresentation.qml` | Panel item. Picks vertical vs horizontal surface from `plasmoid.formFactor`. Clicking toggles expanded via `toggleRequested`. Shows a fallback text if the layout is empty. Its content is a `PanelStrip`. |
| `ui/PanelStrip.qml` | What the panel shows, also used by the settings previews: the layout alone, or on a card (`card`, from `panelStyle`). `PanelLook.make()` gives the card's colors for the minute; text gets them through `ThemeTokens.ink`. The shadow is drawn inside the panel, because a panel cuts off anything beyond it. `main.qml` sets `Plasmoid.CanFillArea` for the card; the enum is on `Plasmoid`, not `PlasmaCore.Types`. `PanelArt` has its own place, never behind text. |
| `ui/FullRepresentation.qml` | Desktop/popup view and config preview. Draws custom theme background only in custom/preview mode. Detects invalid/empty states and shows `statusColumn` (icon, title, detail, optional Open settings button). `appletMode` enables the button; `configureRequested` is handled in `main.qml`. `uiScale` (not `scale`) wraps `tokens.scale`. |
| `ui/SurfaceView.qml` | Bands below each other, each a row of `SectionStack` columns (see `Bands.js`). Exposes `constraintWidth`; compact passes the panel width so `hideTight` can react to thin vertical panels. Mirrors layout in RTL via `LayoutMirroring`. |
| `ui/SectionView.qml` | Positions a `RowLayout` or `ColumnLayout` inside the full-width section according to `direction`/`align`. Resolves `"auto"`: horizontal panel → row, vertical → column, full → row when measured width ≥ ~320 px. `tight` hides `fit: "hideTight"` elements (full < 280 px, vertical panel < 68 px). |
| `ui/ElementHost.qml` | Loads `Registry.componentFor(type)` (`"elements/X.qml"`), sizes host from item implicit size, sets `Layout.fillWidth` for `align: stretch`/divider, passes context via `Binding { when: loader.item !== null }`. Also passes `surface` and `availableWidth` only to `prayer.list`. |
| `ui/ThemeTokens.qml` | Resolves semantic colors, font families, pixel sizes, gaps, padding/radius. System mode reads `Kirigami.Theme`; custom mode reads `ThemePresets.js`. Fonts: an explicit installed family replaces everything; otherwise `fontFamily` is Vazirmatn and `displayFamily` is Reem Kufi. |
| `ui/FontBundle.qml` | Loads the bundled variable fonts; exposes `.family` (Vazirmatn), `.arabicFamily` (Noto Naskh Arabic) and `.displayFamily` (Reem Kufi). |
| `ui/SceneBase.qml` | Logic shared by themes that draw the whole popup: shown prayer, pointing at a prayer (`point(id, inside)`), `elapsed`, wait text, design units (`unit`, `px()`), `extra` height, `motion` (0 when animations are off), `live` (endless motion only while visible), `viewMs` (a clock that travels to the pointed prayer). `FullRepresentation` loads `Scene<Name>.qml` for `tokens.scene` with `setSource(url, properties)` (its first size must be right) when `tokens.scene` is set and the state is valid. |
| `ui/SkyCanvas.qml` | Ufuq landscape for any moment `ms`; colors and positions come from `code/Sky.js`. Keep the sun below `clearTop`: `tst_scenes` reads the pixels behind the text and requires 4.5:1. |
| `ui/SurfaceView.qml` `fitHeight` | Panel thickness. Two naskh lines need 58 px at natural spacing, so in a thinner panel the line boxes overlap. |
| `ui/elements/*.qml` | One root component per element type. Inputs: `element` (`{type, props, fit}`), `prayerState`, `tokens`, `l10n`; `prayer.list` also gets `surface`/`availableWidth`. |
| `ui/config/config*.qml` | KCM pages; see §6. |

## 3. Pure JS modules (`package/contents/ui/code/`)

All modules are QML JS libraries: first line `.pragma library`; imports use **`.import "File.js" as Alias`** (not ECMAScript `import`). Top-level functions/vars are exported. Node tests load them with `tests/helpers/loadQmlJs.mjs`, which strips `.pragma library`, rewrites `.import "…" as Alias` to injected `__deps["Alias"]`, and runs in `vm`. Therefore Node tests must pass dependencies keyed by **alias name** (`Adhan`, `HijriData`, `Hijri`, `Ar`, `En`, `Registry`, `Presets`, `PrayerEngine`). Use `import assert from "node:assert"` (non-strict) in tests: VM objects fail strict prototype checks.

### `PrayerEngine.js`

- Imports `Adhan.js` and `Hijri.js`.
- `METHODS` (order used by settings): `UmmAlQura`, `MuslimWorldLeague`, `Egyptian`, `Karachi`, `Dubai`, `Qatar`, `Kuwait`, `MoonsightingCommittee`, `Singapore`, `Turkey`, `Tehran`, `NorthAmerica`.
- `computeState(nowMs, cfg)` → state:
  - `{ now, dateKey, tomorrowDateKey, locationName, isValid, error, today:{fajr,sunrise,dhuhr,asr,maghrib,isha}, tomorrow:{…}, timeline:[{id,time,dateKey,isSunrise,isCurrent,isNext}], next:{id,time,dateKey,isTomorrow}, current:{id,time,dateKey}, progress (0–1), remainingMin (ceil), justEntered (<60 s after current start), isFriday, hijri:{year,month,day}|null }`.
  - Before Fajr: current = yesterday's Isha, next = today's Fajr. After Isha: current = today's Isha, next = tomorrow's Fajr (`isTomorrow: true`). At exact prayer time the next prayer switches; `justEntered` is true for 60 s.
  - `error`: `""` | `"invalid_location"` | `"invalid_date"` | `"invalid_times"`; invalid state returns mostly empty/null fields and never throws.
  - Sunrise is in `timeline` but never `next`/`current` and never notifies.
- Adhan bundle gotcha: `params.polarCircleResolution` defaults to `Unresolved` even though README examples suggest otherwise. `makeParams` sets `PolarCircleResolution.AqrabBalad` explicitly. Validity requires finite, strictly increasing times and gaps ≥ 5 min; for `abs(latitude) > 66` only a positive gap is required because polar substitutes can legitimately be closer.
- `locationName` for the widget is computed in `main.qml` (matched city localized, else `cfg.locationName`, else localized "My location"); the engine just passes it through.
- Device local time zone only (no IANA timezone library). Coordinates and adjustments are validated/clamped/defaulted in `normalizeConfig`.
- Adhan output changes with system `TZ`; Node tests set `process.env.TZ = "Asia/Riyadh"` at the top of `prayer-engine.test.mjs`, `notifications.test.mjs`, `layout.test.mjs`.

### `Adhan.js`, `vendor/`, `scripts/vendor-adhan.mjs`

- `Adhan.js` is **generated** from `vendor/adhan.umd.min.js` (Adhan 4.4.6, MIT). The UMD is evaluated inside a closure that provides CommonJS `exports`/`module`; `getLibrary()` returns the namespace. Do not hand-edit; rerun `node scripts/vendor-adhan.mjs`.

### `Hijri.js` / `HijriData.js` / `scripts/generate-hijri-data.mjs`

- Umm al-Qura month-length table for **1356–1500 AH** generated from Node/ICU (`en-u-ca-islamic-umalqura`). `fromDate(dateMs, offsetDays)` converts a local civil date; positive offset advances the displayed Hijri date; out-of-range/invalid → `null`. Regenerate with `node scripts/generate-hijri-data.mjs` if the range must expand.

### `L10n.js` + `L10n*.js` (one catalog per language)

- `resolveLanguage(mode, uiLanguages)` — explicit `ar`/`en` wins; `system` matches the first supported base language; fallback English. `supported()` lists catalogs.
- `make(lang, digitStyle, use24)` returns `{ lang, isRtl, digitStyle, use24, strings, t(key), prayer(id,{isJumuah,tomorrow,withTomorrowHint}), time(ms), countdown(state,format,prefix), countdownSample(format,prefix), percent(fraction), duration(minutes,short), template(key,replacements), hijri(hijri,style), gregorian(ms,style), status(state), digits(value) }`.
- Countdown formats: `short` (`بعد ١س ٢٣د` / `in 1h 23m`), `long`, `clock`, `until`, `minutes`; `justEntered` or no remaining minutes → "Now"/"الآن". `countdownSample` gives a worst-case string for stable width via `TextMetrics`.
- Digits: `digitStyle` is `auto` (Arabic uses Arabic-Indic, English Western), `arabic`, or `western`. Arabic AM/PM stays `ص/م` even with Western digits.
- Each catalog is a module with `id`, `nativeName`, `direction`, `strings`, and `formatHM(hours, minutes, short, digits)` (plus helpers). Arabic handles singular/dual (`ساعتين`, `دقيقتين`)/3–10/11+.
- Strings include widget labels, prayer names, Hijri/Gregorian months + weekdays, methods, element/prop/option labels for the Inspector, `notify.*`, and `status.*`.
- **Adding a language:** see “Add a language” below.
- Settings pages use `SettingsText.js` instead: a dictionary keyed by the English text, reached through `SettingsLanguage.qml` and each page's `tr()`. `config.qml` translates the page names the same way, from the applied settings.

### `Notifications.js`

- Pure scheduling, no KNotification dependency:
  - `dueEvents(nowMs, previousMs, state, { enabled, atTime, preMinutes })` checks five prayers today + tomorrow's Fajr. `at` fires when `previousMs < target <= nowMs`; `pre` fires when `previousMs < target - preMinutes*60000 <= nowMs` and the prayer has not started yet. No events if disabled/invalid/`previousMs >= nowMs`.
  - `eventKey(event)`: `at:id:dateKey:at` or `pre:id:dateKey:preMinutes`.
- `main.qml` creates `org.kde.notification` `Notification { componentName: "plasma_workspace"; eventId: "notification"; iconName: "preferences-system-time"; autoDelete: true }`, calls `sendEvent()`, dedupes via `firedNotifications` (reset when >40 keys), and uses `l10n.prayer(...)` + `notify.atTitle`/`notify.preTitle` templates. `lastTickMs` advances every second even when notifications are off, so enabling them never fires stale events. Notifications are not retroactive. `configReminders.qml` has a "Send test notification" button.
- `athanFor(events, nowMs, options)` returns the file to play or "". `main.qml` plays it with `AthanPlayer.qml` (Qt Multimedia, in a Loader) and shows a persistent notification with a stop action; if it cannot play, a normal notification is sent.
- `Duas.js`: `scheduleFor` picks random moments from a hash of the date, so a restart neither repeats nor skips; `due(now, previous, options)` is called on every tick.
- Config keys: `notificationsEnabled` default false, `notifyAtPrayer` true, `notifyPreMinutes` 10.

### `CityPresets.js`

- 55 offline city presets `{ id, en, ar, countryEn, countryAr, lat, lon }`, plus `find(lat, lon)` (tolerance 0.08°, ~9 km), `name(city, lang)`, `label(city, lang)`, `all()`.
- Used by `configGeneral.qml` (City combo) and `main.qml` (`matchedCity` → localized `locationName`). No `cityId` config key is stored; changing coordinates updates matching automatically. If you add cities, append to `CITIES`; order is the combo order. Countries/time zones are not auto-detected — device local time zone is used.

### `ElementRegistry.js` / `LayoutModel.js` / `Presets.js`

- **Element types (14):** `next.icon`, `next.name`, `next.time`, `countdown`, `progress`, `prayer.list`, `label`, `hijri.date`, `gregorian.date`, `location`, `custom.text`, `ornament`, `divider`, `dua`.
- Registry manifest: `{ type, component: "X.qml", labelKey, group: prayer|time|meta|visual, defaultFit, props: [{key,labelKey,type:enum|bool|text|size,default,options?,visibleWhen?}] }`. API: `list()`, `groups()`, `get(type)`, `has(type)`, `componentFor(type)` (returns `"elements/<component>"`), `defaultProps(type)`, `propsFor(type)`, `propConditionMet(condition, props)`, `hugs(item)`, `spreads(item)`.
  - `visibleWhen`: `{key, equals}` or `{key, in:[...]}`. Current uses: countdown `prefix` only for `short|long|minutes`; progress `showPercent` and `size` only for `ring`. `configLayout.qml` filters Inspector props with `Registry.propConditionMet`.
- Layout JSON (`version: 1`): `{ version: 1, surfaces: { panelHorizontal, panelVertical, full } }`; each surface `{sections:[{direction:"row"|"column"|"auto", align:"start"|"center"|"end"|"stretch", gap:"xs"|"s"|"m"|"l"|px, before?:px, items:[{type, props:{…}, fit:"keep"|"hideTight", style?:{before,after,shift,opacity,weight,color,width,align}}], band?, col?, colWidth?, colGap?, colAlign?}], spacing?:px, padding?:px}`. Sizes are names or px at 100% text size; defaults are not stored.
  - `LayoutModel`: `load(jsonString)` (invalid/empty → `defaults()`), `defaults()`, `serialize(doc)`, `normalizeDoc(raw)`, `clone()`, `applyPreset(doc, surface, name)`, `presetForSurface(doc, surface)` → preset name or `"custom"`, `makeItem(type)`. Missing/invalid surfaces fall back independently to the Next Prayer preset; malformed sections (no `items` array) are dropped; empty `sections: []` is preserved; known items get missing defaults merged; unknown item types are preserved untouched so a newer layout opened in an older build can round-trip.
  - Columns: `sections` stays a flat list. Neighbours with the same `band` number form columns by `col`; `colWidth/colGap/colAlign` sit on a column's first row. `Bands.tidy()` renumbers them and dissolves a band of one column. Builds before 0.10 show such rows below each other.
  - `style.align` places the words in the box, and the box then takes the row's free width; `style.width` fixes the box.
  - Changing the schema: increment `VERSION` only if needed, add migration/normalization in `normalizeDoc`, and update tests; don't rename existing keys/types without a migration.
- `Presets.js` builds fresh docs per call for `nextPrayer`, `minimal`, `allPrayers`, `hero`, `sideBySide` × all three surfaces. Default full layout: `next.name(xl) … next.time(l)`, long countdown, `progress(arc)`, `prayer.list(iconNameTime)`, Hijri … Gregorian. In a stretched row, text elements are placed start/center/end and share a baseline (`SectionView.placementFor`, `Registry.isText`).
  - The renderer's `"badge"` ornament uses colored `app.png` via `Image`; `"star"`, `"arch"`, `"crescent"` use mask icons (`ornament-star/arch/crescent.svg`). Default ornament variant is `"badge"`.

### `ThemePresets.js` / `ThemeTokens.qml`

- Seven offered presets, two light (`sahar`, `fajr`) and five dark (`layl`, `ufuq`, `khatt`, `zellij`, `sadu`); `nur` is `retired`: `get()` still resolves it for saved settings, `list()` omits it. All seven set `scene`, exposed as `tokens.scene` unless `themeLayout` is false or the background mode is not `theme`. `ALIASES` maps replaced ids (`rawshan` → `ufuq`); `glaze(id)` gives Zellij colors, `dawn(id)` Fajr's. Presets have `id, name, nameAr, card, gradientTop, gradientBottom, text, muted, accent, onAccent, track, ornamentColor`. Text/muted/accent vs card and onAccent vs accent are contrast-tested ≥4.5:1 — re-check when changing colors.
- `ThemeTokens` properties: `appearance`, `bundledFamily`, `bundledDisplayFamily`, `language`, `colorSource` (`system|custom`), `custom`, `preset`, `backgroundMode`, `backgroundImage`, `backgroundDim`, `scale` (0.8–1.35), `installedFamilies`, `requestedFont`, `customFontAvailable`, `fontFamily`, `displayFamily`, `textScale`, `scene`, colors (`textColor`, `mutedColor`, `accentColor`, `accentInk`, `trackColor`, `curveColor`, `highlightFill`, `borderColor`, `ornamentColor`, `cardColor`, `gradientTopColor`, `gradientBottomColor`, `scrimColor`), pixel sizes (`pxXS…pxXXL`), gaps (`gapXS…gapL`), `cardRadius`, `cardPadding`, and helpers `fontPx(size)`, `iconPx(size)`, `gap(name)`, `colorFor(emphasis)`.
- Font resolution: a non-empty installed `appearance.fontFamily` is used for all text. Otherwise `fontFamily` is Noto Naskh Arabic for `ar` (enlarged by `textScale` 1.14) and Vazirmatn for `en`; `isDisplaySize()` limits Reem Kufi to the prayer name at `l` and larger, sized by `displayPx()`.
- `app.png` badge, theme foreground/background, and `backgroundMode` handling live in `FullRepresentation` (`drawBackground = preview || tokens.custom`; system mode is transparent and relies on Plasma/Union's background; custom mode draws its own card and sets `Plasmoid.backgroundHints: NoBackground`). Background modes: `theme` (gradient), `plain` (solid card), `image` (local path/URL with scrim, `backgroundDim`). Paths without a scheme are turned into `file://` if absolute. The panel draws a card only with `panelStyle: "card"`.
- System mode uses `Kirigami.Theme`/`Kirigami.Units` and mirrors RTL via widget language, not desktop language. Never import Union or hard-code Breeze colors.

### `PreviewState.js`

- `make()` computes a real state for today at 15:20 local time in Makkah using Umm al-Qura. Used by config previews and visual harnesses. `locationName` is empty there; `LocationName.qml` falls back to localized "Makkah".

## 4. QML conventions and gotchas

- **Never start a property name with `on` + a capital** (`onAccentColor`): QML takes the binding for a signal handler and the value is never set.
- **Reserved property names:** never name a QML Item property `state` (built-in state machine) or `scale` (Item transform). Use `prayerState` and e.g. `uiScale`. Earlier code was renamed for this reason.
- **QML JS imports:** `.pragma library` files use `.import "X.js" as X`; QML files use `import "code/X.js" as X` (JS resource import) and normal QML module imports without versions.
- **Config imports:** pages in `contents/ui/config/` import shared UI components with `import ".." as Ui` and use `Ui.FontBundle`, `Ui.ThemeTokens`, `Ui.FullRepresentation`, `Ui.SurfaceView`. Do **not** write `import "../FullRepresentation.qml"` (directory imports only).
- **Relative asset URLs:** `FontBundle.qml` → `../fonts/…`; `FullRepresentation.qml` → `../icons/…`; `elements/*.qml` → `../../icons/…`.
- **Text/color binding inputs:** elements read `element.props.size/emphasis/format/...` with defaults in JS; `tokens.fontPx` falls back to `m` for unknown sizes. `Text` roots fill the Loader item size; use `Layout.fillWidth` on `ElementHost` for `align: stretch`.
- **Countdown width:** `Countdown.qml` wraps text in an Item with `implicitWidth = max(label.implicitWidth, TextMetrics(countdownSample))`, centered, so minute updates do not jitter panels. `font.features: ({"tnum": 1})` on time/countdown; supported since Qt 6.6 (Plasma 6 floor).
- **Types:** `prayer.list` uses a horizontal `RowLayout` strip or vertical `ColumnLayout` list; `orientation: "auto"` resolves by surface/`availableWidth` via ElementHost's extra bindings. RTL reverses rows through `LayoutMirroring` in `SurfaceView`; text nodes set alignment/line height based on `l10n.isRtl` (`lineHeight` 1.25 vs 1.15).
- **ElementHost Loader:** properties on the loaded item are injected with `Binding { target: loader.item; when: loader.item !== null }`; extra `surface`/`availableWidth` bindings are `when`-guarded to `element.type === "prayer.list"` so other components do not receive non-existent properties.
- **FullRepresentation status mode:** `invalid || itemCount === 0` shows `statusColumn` instead of `SurfaceView`. `status.errorTitle` + `status.<error>` or `status.emptyTitle/Body`; `QQC2.Button` appears only when `appletMode`; clicking emits `configureRequested` → `main.openConfiguration()` (`plasmoid.action("configure").trigger()`). `naturalWidth/Height` switch to status sizing, so the card is never blank.
- **Compact representation:** transparent; fallback `Text` shows `—` when invalid or the widget title when empty; `constraintWidth` comes from `compactRoot.width` so thin vertical panels trigger `hideTight`. `Plasmoid.formFactor === PlasmaCore.Types.Vertical` selects `panelVertical`.
- **Background hints:** `main.qml` sets `NoBackground` for custom theme, otherwise `StandardBackground | ConfigurableBackground`. Do not draw a card in compact mode.
- **Icon sizing:** `ThemeTokens.iconPx`: xs 16, s 20, m 28, l 36, xl 52, xxl 72 (× font scale). Prayer list cell icons are at least 18 px. The glyphs are drawn to hold at 16–18 px.

## 5. Assets, icons, fonts, licensing

- **Bundled fonts:** `ReemKufi-`, `NotoNaskhArabic-` and `Vazirmatn-Variable.ttf` with their OFL texts in `contents/fonts/`.
- **Thmanyah (ثمانية):** never bundled (licence). Since v0.6 it is not auto-selected; users pick the installed family in Appearance.
- **Mizan:** verified via AllArabicFonts' public data as **Paid** (TPTQ Arabic, Kristyan Sarkis/Maha Akl), not MIT. Do not download it from mirrors. Other AllArabicFonts free entries include Readex Pro, Amiri, Parastoo, Mada, Rubik.
- **Icons:** original solid glyphs on a 24px grid (Islamicons were used up to v0.5). Files:
  - `prayer-{fajr,sunrise,dhuhr,asr,maghrib,isha}.svg`
  - `ornament-star.svg`, `ornament-arch.svg`, `ornament-crescent.svg`
  - `app.png`: 256px app icon (crescent, arch and clock), supplied by the author; other sizes, the small version, the favicon and the tile are in `docs/icon/`. Used by `metadata.json` and the ornament `badge` variant.
  - Mask icons use `#000000`; `Kirigami.Icon { isMask: true; color: … }` tints them. The badge uses an `Image` (colored).
  - UI action icons (move, delete, add, close) stay Breeze (`go-previous-symbolic`, etc.). Do not mix Breeze into prayer glyphs.
  - There is no watermark or header badge since v0.6; the sun path is the only decoration.
- **Other notices:** Adhan.js MIT (see `THIRD_PARTY_NOTICES.md`); Reem Kufi and Vazirmatn OFL; project GPL-3.0-or-later (`LICENSE`).

## 6. Settings pages (KCM)

`config.qml` defines General, Layout, Appearance, and Athan and reminders, with sources relative to `contents/ui`. The settings window injects all `cfg_*` values as initial properties, enables Apply when one differs from the stored value, and on Apply calls the page's `saveConfig()` (if any) before writing them. A page is about 666×520 px by default. Every page wraps its texts in `tr()` and mirrors itself from `SettingsLanguage.isRtl`.

Inside an instance of a part (`NumberField { language: texts }`) the name on the right must not equal the property's name, or it binds to itself.

### General (`configGeneral.qml`)

- Languages → Location → Calculation → Display → Prayer adjustments (collapsed).
- City model is built from `CityPresets.all()` with a final `{id:"custom"}` entry. `cityIndex` finds a matching preset or returns custom; `applyCity(index)` writes lat/lon and clears `locationName` (automatic city name); Custom opens Advanced; `applyCoordinates(lat, lon)` sets coords and calls `syncCityCombo()` (needed because user selection breaks the `currentIndex` binding). `cityCombo.currentIndex: page.cityIndex` is bound initially; editing coordinates/Use Makkah calls `syncCityCombo`. The label field is optional; when empty the widget uses localized matched city or "My location".
- `adjustmentSummary` lists non-zero adjustments. Covered by `tst_general_page.qml`.

### Layout (`configLayout.qml`)

- `KCM.AbstractKCM`, so the page itself does not scroll: header (surface, undo, saved state), pinned preview, `BlockCanvas`, and the side panel (Selected / Add / Layouts). They sit side by side or stacked depending on the space.
- One way to change anything: `edit(change, key)` runs `change(surface, doc)` on a copy, records undo (`key` groups the ticks of one slider) and writes `cfg_layoutJson`. Placement logic is in `code/LayoutEdit.js`.
- `BlockCanvas`: a drag is `{type}` or `{type,row,index}`; `targetAt()` gives `{row,index}`, `{row,newRow,band?,col?}`, or `{beside,col}` for a new column. It uses MouseAreas, not `Drag`/`DropArea`. Repeaters use counts as models, so an edit never rebuilds what the pointer holds.
- `inspectorProps` only changes when the set of controls changes (`inspectorSignature`), so a slider survives its own edits.
- `savedJson` is what the widget uses; `changed` compares it with the draft. Undoing everything restores the stored text, so Apply turns off again.
- The preview takes `editor: previewEditor`, which makes its elements clickable. It always shows the user's layout; a message explains when a theme's own popup is in use.
- `tst_layout_page.qml` drags with real mouse events, left to right and right to left.

### Appearance (`configAppearance.qml`)

- Pinned preview of the user's own popup layout, or the theme's design. `saved` holds the applied values; theme cards say "In use" or "Selected".
- `ThemeSwatch.qml` draws the cards from the real scene artwork.

### Athan and reminders (`configReminders.qml`)

- Athan, dua reminders, prayer notifications. Details appear when a feature is on. "Listen" loads `AthanPlayer.qml`; its errors are shown on the page.

## 7. Config schema (`contents/config/main.xml`)

All keys are serialized into `~/.config/plasma-org.kde.plasma.desktop-appletsrc`; `plasmoid.configuration.<key>` exposes them. Existing key names are part of users' saved state.

| Group | Keys (default) |
|---|---|
| General | `languageMode` `"system"` (`system|ar|en`), `locationName` `""`, `latitude` `21.4225`, `longitude` `39.8262`, `method` `"UmmAlQura"`, `madhab` `"shafi"` (`shafi|hanafi`), `use24Hour` `false`, `digitStyle` `"auto"` (`auto|arabic|western`), `hijriOffset` `0` (−2…2), `adjFajr/adjSunrise/adjDhuhr/adjAsr/adjMaghrib/adjIsha` `0` (−30…30 in UI, engine accepts any int), `notificationsEnabled` `false`, `notifyAtPrayer` `true`, `notifyPreMinutes` `10` (0–60), `settingsLanguage` `"widget"` (`widget|ar|en`) |
| Athan, duas | `athanEnabled` `false`, `athanFile` `""`, `athanFajrFile` `""` (empty = same file), `athanVolume` `0.8`, `athanPrayers` `"fajr,dhuhr,asr,maghrib,isha"`, `athanDua` `true`, `duaEnabled` `false`, `duaPerDay` `3`, `duaFrom` `8`, `duaTo` `22` |
| Appearance | `fontFamily` `""` (empty = bundled fonts; non-empty installed family overrides all), `fontScale` `1.0`, `colorSource` `"system"`, `customTheme` `"sahar"`, `themeLayout` `true`, `backgroundMode` `"theme"`, `backgroundImage` `""`, `backgroundDim` `0.45` |
| Layout | `layoutJson` `""` (empty/invalid → default Next Prayer layout) |

Adding a config key requires updating `main.xml`, the config page `cfg_*` property, any preview context declarations (`configLayout`/`configAppearance`), and tests if relevant.

## 8. Testing

Run everything from the repo root.

| Command | Coverage |
|---|---|
| `node --test tests/*.test.mjs` (62 tests) | `hijri.test.mjs`: known dates, offset, range, invalid input. `l10n.test.mjs`: language resolution, time/digits, names/Jumu'ah/tomorrow, Arabic and English countdown grammar, status, date formatting, percent. `prayer-engine.test.mjs`: methods, exact Makkah 2026-12-23 times, boundaries, Jumu'ah, madhab/adjustments/Hijri offset, DST/date-line/polar, invalid configs. `notifications.test.mjs`: due events, thresholds, long jumps, before-midnight Fajr pre-reminder, localized text. `citypresets.test.mjs`: data validity, matching, localization. `layout.test.mjs`: registry manifests/translations/component files, presets, LayoutModel normalization/corruption/unknown preservation, conditional props, icon/licence/metadata assets, theme contrast. `editor.test.mjs`: block moves, undo, exact values, dua schedule, athan rules, settings translations. |
| `QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_engine.qml` (4) | Adhan wrapper + engine + L10n + LayoutModel inside Qt's V4 QML JS engine. |
| `... -input tests/qml/tst_layout_page.qml` (14) | The layout editor, with real mouse drags. |
| `... -input tests/qml/tst_notification.qml` (4) | `org.kde.notification` type available/configured (does not call `sendEvent()`), event keys. |
| `... -input tests/qml/tst_general_page.qml` (3) | General page city selection, custom coordinates, custom entry, adjustment summary. |

Visual harnesses (manual; launch with `/usr/lib64/qt6/bin/qml`, screenshot, read the PNG, kill qml):

- `tests/qml/VisualHarness.qml` — Arabic/Layl + English/Sahar full cards, horizontal/vertical compact panels; exercises themes.
- `tests/qml/GalleryHarness.qml` — every element type/variant in one tall Arabic card (uses a custom raw layout).
- `tests/qml/StatusHarness.qml` — invalid English/Sahar card + empty Arabic/Layl card, both with `appletMode: true` so the Open settings button is visible.

Do not add image/screenshot assertions to automated tests; read screenshots manually. `tests/qml/StatusHarness.qml` and the visual harnesses are manual smoke helpers, not part of the test-runner totals. `PreviewState.make()` depends on today's date but only requires a valid state, not fixed prayer times.

When adding an element: add `elements/X.qml`, register manifest in `ElementRegistry.js`, add label keys to both catalogues, optionally add to a preset or tests; registry test enforces existing component files, 24px-grid icon checks only apply to icons, and label keys in both languages. When adding a settings key: update the page and preview context, and add/extend a QML page test.

## 9. Recipes

**Add an element type**
1. Create `package/contents/ui/elements/Name.qml` with root properties `element`, `prayerState`, `tokens`, `l10n`; read `element.props` with defaults. Use `tokens.fontPx/fontFamily/colorFor/gap/iconPx`, respect `l10n.isRtl`, use `elide`/lineHeight for text. `prayer.list` is the only component receiving `surface`/`availableWidth` (ElementHost binding).
2. Add a manifest entry in `ElementRegistry.js` (`component: "Name.qml"`, `group`, `labelKey`, `defaultFit`, `props` with defaults and optional `visibleWhen`). `componentFor` adds the `elements/` prefix.
3. Add `"el.*"` label and all prop/option labels to **every** `L10n*.js`.
4. Add to `Presets.js` only if it belongs in a default preset; otherwise it appears automatically in the Add tab and the side panel. Update `layout.test.mjs` expectations if it asserts counts (it asserts 14 elements — update when adding).
5. Test with `GalleryHarness` or `VisualHarness`, `node --test`, QML tests, reinstall.

**Add a language**
1. Copy `code/L10nTr.js` to `L10nXx.js` and translate it. `units` and `formats` hold plurals, word order and date order; `digitSet` and `nativeDigits` are for languages with their own digits.
2. Copy `code/SettingsTr.js` to `SettingsXx.js` and translate the values. The keys stay English.
3. Register both, in `L10n.js` (`CATALOGS`) and `SettingsText.js` (`TABLES`), and add city names to `CityNames.js` where they differ from English. For a right-to-left language, also see `CityPresets.label()` and `Duas.inLanguage()`.
4. If the bundled fonts lack the script, the system's fonts are used; see `ThemeTokens.naskh` for languages that want the naskh face.
5. Run the tests, then both sweeps for the new language.

**Add or change a theme preset**
Add an object to `ThemePresets.js` (`id`, `name`, `nameAr`, all color keys) and ensure `ThemeTokens` uses it. Keep contrast injections ≥ 4.5:1; add to tests if changed. Background behavior is in `FullRepresentation.qml` (theme gradient, plain, image). Presets are offered via `ThemePresets.list()` in Appearance.

**Install a font locally / update Thmanyah**
`./scripts/install-thmanyah-font.sh [dir]` (copies user-provided files, no download) then `fc-cache`. Reopen Appearance; `installedFamilies` refreshes when the page/ widget appearance changes. Do not put font files in `package/`.

**Release a change**
Bump `KPlugin.Version` in `package/metadata.json`, update README version/what-works, run tests, `./scripts/install.sh`, `diff -qr package ~/.local/share/plasma/plasmoids/org.addaui.prayertimes` (must be empty), run `plasmawindowed` and check journal, `./scripts/package.sh`, `kbuildsycoca6 --noincremental`.

## 10. Decisions and history to preserve

- **v0.1:** local Adhan.js engine, Hijri, core layout engine + sections, 13 elements, four presets, Appearance themes, bundled IBM Plex Sans Arabic, Follow System/ar/en switch, settings pages. Root `PlasmoidItem`; pure QML/JS.
- **v0.2:** Thmanyah Sans is auto-used for Arabic only when installed locally (never bundled); native KNotifications at time + pre-reminder with test button; polar-circle resolution explicitly enabled.
- **v0.3:** Adopted **Islamicons** prayer glyphs; custom app badge; invalid/empty status cards; customizer feedback/palette keyboard/conditional Inspector props; larger full list/footer type + Arabic line height; Kirigami-timed progress animation. Header/ornament switched away from the old eight-point star because the user disliked it.
- **v0.4:** Offline 55-city preset picker, reorganized General (collapsible adjustments and notifications, advanced coords), city-aware localized location label, bottom-sheet Inspector.
- **v0.5:** App badge in the header (`ornament variant "badge"`), low-opacity `prayer-times-mihrab` background watermark, Layout overhaul: preset gallery + "Customised"/reset, no top palette, per-section Add-element sheet, section move in Inspector, shortened helper copy. Mizan verified as paid and not installed.
- **v0.6:** Reem Kufi + Vazirmatn replace IBM Plex and automatic Thmanyah; sun path progress variant (`SunArc.qml`, `SunCurve.js`); original solid glyphs replace Islamicons; new preset layouts; badge and watermark removed; Arabic short countdown uses whole words under an hour; list times omit AM/PM; popup minimum height follows its content.
- **v0.7:** Noto Naskh Arabic for Arabic text; Rawshan dark theme (lit lattice backdrop, star markers, moon phase); Nūr retired from the picker.
- **v0.8:** Ufuq, Khatt and Zellij themes with their own popups replace Rawshan; prayers can be previewed by pointing; two-line naskh strips fit thin panels.
- **v0.9:** Sahar, Fajr and Layl redrawn as scenes; block editor with side panel, exact values, undo and saved state; bilingual settings; user-chosen athan recording; dua block and reminders. Native QML was kept over a web view: QtWebEngine is a very large dependency and could not show the real renderer.
- **v0.10:** rows in columns, kept as a flat list so older builds still open the layout; text position in the box; separate panes in the settings; optional panel card that follows the time of day.
- **v0.11:** card padding (`panelPadding` at both ends of the card, `panelPaddingEdge` along its long edges, whichever way the panel runs); a dua is as wide as its text unless `width: "full"`; new Asr glyph; settings ordered by reach, rarely used adjustments folded away.
- **v0.12:** ten languages. A row that is too wide for its popup gets smaller as a whole (`SectionView.shrink`, from each host's `leastWidth`); in a side panel, texts wrap (`ElementHost.wraps`). `tests/qml/LanguageSweep.qml` and `SettingsSweep.qml` find layout faults in every language.
- **v0.13:** Sadu theme (`code/Sadu.js` holds the cloth stitch by stitch; the figures are original, so do not give them the names of traditional motifs). Drawings that fill up use `SceneBase.filled`: it starts over at once when a new wait begins and glides only when someone points at a prayer. Layl's arc is animated by its length, not its end angle, which jumps at midnight.
- The long-standing UX goals from the review: core glance (next prayer/time/countdown) stays obvious; preview uses the real renderer; settings avoid long forms; offline and private; Arabic typography (Reem Kufi and Vazirmatn) and RTL are first-class; no hard-coded Breeze colors; no Union imports.

## 11. Open work / next slices

From `docs/reviews/2026-12-23-ui-ux-review.md` (verify each before starting; none of these are implemented unless the code shows it):

2. **Robustness/typography:** full text elision/wrapping for long location/name/custom text, hero crossfade on prayer change (150–180 ms, respecting reduced motion), verify light/high-contrast/Breeze-Union themes and the real in-panel compact rendering (not yet visually verified).
3. **Optional convenience:** geolocation via GeoClue/Qt Positioning as an opt-in complement to city presets; manual/city remains primary.
4. **Power features brainstormed but not built:** Iqamah mode (per-prayer iqamah offsets), Ramadan mode (imsak/iftar, Umm al-Qura +30 Isha), monthly timetable, Qibla compass + midnight/last third elements, theme pack export/import, prayer-aware tint, conditional element visibility in layouts (Friday/Ramadan/countdown), more languages, quick actions. Islamicons already has `qibla-compass`, `midnight`, `last-third-of-the-night`, `suhur`, `iftar`, `ramadan`, `mosque`.
5. Existing unrelated widget `com.github.mazen.salatprayertime` is installed in the user's panel; leave it alone unless explicitly asked.

When a new feature or design decision lands, update `README.md` (user-facing behavior) and this file's relevant section; append dated decisions to the review/spec docs only when they stay useful. Keep `AGENTS.md` short and pointer-oriented.
