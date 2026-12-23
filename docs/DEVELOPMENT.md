# Developer guide — Prayer Times Plasma widget

Deep reference for agents working in this repository. Start with [`AGENTS.md`](../AGENTS.md) for commands, rules, and the read order. This file explains how the pieces connect, the contracts and gotchas that are not obvious from the code, and the recipes for common changes.

Last updated for **v0.5.0** (2026-12-23).

## 1. What exists

- Pure QML/JS Plasma 6 applet, package id `org.addaui.prayertimes`.
- **Offline** prayer calculation with Adhan.js 4.4.6 (vendored UMD bundle), 12 named methods, Shafi/Hanafi Asr, per-prayer minute adjustments, polar-circle fallback, Hijri date conversion, notifications, localized widget content (Arabic/English), bundled OFL font, optional locally installed Thmanyah for Arabic, data-driven customizable layouts with a preset gallery + section builder + inspector sheets, system/custom themes, offline city presets.
- No C++ plugin, no build system, no runtime dependencies besides Plasma 6 / Qt 6.
- The folder is not a git repository.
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
| `docs/reviews/icon-comparison.png` | Rendered icon comparison used to choose Islamicons. |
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
| `ui/CompactRepresentation.qml` | Panel item. Picks vertical vs horizontal surface from `plasmoid.formFactor`. Clicking toggles expanded via `toggleRequested`. Shows a fallback text if the layout is empty. Transparent background, sizes content from `SurfaceView.implicitWidth/Height + padding`. |
| `ui/FullRepresentation.qml` | Desktop/popup view and config preview. Draws custom theme background only in custom/preview mode. Detects invalid/empty states and shows `statusColumn` (icon, title, detail, optional Open settings button). `appletMode` enables the button; `configureRequested` is handled in `main.qml`. `uiScale` (not `scale`) wraps `tokens.scale`. |
| `ui/SurfaceView.qml` | Vertical stack of sections for one surface. Exposes `constraintWidth`; compact passes the panel width so `hideTight` can react to thin vertical panels. Mirrors layout in RTL via `LayoutMirroring`. |
| `ui/SectionView.qml` | Positions a `RowLayout` or `ColumnLayout` inside the full-width section according to `direction`/`align`. Resolves `"auto"`: horizontal panel → row, vertical → column, full → row when measured width ≥ ~320 px. `tight` hides `fit: "hideTight"` elements (full < 280 px, vertical panel < 68 px). |
| `ui/ElementHost.qml` | Loads `Registry.componentFor(type)` (`"elements/X.qml"`), sizes host from item implicit size, sets `Layout.fillWidth` for `align: stretch`/divider, passes context via `Binding { when: loader.item !== null }`. Also passes `surface` and `availableWidth` only to `prayer.list`. |
| `ui/ThemeTokens.qml` | Resolves semantic colors, font family, pixel sizes, gaps, padding/radius. System mode reads `Kirigami.Theme`; custom mode reads `ThemePresets.js`. Owns font resolution: explicit installed family > Arabic auto (Thmanyah if installed) > bundled family. |
| `ui/FontBundle.qml` | Loads bundled IBM Plex Sans Arabic Regular/Medium/SemiBold/Bold via `FontLoader`; exposes `.family`. |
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

### `L10n.js` + `L10nAr.js` + `L10nEn.js`

- `resolveLanguage(mode, uiLanguages)` — explicit `ar`/`en` wins; `system` matches the first supported base language; fallback English. `supported()` lists catalogs.
- `make(lang, digitStyle, use24)` returns `{ lang, isRtl, digitStyle, use24, strings, t(key), prayer(id,{isJumuah,tomorrow,withTomorrowHint}), time(ms), countdown(state,format,prefix), countdownSample(format,prefix), percent(fraction), duration(minutes,short), template(key,replacements), hijri(hijri,style), gregorian(ms,style), status(state), digits(value) }`.
- Countdown formats: `short` (`بعد ١س ٢٣د` / `in 1h 23m`), `long`, `clock`, `until`, `minutes`; `justEntered` or no remaining minutes → "Now"/"الآن". `countdownSample` gives a worst-case string for stable width via `TextMetrics`.
- Digits: `digitStyle` is `auto` (Arabic uses Arabic-Indic, English Western), `arabic`, or `western`. Arabic AM/PM stays `ص/م` even with Western digits.
- Each catalog is a module with `id`, `nativeName`, `direction`, `strings`, and `formatHM(hours, minutes, short, digits)` (plus helpers). Arabic handles singular/dual (`ساعتين`, `دقيقتين`)/3–10/11+.
- Strings include widget labels, prayer names, Hijri/Gregorian months + weekdays, methods, element/prop/option labels for the Inspector, `notify.*`, and `status.*`.
- **Adding a language:** create `L10nXx.js` implementing the same fields/functions, import it in `L10n.js`, append to `CATALOGS`, add it to `resolveLanguage` supported lookup automatically, and add tests. The language combo in `configGeneral.qml` is currently hard-coded to system/ar/en and must also be updated in `languageModel`.
- **Settings chrome is still English**; only widget content, Inspector labels, previews, notifications, and status cards use `L10n`. Config pages intentionally avoid `i18n()` so they can run standalone. `config.qml` uses `i18n()` for tab names (KCM supplies it).

### `Notifications.js`

- Pure scheduling, no KNotification dependency:
  - `dueEvents(nowMs, previousMs, state, { enabled, atTime, preMinutes })` checks five prayers today + tomorrow's Fajr. `at` fires when `previousMs < target <= nowMs`; `pre` fires when `previousMs < target - preMinutes*60000 <= nowMs` and the prayer has not started yet. No events if disabled/invalid/`previousMs >= nowMs`.
  - `eventKey(event)`: `at:id:dateKey:at` or `pre:id:dateKey:preMinutes`.
- `main.qml` creates `org.kde.notification` `Notification { componentName: "plasma_workspace"; eventId: "notification"; iconName: "preferences-system-time"; autoDelete: true }`, calls `sendEvent()`, dedupes via `firedNotifications` (reset when >40 keys), and uses `l10n.prayer(...)` + `notify.atTitle`/`notify.preTitle` templates. `lastTickMs` advances every second even when notifications are off, so enabling them never fires stale events. Notifications are not retroactive. `configGeneral.qml` has a "Send test notification" function.
- Config keys: `notificationsEnabled` default false, `notifyAtPrayer` true, `notifyPreMinutes` 10.

### `CityPresets.js`

- 55 offline city presets `{ id, en, ar, countryEn, countryAr, lat, lon }`, plus `find(lat, lon)` (tolerance 0.08°, ~9 km), `name(city, lang)`, `label(city, lang)`, `all()`.
- Used by `configGeneral.qml` (City combo) and `main.qml` (`matchedCity` → localized `locationName`). No `cityId` config key is stored; changing coordinates updates matching automatically. If you add cities, append to `CITIES`; order is the combo order. Countries/time zones are not auto-detected — device local time zone is used.

### `ElementRegistry.js` / `LayoutModel.js` / `Presets.js`

- **Element types (13):** `next.icon`, `next.name`, `next.time`, `countdown`, `progress`, `prayer.list`, `label`, `hijri.date`, `gregorian.date`, `location`, `custom.text`, `ornament`, `divider`.
- Registry manifest: `{ type, component: "X.qml", labelKey, group: prayer|time|progress|meta|visual, defaultFit, props: [{key,labelKey,type:enum|bool|text,default,options?,visibleWhen?}] }`. API: `list()`, `groups()`, `get(type)`, `has(type)`, `componentFor(type)` (returns `"elements/<component>"`), `defaultProps(type)`, `propsFor(type)`, `fitOptions()`, `propConditionMet(condition, props)`, `isPropVisible(type, key, props)`, `wantsFillWidth()` (legacy).
  - `visibleWhen`: `{key, equals}` or `{key, in:[...]}`. Current uses: countdown `prefix` only for `short|long|minutes`; progress `showPercent` and `size` only for `ring`. `configLayout.qml` filters Inspector props with `Registry.propConditionMet`.
- Layout JSON (`version: 1`): `{ version: 1, surfaces: { panelHorizontal, panelVertical, full } }`; each surface `{sections:[{direction:"row"|"column"|"auto", align:"start"|"center"|"end"|"stretch", gap:"xs"|"s"|"m"|"l", items:[{type, props:{…}, fit:"keep"|"hideTight"}]}]}`.
  - `LayoutModel`: `load(jsonString)` (invalid/empty → `defaults()`), `defaults()`, `serialize(doc)`, `normalizeDoc(raw)`, `clone()`, `applyPreset(doc, surface, name)`, `presetForSurface(doc, surface)` → preset name or `"custom"`, `makeItem(type)`. Missing/invalid surfaces fall back independently to the Next Prayer preset; malformed sections (no `items` array) are dropped; empty `sections: []` is preserved; known items get missing defaults merged; unknown item types are preserved untouched so a newer layout opened in an older build can round-trip.
  - Changing the schema: increment `VERSION` only if needed, add migration/normalization in `normalizeDoc`, and update tests; don't rename existing keys/types without a migration.
- `Presets.js` builds fresh docs per call for `nextPrayer`, `minimal`, `allPrayers`, `hero` × all three surfaces. Current defaults: panel H row `next.icon(m), next.name(m), next.time(m), countdown(s short prefix)`; panel V column `icon(s), time(xs), countdown(xs short no-prefix)`; full Next Prayer has header (`ornament badge m` + `label title m muted`), hero (`icon xl, name xl, time xl`), countdown m accent, progress line, `prayer.list` vertical size m, footer `hijri/s` + `gregorian/s`. Hero uses badge m. Keep list/footer sizes readable; avoid reverting to s/xs for full lists.
  - The renderer's `"badge"` ornament uses colored `app.svg` via `Image`; `"star"`, `"arch"`, `"crescent"` use mask icons (`ornament-star/arch/crescent.svg`). Default ornament variant is `"badge"`.

### `ThemePresets.js` / `ThemeTokens.qml`

- Four presets: `sahar`, `layl`, `nur`, `fajr` with `id, name, nameAr, card, gradientTop, gradientBottom, text, muted, accent, onAccent, track, ornamentColor`. Text/muted/accent vs card and onAccent vs accent are contrast-tested ≥4.5:1 — re-check when changing colors.
- `ThemeTokens` properties: `appearance`, `bundledFamily`, `language`, `colorSource` (`system|custom`), `custom`, `preset`, `backgroundMode`, `backgroundImage`, `backgroundDim`, `scale` (0.8–1.35), `installedFamilies`, `requestedFont`, `customFontAvailable`, `thmanyahFamily`, `thmanyahAvailable`, `automaticFontFamily`, `fontFamily`, colors (`textColor`, `mutedColor`, `accentColor`, `onAccentColor`, `trackColor`, `borderColor`, `ornamentColor`, `cardColor`, `gradientTopColor`, `gradientBottomColor`, `scrimColor`), pixel sizes (`pxXS…pxXXL`), gaps (`gapXS…gapXL`), `cardRadius`, `cardPadding`, and helpers `fontPx(size)`, `iconPx(size)`, `gap(name)`, `colorFor(emphasis)`.
- Font resolution: if `appearance.fontFamily` is a non-empty installed family (`Qt.fontFamilies()`), it is used for all text. Otherwise Arabic (`language === "ar"`) uses a locally installed family whose name lowercases to `"thmanyah sans"` when present, else `bundledFamily`; English uses `bundledFamily`. `installedFamilies` reads `appearance.fontFamily` so it recomputes when config is applied (picking up newly installed fonts).
- `app.svg` badge, theme foreground/background, and `backgroundMode` handling live in `FullRepresentation` (`drawBackground = preview || tokens.custom`; system mode is transparent and relies on Plasma/Union's background; custom mode draws its own card and sets `Plasmoid.backgroundHints: NoBackground`). Background modes: `theme` (gradient + `prayer-times-mihrab.svg` watermark at 0.055 opacity), `plain` (solid card), `image` (local path/URL with scrim, `backgroundDim`). Paths without a scheme are turned into `file://` if absolute. Panel compact never draws a card.
- System mode uses `Kirigami.Theme`/`Kirigami.Units` and mirrors RTL via widget language, not desktop language. Never import Union or hard-code Breeze colors.

### `PreviewState.js`

- `make()` computes a real state for today at 15:20 local time in Makkah using Umm al-Qura. Used by config previews and visual harnesses. `locationName` is empty there; `LocationName.qml` falls back to localized "Makkah".

## 4. QML conventions and gotchas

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
- **Icon sizing:** `ThemeTokens.iconPx`: xs 16, s 20, m 28, l 36, xl 52, xxl 72 (× font scale). Prayer list cell icons are at least 18 px. Islamicons have fine details; use text-only below that.

## 5. Assets, icons, fonts, licensing

- **Bundled font:** `contents/fonts/IBMPlexSansArabic-{Regular,Medium,SemiBold,Bold}.ttf` + `OFL.txt`, loaded by `FontBundle.qml`; family fallback `"IBM Plex Sans Arabic"`. Bundled for all installations; always available in Arabic and English.
- **Thmanyah (ثمانية):** not bundled, redistributed, or in `dist/`; licence prohibits sharing/hosting/extractable embedding and allows only compiled/obfuscated embedding. Locally installed on this PC in `~/.local/share/fonts/thmanyah/` (four WOFF2 files copied from the user's own `~/my-projects/ai-course/public/fonts`). Fontconfig/FreeType on Fedora reads WOFF2; TTF/OTF official files also work. `scripts/install-thmanyah-font.sh [dir]` copies user-provided `thmanyah*sans*.{ttf,otf,woff2}` into that folder and refreshes cache. After installing a font, reopen Appearance or reapply config; `installedFamilies` refreshes on appearance changes. `fontFamily` empty = automatic per-script choice; choosing `thmanyah sans` explicitly uses it for all text.
- **Mizan:** verified via AllArabicFonts' public data as **Paid** (TPTQ Arabic, Kristyan Sarkis/Maha Akl), not MIT. Do not download it from mirrors. Other AllArabicFonts free entries include Readex Pro, Amiri, Parastoo, Mada, Rubik.
- **Icons:** all prayer/ornament glyphs are **Islamicons** (MIT, © 2026 Nureddin Haji, <https://islamicons.org>, repo `nureddinhaji/islamicons`). Files:
  - `prayer-{fajr,sunrise,dhuhr,asr,maghrib,isha}.svg` ← same-named Islamicons files
  - `prayer-times.svg`, `prayer-times-mihrab.svg`
  - `ornament-star.svg` ← `rub-el-hizb`; `ornament-arch.svg` ← `mihrab`; `ornament-crescent.svg` ← `crescent`
  - `app.svg` — custom 64×64 navy/gold tile containing the `prayer-times` glyph; used by `metadata.json` (`KPlugin.Icon: "/icons/app.svg"`), the ornament `badge` variant, and the empty-state icon.
  - `currentColor` was replaced with `#000000` in mask icons; `Kirigami.Icon { isMask: true; color: … }` tints them. The app badge uses an `Image` (colored). `LICENSE-islamicons.txt` ships inside `icons/`; `THIRD_PARTY_NOTICES.md` records files and changes.
  - UI action icons (move, delete, add, close) stay Breeze (`go-previous-symbolic`, etc.). Do not mix Breeze into prayer glyphs.
  - Background watermark is `prayer-times-mihrab.svg` at low opacity via `Kirigami.Icon`; it is only drawn in custom `theme` background mode and non-status mode. The header uses the `badge` ornament in presets.
- **Other notices:** Adhan.js MIT (see `THIRD_PARTY_NOTICES.md`); IBM Plex OFL; project GPL-3.0-or-later (`LICENSE`).

## 6. Settings pages (KCM)

`config.qml` defines General / Layout / Appearance with sources relative to `contents/ui`: `"config/configGeneral.qml"`, etc. Each page root is `KCM.SimpleKCM` (ScrollablePage; it adopts direct-child `Kirigami.OverlaySheet`s). KConfig injects/collects declared `cfg_*` properties; changes apply only on Apply, Cancel discards. Pages use plain `QtQuick.Controls` (aliased `QQC2`) and `Kirigami`, not Plasma components. No `i18n()` in pages.

### General (`configGeneral.qml`)

- `cfg_*`: core keys plus `notificationsEnabled`, `notifyAtPrayer`, `notifyPreMinutes`. Preview-only none.
- **Layout of page:** Language → Location (City combo + helper; Advanced toggle for custom label/coords + Use Makkah) → Calculation (method, madhab) → Display (24h, digits, Hijri offset) → Prayer adjustments (collapsed CheckBox; summary; GridLayout of six spinboxes) → Notifications (master CheckBox; details and test button visible only when enabled). Keep sections collapsible/short; this was a deliberate UX overhaul from a long form.
- City model is built from `CityPresets.all()` with a final `{id:"custom"}` entry. `cityIndex` finds a matching preset or returns custom; `applyCity(index)` writes lat/lon and clears `locationName` (automatic city name); Custom opens Advanced; `applyCoordinates(lat, lon)` sets coords and calls `syncCityCombo()` (needed because user selection breaks the `currentIndex` binding). `cityCombo.currentIndex: page.cityIndex` is bound initially; editing coordinates/Use Makkah calls `syncCityCombo`. The label field is optional; when empty the widget uses localized matched city or "My location".
- `adjustmentSummary` lists non-zero adjustments; `signed()` formats +/−. `sendTestNotification()` builds a localized `Notification` via `testNotificationComponent` and calls `sendEvent()`.
- Covered by `tests/qml/tst_general_page.qml` (city lookup/selection, custom coords, summary).

### Layout (`configLayout.qml`)

- Properties: `cfg_layoutJson` + read-only preview context (`cfg_languageMode`, `cfg_use24Hour`, `cfg_digitStyle`, font/theme/background keys) supplied by KCM. Local state: `draftLayout`, `currentSurface` (`panelHorizontal` default), `previewLanguageMode` (`auto|ar|en`), `previewWidth` (default 320/84/360), `activeSection`, `pendingSection`, `selectedSection`, `selectedIndex`, `internalChange`. `pendingSection` is the target of the Add-element sheet.
- Draft sync: `mutateDraft(fn)` clones `draftLayout` JSON, runs `fn(doc)`, reassigns `draftLayout`, `commitDraft()` writes `cfg_layoutJson` under `internalChange` guard and calls `reconcileSelection()`. External `cfg_layoutJson` changes (KCM reset/external) reload `draftLayout` if it differs from serialized draft. `clearSelection()` also closes `inspectorSheet`; `selectItem(i,j)` sets selection and opens the inspector sheet.
- `inspectorProps` is built from the selected element's manifest, filtering out props whose `visibleWhen` fails for current props. The Inspector sheet content is created from `inspectorProps`; controls are enum → ComboBox (`optionsModel(prop)` localizes labels), bool → CheckBox, text → TextField (commits on `editingFinished`). Sheet includes Fit combo and, when >1 section, a Section combo calling `moveItemToSection(from, itemIndex, to)` (appends to target, updates selection).
- **Page structure (v0.5.0):** surface buttons → preview controls (preview language, width slider) → live `FullRepresentation` preview or panel frame with `SurfaceView` → **Start from a preset** gallery (four `QQC2.Button`s from `Presets.list()`, checked via `currentPresetName`, tooltip `presetHint`, "Customised" badge + "Reset to Next Prayer" button when custom; clicking a preset calls `applyPreset`) → **Structure** header (`Add section`) → section cards → OverlaySheets (add element, inspector). The old persistent palette and top preset ComboBox were removed in v0.5.0; do not re-add them without a UX reason.
- Section card: `DropArea` highlights on drag (`dropArea.containsDrag`), sets `activeSection` on enter, calls `handleDrop(sectionIndex, drop.text)`. Chips: drag mime `"text/plain"` = `"move:<fromSection>:<fromIndex>"`; `handleDrop` still accepts `"add:<type>"` for compatibility/tests (UI no longer emits it). Chip arrows call `moveItem(from,index,delta)`; × calls `removeItem`; click calls `selectItem`. Per-section **Add element** calls `openAddSheet(index)` → `addElementSheet` OverlaySheet lists elements by `Registry.groups()`/`elementsForGroup`, buttons call `addElementToSection(type, pendingSection)` then close. Add element target is per-section; `activeSection` is kept for compatibility/functions but no longer shown in the UI.
- Section controls: direction/align/gap Flow combos call `setSectionProp`; up/down/delete call `moveSection` (delta −1/+1), `deleteSection`. Empty `sections` is allowed; `Add section` pushes `{direction:"row",align:"center",gap:"s",items:[]}`. `page.currentSections.length === 0` shows an empty message.
- Functions used by tests and UI: `indexForValue`, `loadDraft`, `commitDraft`, `reconcileSelection`, `clearSelection`, `selectItem`, `setSurface`, `mutateDraft`, `applyPreset`, `addSection`, `moveSection`, `deleteSection`, `setSectionProp`, `elementsForGroup`, `elementLabel`, `optionsModel`, `addElementToSection`, `addElement`, `handleDrop`, `removeItem`, `moveItem`, `moveItemToSection`, `setItemProp`, `setItemFit`, `presetTitle`, `presetHint`, `resetPreset`, `openAddSheet`, `sectionChoices`.
- `tests/qml/tst_layout_page.qml` covers add/move/drop/preset/surface switching/Inspector mutations/remove/keyboard move/preview language/corrupt JSON/move-via-inspector. OverlaySheets are opened in offscreen tests and produce benign binding-loop warnings.
- Previews use `PreviewState.make()`, `page.l10n` (preview language), `previewTokens` (`Ui.ThemeTokens` with previewAppearance and preview language). Changing `previewLanguageMode` must never mutate `cfg_layoutJson`.

### Appearance (`configAppearance.qml`)

- `cfg_fontFamily`, `cfg_fontScale`, `cfg_colorSource` (`system|custom`), `cfg_customTheme`, `cfg_backgroundMode` (`theme|plain|image`), `cfg_backgroundImage`, `cfg_backgroundDim`; preview context keys `cfg_languageMode`, `cfg_use24Hour`, `cfg_digitStyle`.
- Top live preview uses the default full Next Prayer layout with `preview: true`, `previewTokens` (draft appearance), `previewL10n`. Font model: bundled option + `Qt.fontFamilies()` sorted, cached at page creation (`refreshFonts()` on completed) — reopen page after installing fonts. `chosenFontMissing` warning if a non-empty custom family is not installed. Dynamic hint text explains Thmanyah auto-use or custom override. Theme cards from `ThemePresets.list()`; clicking sets `colorSource = "custom"` + theme id. Background image uses `QtQuick.Dialogs.FileDialog` and selectedFile URL; the image field accepts a path or URL.
- `FontBundle` and `ThemeTokens` are instantiated as `Ui.FontBundle`/`Ui.ThemeTokens` inside the page; previews need `language: previewLanguage` so Arabic Thmanyah auto-selection works in the preview.

## 7. Config schema (`contents/config/main.xml`)

All keys are serialized into `~/.config/plasma-org.kde.plasma.desktop-appletsrc`; `plasmoid.configuration.<key>` exposes them. Existing key names are part of users' saved state.

| Group | Keys (default) |
|---|---|
| General | `languageMode` `"system"` (`system|ar|en`), `locationName` `""`, `latitude` `21.4225`, `longitude` `39.8262`, `method` `"UmmAlQura"`, `madhab` `"shafi"` (`shafi|hanafi`), `use24Hour` `false`, `digitStyle` `"auto"` (`auto|arabic|western`), `hijriOffset` `0` (−2…2), `adjFajr/adjSunrise/adjDhuhr/adjAsr/adjMaghrib/adjIsha` `0` (−30…30 in UI, engine accepts any int), `notificationsEnabled` `false`, `notifyAtPrayer` `true`, `notifyPreMinutes` `10` (0–60) |
| Appearance | `fontFamily` `""` (empty = auto: Arabic uses Thmanyah if installed else bundled; English bundled; non-empty installed family overrides all), `fontScale` `1.0`, `colorSource` `"system"`, `customTheme` `"sahar"`, `backgroundMode` `"theme"`, `backgroundImage` `""`, `backgroundDim` `0.45` |
| Layout | `layoutJson` `""` (empty/invalid → default Next Prayer layout) |

Adding a config key requires updating `main.xml`, the config page `cfg_*` property, any preview context declarations (`configLayout`/`configAppearance`), and tests if relevant.

## 8. Testing

Run everything from the repo root.

| Command | Coverage |
|---|---|
| `node --test tests/*.test.mjs` (38 tests) | `hijri.test.mjs`: known dates, offset, range, invalid input. `l10n.test.mjs`: language resolution, time/digits, names/Jumu'ah/tomorrow, Arabic and English countdown grammar, status, date formatting, percent. `prayer-engine.test.mjs`: methods, exact Makkah 2026-12-23 times, boundaries, Jumu'ah, madhab/adjustments/Hijri offset, DST/date-line/polar, invalid configs. `notifications.test.mjs`: due events, thresholds, long jumps, before-midnight Fajr pre-reminder, localized text. `citypresets.test.mjs`: data validity, matching, localization. `layout.test.mjs`: registry manifests/translations/component files, presets, LayoutModel normalization/corruption/unknown preservation, conditional props, icon/licence/metadata assets, theme contrast. |
| `QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_engine.qml` (4) | Adhan wrapper + engine + L10n + LayoutModel inside Qt's V4 QML JS engine. |
| `... -input tests/qml/tst_layout_page.qml` (10) | Customizer logic (add/drop/move/preset/inspector/remove/surface switching/preview language/external reload/move-via-inspector). |
| `... -input tests/qml/tst_notification.qml` (4) | `org.kde.notification` type available/configured (does not call `sendEvent()`), event keys. |
| `... -input tests/qml/tst_general_page.qml` (3) | General page city selection, custom coordinates, custom entry, adjustment summary. |

Visual harnesses (manual; launch with `/usr/lib64/qt6/bin/qml`, screenshot, read the PNG, kill qml):

- `tests/qml/VisualHarness.qml` — Arabic/Layl + English/Sahar full cards, horizontal/vertical compact panels; exercises Thmanyah auto-selection and themes.
- `tests/qml/GalleryHarness.qml` — every element type/variant in one tall Arabic card (uses a custom raw layout).
- `tests/qml/StatusHarness.qml` — invalid English/Sahar card + empty Arabic/Layl card, both with `appletMode: true` so the Open settings button is visible.

Do not add image/screenshot assertions to automated tests; read screenshots manually. `tests/qml/StatusHarness.qml` and the visual harnesses are manual smoke helpers, not part of the test-runner totals. `PreviewState.make()` depends on today's date but only requires a valid state, not fixed prayer times.

When adding an element: add `elements/X.qml`, register manifest in `ElementRegistry.js`, add label keys to both catalogues, optionally add to a preset or tests; registry test enforces existing component files, 24px-grid icon checks only apply to icons, and label keys in both languages. When adding a settings key: update the page and preview context, and add/extend a QML page test.

## 9. Recipes

**Add an element type**
1. Create `package/contents/ui/elements/Name.qml` with root properties `element`, `prayerState`, `tokens`, `l10n`; read `element.props` with defaults. Use `tokens.fontPx/fontFamily/colorFor/gap/iconPx`, respect `l10n.isRtl`, use `elide`/lineHeight for text. `prayer.list` is the only component receiving `surface`/`availableWidth` (ElementHost binding).
2. Add a manifest entry in `ElementRegistry.js` (`component: "Name.qml"`, `group`, `labelKey`, `defaultFit`, `props` with defaults and optional `visibleWhen`). `componentFor` adds the `elements/` prefix.
3. Add `"el.*"` label and all prop/option labels to **both** `L10nEn.js` and `L10nAr.js`.
4. Add to `Presets.js` only if it belongs in a default preset; otherwise it appears automatically in every section's Add-element sheet and the Inspector. Update `layout.test.mjs` expectations if it asserts counts (it asserts 13 elements — update when adding).
5. Test with `GalleryHarness` or `VisualHarness`, `node --test`, QML tests, reinstall.

**Add a language**
1. Copy `L10nEn.js` → `L10nXx.js`, translate `strings` (including notification/status/settings labels used by the widget) and implement `formatHM`.
2. Import/register in `L10n.js` (`CATALOGS`), add tests in `l10n.test.mjs`; update `configGeneral.qml`'s `languageModel` if the switcher should offer it (currently system/ar/en).
3. Verify RTL/LTR, numerals, prayer names, date names, countdown grammar, font coverage (bundled IBM Plex Sans Arabic has Arabic + Latin; Thmanyah is auto only for language `ar`). Settings chrome remains English until localized separately.

**Add or change a theme preset**
Add an object to `ThemePresets.js` (`id`, `name`, `nameAr`, all color keys) and ensure `ThemeTokens` uses it. Keep contrast injections ≥ 4.5:1; add to tests if changed. Background behavior is in `FullRepresentation.qml` (theme gradient + mihrab watermark, plain, image). Presets are offered via `ThemePresets.list()` in Appearance.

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
- The long-standing UX goals from the review: core glance (next prayer/time/countdown) stays obvious; preview uses the real renderer; settings avoid long forms; offline and private; Arabic typography (Thmanyah when installed, IBM Plex fallback) and RTL are first-class; no hard-coded Breeze colors; no Union imports.

## 11. Open work / next slices

From `docs/reviews/2026-12-23-ui-ux-review.md` (verify each before starting; none of these are implemented unless the code shows it):

1. **Localize settings chrome** (Ar/En through `L10n`, including config page headings/labels/helper text; keep standalone testability or adapt tests). This is the main remaining settings item; don't reintroduce mixed-language controls.
2. **Robustness/typography:** full text elision/wrapping for long location/name/custom text, hero crossfade on prayer change (150–180 ms, respecting reduced motion), verify light/high-contrast/Breeze-Union themes and the real in-panel compact rendering (not yet visually verified).
3. **Optional convenience:** geolocation via GeoClue/Qt Positioning as an opt-in complement to city presets; manual/city remains primary.
4. **Power features brainstormed but not built:** Iqamah mode (per-prayer iqamah offsets), Ramadan mode (imsak/iftar, Umm al-Qura +30 Isha), monthly timetable, Qibla compass + midnight/last third elements, adhan audio (user-supplied file), theme pack export/import, prayer-aware tint, conditional element visibility in layouts (Friday/Ramadan/countdown), more languages, quick actions. Islamicons already has `qibla-compass`, `midnight`, `last-third-of-the-night`, `suhur`, `iftar`, `ramadan`, `mosque`.
5. Existing unrelated widget `com.github.mazen.salatprayertime` is installed in the user's panel; leave it alone unless explicitly asked.

When a new feature or design decision lands, update `README.md` (user-facing behavior) and this file's relevant section; append dated decisions to the review/spec docs only when they stay useful. Keep `AGENTS.md` short and pointer-oriented.
