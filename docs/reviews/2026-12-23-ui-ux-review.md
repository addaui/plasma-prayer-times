# Prayer Times — UI/UX review, icon research, and next ideas

Date: 2026-12-23
Applies to: v0.2.0 (installed test build)
Skills used: `emil-design-eng` (craft review), `ux-heuristics` (usability audit), `frontend-design` (visual direction)

Reviewed from: the live applet in system/English and Arabic + Layl custom theme, compact panel previews, the Layout / General / Appearance settings pages, and a rendered icon comparison at 44 px and 20 px. Not yet reviewed on: a real panel (compact in-place), system light/high-contrast themes, Breeze (Union).

**Implementation status after this review (v0.5.0):** the Islamicons swap, custom applet icon, Rub el Hizb ornament, invalid/empty states, drop-target feedback, active-section badge, keyboard-focusable palette, conditional inspector props, larger list/footer type with Arabic leading, Kirigami-timed progress animation, offline city presets + reorganized General page, and the Layout overhaul (preset gallery, per-section Add element chooser, bottom-sheet inspector with move-to-section) are implemented. The popup header now uses the app badge and the background uses the mihrab line-art instead of the eight-point star. Still open from this review: localized settings chrome, full text elision, hero crossfade, Union/light-panel visual verification, and (optional) live geolocation.

## 1. Icon research and recommendation

### What is wrong with the current icons

- The six prayer glyphs are hand-drawn ad hoc, so they do not share a system. Dhuhr, Asr, Maghrib and Fajr are all variations of "sun with rays/horizon" and read similarly at 20 px.
- **Asr** is the worst offender: the circle plus one diagonal line reads as a brush, lollipop or balloon animal rather than afternoon sun.
- **Fajr** and **Sunrise** both read as "sunrise"; the tiny star/dot differentiator disappears at list sizes.
- The title ornament (square + rotated square + ticks + circle) reads as a **gear/settings cog**, not an Islamic geometric motif.
- The widget icon in Add Widgets / the window title is the generic Breeze clock. Nothing about the icon says "prayer times".
- UI action icons in settings already use Breeze, which is right. Prayer-specific glyphs should not pretend to be Breeze icons.

### Comparison rendered at 44 px and 20 px

![Icon comparison](icon-comparison.png)

Rows: current hand-drawn glyphs; Islamicons; Tabler (generic); Phosphor (generic + mosque).

### Options

| Approach | What it gives | Trade-offs | Verdict |
|---|---|---|---|
| **Islamicons (MIT)** — purpose-built Islamic icon family on a 24×24 grid, 2 px stroke | Dedicated `fajr`, `sunrise`, `dhuhr`, `asr`, `maghrib`, `isha`; one coherent dotted **sun-path arc** with the sun at a different point in each glyph. Also `prayer-times`, `prayer-times-mihrab`, `rub-el-hizb`, `mosque`, `qibla-compass`, `midnight`, `last-third-of-the-night`, `suhur`, `iftar`. | Outline-only, one weight; small dotted arc needs ≥20 px to stay clear; requires MIT attribution. | **Recommended** for all prayer/ritual glyphs. |
| **Tabler Icons (MIT)** — generic solar/lunar icons | `sun-low`, `sunrise`, `sunset`, `sun-high`, `moon-stars`, `building-mosque`; thousands of UI icons. | No distinct six-prayer semantics: Fajr/Sunrise/Asr have to be forced onto generic sun positions; `sun` was not available in the current outline set; would still need custom variants. | Use only if a larger UI icon system is needed; not for prayer glyphs. |
| **Phosphor Icons (MIT)** — generic + mosque | `sun-horizon`, `sun-dim`, `sun`, `moon-stars`, `mosque`; multiple weights and fill styles. | Same problem: `sun-horizon` is both Fajr and Sunrise; Asr has no natural glyph; visual language is softer/more rounded than the current UI. | Not for prayer glyphs; `mosque` is a nice fallback app icon. |
| **Custom solar-arc set** | Maximum brand fit with the proposed sun-arc hero; full control of weight/fill. | Time-consuming; the current hand-drawn set shows how easy it is to drift; needs a real icon grid and pixel review at 16/20/24/44 px. | Only if we want a proprietary mark; use Islamicons as the baseline first. |
| **No icons / typographic rail** | Quietest minimal panel; prayer names + times only. | Slower to scan; removes personality. | Keep as a preset (already possible), not the default. |

### Recommended icon system

1. Replace the six `prayer-*.svg` with the corresponding **Islamicons** files (MIT, © 2026 Nureddin Haji, <https://islamicons.org>). They are `currentColor` SVGs; for mask rendering replace `currentColor` with `#000` or load via a mask.
2. Use **Breeze** for every UI action (move, delete, add, close, settings) — already the case.
3. Replace the gear-like title ornament with Islamicons **`rub-el-hizb`** (or `prayer-times-mihrab` for a more literal header mark).
4. Build a proper **applet icon** (e.g., rounded tile with the `prayer-times` mihrab+clock glyph, in the current accent on a card/sand background) and reference it from `metadata.json` instead of `preferences-system-time`.
5. Use one accent-colored glyph for the next prayer and neutral text/muted glyphs elsewhere; do not add a second fill style yet. In lists keep glyphs ≥ 20 px; below that, use text-only content.
6. Add attribution to `THIRD_PARTY_NOTICES.md` and the README.

Sources: [Islamicons](https://islamicons.org/en) / [GitHub](https://github.com/nureddinhaji/islamicons) / [MIT licence](https://github.com/nureddinhaji/islamicons/blob/main/LICENSE); [Tabler Icons](https://github.com/tabler/tabler-icons) (MIT); [Phosphor](https://github.com/phosphor-icons/core) (MIT); [Lucide](https://lucide.dev/license) (ISC).

## 2. UX heuristic audit

**Current heuristic score: 7 / 10.** The core read-the-next-prayer task is clear and attractive; the score is held back by setup and customization friction, missing state/error feedback, and icon clarity. Not a formal user test.

### What already works well

- Within ten seconds you can tell what the widget is and what comes next: icon + prayer name + clock time + countdown + progress + list.
- RTL mirroring is correct in practice (Arabic hero icon/name/time order, list names/times, settings preview).
- Custom theme contrast is above 4.5:1 for text, muted, and accent tokens in all four presets.
- The customizer preview uses the same renderer as the applet, so "what you see" is honest.
- Draft/Apply/Cancel, presets, Reset-to-preset, and JSON round-tripping are solid.
- Keyboard-friendly chip arrows and click-to-add exist, so the builder is not drag-only.
- System-follow mode uses semantic Kirigami tokens; no hard-coded Breeze colors.

### Issues by severity

| # | Severity | Heuristic | Finding | Fix to reach 10/10 |
|---|---|---|---|---|
| 1 | **Major (3)** | Error prevention / match real world | Setting the location means knowing and typing latitude/longitude. "Location name" only changes the label. Default is Makkah with no first-run prompt, so a user elsewhere can silently get wrong times. | Add a searchable city picker (name → coordinates + timezone) and an optional "Use my location" (GeoClue/Qt Positioning) button. Keep manual lat/lon under "Advanced". Show a first-run "Set your location" prompt until the user confirms it. |
| 2 | **Major (3)** | Visibility of system status / error recovery | When adjustments make the timetable invalid, the widget shows dashes / an empty list and no explanation. Removing every section leaves a blank applet with no path forward. | Inline status card in full view: what failed and which setting to change ("Dhuhr overlaps Asr — reduce the Dhuhr adjustment"), with a button that opens settings. Compact tooltip gets the same short message. Empty layout gets a placeholder with an "Open layout settings" action (or falls back to the default layout with a hint). |
| 3 | **Major (3)** | Visibility of system status / recognition | In the Layout tab, an "active section" is required for click-to-add, but it is only visible as a subtle border, and two concepts (active vs selected) compete. DropArea gives no hover/drop-target feedback. | Highlight the drop target while dragging (`containsDrag`): tinted section, accent border, "Drop here" placeholder/insertion line. Make palette clicks target the currently selected section or show an explicit "Add to: Section 1" target. Remove the hidden active-section state. |
| 4 | **Major (3)** | Consistency & standards | Settings chrome stays English while the Layout preview renders Arabic; one screen mixes "Direction/Alignment/Gap" with "اتجاه/محاذاة/المسافة". | Run settings chrome through the same `L10n` catalogs as the widget (so Arabic choice localizes settings too), or offer a separate "Settings language: Follow desktop" option. Keep one sentence in one language. |
| 5 | Minor (2) | Recognition / affordance | The Inspector sits below all sections in the scroll area. Selecting a chip near the top means scrolling down to edit, then back up to see the result. | Two-pane Layout tab on wide windows: builder + sections on the left, live preview + inspector sticky on the right; narrow windows collapse it back to one column. |
| 6 | Minor (2) | Aesthetic & minimalist design | Some manifest props do nothing for some variants: Progress shows "Size" for a line (size only used by ring); Countdown shows "Include 'بعد'" for clock/until; Prayer list shows options that make no difference in some content modes. | Add `visibleWhen` to prop manifests and hide irrelevant controls in the Inspector. |
| 7 | Minor (2) | Accessibility | Palette tokens are `Rectangle` + `MouseArea`; they cannot receive keyboard focus or be activated with Enter/Space. Icon-only section buttons rely on hover tooltips and lack explicit accessible names. | Use `QQC2.Button`/`AbstractButton` for palette tokens with focus ring, tooltip "Click to add, or drag onto a section", and Enter/Space handling. Set `Accessible.name` on all icon-only buttons. |
| 8 | Minor (2) | Aesthetic & minimalist design / legibility | At default sizes, English prayer-list text is 14 px and footer 12 px; Arabic lists use the font's default tight leading; long location/custom text can overflow because labels are `NoWrap` with no elision. | Default list size `m` (~16–17 px), footer `s` (~13–14 px), Arabic list `lineHeight` ~1.25–1.35, single-line labels elided with `Layout.minimumWidth: 0`, Custom text wraps. |
| 9 | Minor (2) | Match real world / accessibility | A bare thin line with no caption does not say what it measures ("progress to what?"). Ring shows percent only behind an option. | Add an accessible description ("Time between Asr and Maghrib") and optional small endpoint labels; keep the line directly under the hero so proximity explains it. |
| 10 | Minor (2) | Visibility of system status | The hero text switches abruptly at prayer time; progress line animates but ring does not; hard-coded 240 ms ignores the desktop animation-speed preference. | Crossfade hero (name/time/countdown) 150–180 ms only on prayer change; use `Kirigami.Units.longDuration` / `shortDuration` so "Instant" animations are respected; no continuous decoration. |
| 11 | Minor (2) | Consistency | The Preset combobox includes "Custom" as a selectable option, but choosing it does nothing. | Show "Customised" as a static status/badge (or disabled item); keep the dropdown to real presets. Add an explicit "Reset to <preset>" button. |
| 12 | Cosmetic (1) | Aesthetic & minimalist design | The default full preset puts "Prayer Times" at the same visual weight as the prayer name/time, creating two headlines; helper copy in Layout/Appearance is long and truncated at small widths. | Make the header line quiet (ornament + label at `s`/muted) or drop it from the default full preset. Shorten hints ("Drag chips or use arrows"), move explanations to tooltips/expandable help. |

### Craft table (Before → After)

| Before | After | Why |
|---|---|---|
| Invalid state: dashes / empty list, no explanation | Full-view status card with cause + "Open settings"; compact tooltip repeats it | Visibility of system status; errors must explain and offer a fix |
| Empty layout: blank applet surface | "No elements yet — Open layout settings" placeholder, or default fallback | Never leave a dead end |
| Location: "Location name" label + two lat/lon text fields; default Makkah without a cue | City search with coordinates/timezone; optional "Use my location"; manual lat/lon under Advanced; first-run location prompt | Match the user's mental model; prevent silently wrong times |
| Section shows only an active border; DropArea has no visual state | On drag: accent border + tinted surface + insert line/"Drop here" | Users need to see where a drop will land before releasing |
| Palette click adds to invisible "active section" | Add to the selected section, or show explicit "Add to: Section 1" next to the palette | Remove hidden modes; recognition over recall |
| Palette token = `Rectangle` + `MouseArea` | `QQC2.Button` token with `Accessible.name`, focus ring, Enter/Space | Keyboard users can add elements without dragging |
| Inspector at the bottom of a long scroll | Sticky inspector beside the builder on wide windows; bottom sheet on narrow ones | Keep edit + result in view; reduce scroll ping-pong |
| Countdown shows "Include 'in'" for clock/until; Progress shows "Size" for line | `visibleWhen` in manifests hides props with no effect for the current variant | Every visible control should change something |
| `preferences-system-time` applet icon; gear-like title ornament; Asr glyph reads as a brush | Islamicons MIT six-glyph sun-path set; `rub-el-hizb` header mark; custom `prayer-times` applet icon | One coherent metaphor; recognizable at 20 px; distinct identity |
| Prayer list 14 px, footer 12 px, Arabic default leading, no elision | List `m` (~16–17 px), footer `s` (~13–14 px), `lineHeight` 1.25–1.35 for Arabic lists, `elide` + `Layout.minimumWidth: 0` | Readability and robustness with long names |
| `NumberAnimation { duration: 240 }`; abrupt hero swap; no hover/press feedback on tokens/chips | `Kirigami.Units.longDuration`; 150–180 ms hero crossfade only on change; `scale: 0.97` press with 100–160 ms `OutCubic`; hover tint on pointer devices | Motion respects the desktop setting and confirms interaction |
| Preset dropdown has a no-op "Custom" entry | "Customised" badge + "Reset to <preset>" button; dropdown lists real presets only | Controls must do what their label promises |
| Header: ornament + "Prayer Times" at `l` primary | Header at `s`/`m` muted, or omitted from the default full preset | One focal point: the next prayer |

## 3. More ideas

### High value, low risk

1. **Sun-arc hero** — replace or supplement the progress line with a semicircular day arc (Fajr → Isha) and a dot for "now". The Islamicons set already establishes this motif; the arc makes progress self-explanatory and would be a distinctive signature.
2. **Quiet state choreography** — on prayer change, crossfade name/time/countdown (150–180 ms) and show the 60-second "دخل وقت العصر" pill; no animation when the user has disabled animations.
3. **Copy / quick actions** — click the next-prayer time to copy it; context-menu items for "Tomorrow's Fajr" and "Open prayer settings".
4. **Finished presets** — refine the four presets around the new hierarchy: "Minimal" (icon + time), "Next" (icon + name + time + countdown + progress), "Timetable" (list-first), "Hero" (arc/ring + full list). Make them genuinely different, not just different item counts.

### Everyday usefulness

5. **Iqamah mode** — per-prayer iqamah offsets (e.g., Fajr +20, Dhuhr +10), show "الإقامة ٤:٠٠" and optionally count down to iqamah after the adhan; a natural next step after minute adjustments and notifications.
6. **Ramadan mode** — automatic imsak/iftar countdown and an iftar prompt during Ramadan; apply the +30 min Isha adjustment for Umm al-Qura; reuse `suhur` / `iftar` / `ramadan` icons. Can be an optional theme/element group rather than always-on.
7. **Monthly timetable** — a "Month" view inside the full representation: scrollable days with today highlighted, Jumu'ah on Fridays, Hijri dates; tap a day for its six times. No network needed.
8. **Qibla & night worship** — Qibla compass bearing as a custom element, plus midnight / last third of the night (Adhan.js provides both). Icons exist in Islamicons.
9. **Adhan audio** — user-supplied audio file per prayer with volume and a stop control; respect Do Not Disturb; keep silent notifications and sound as separate switches.
10. **Current-prayer context** — optional elements for "current prayer" and "elapsed since prayer entered"; also a "since/until" range caption on progress.

### Platform & reach

11. **Localized settings + more languages** — French, Turkish, Urdu, Indonesian, Bengali are mostly catalog work once settings chrome is localized; Urdu and Arabic both exercise RTL.
12. **Theme packs & adaptive tint** — export/import custom themes; optional prayer-aware tint on custom themes (cool dawn at Fajr, bright at Dhuhr, warm at Maghrib, deep navy at Isha) with contrast-checked variants; light/dark pairs for each preset.
13. **Conditional visibility in the manifest** — "show only on Friday", "only in Ramadan", "only after Isha", "only when countdown is under X minutes"; lets the future elements above be dropped into any layout without special cases.
14. **Surprise-free onboarding** — on first add, if no location is saved, open the widget with the location section visible/highlighted or show a short "Set your location" action in the full view; once set, the widget is immediately trustworthy.

### Deliberately not suggested

- 3D/glassy shaders, animated backgrounds, or particles: off-brand for a quiet daily utility, costly on the desktop, and hard to make accessible.
- Prayer tracker / streak gamification: changes the product's purpose; keep the widget calm and informational.
- Shipping Thmanyah or any third-party font in the package: licence and trust risk; the current auto-detect approach is the right shape.

## Bottom line

- **Icons:** adopt **Islamicons** (MIT) for the six prayer glyphs, `rub-el-hizb` for the ornament, and a `prayer-times`-based applet icon. It is the only inspected option with a complete, coherent six-prayer system; generic sets do not have Fajr/Asr semantics and would need custom glyphs anyway.
- **Review:** the overall visual direction holds up; fix **location setup, error/empty states, and customizer feedback** before adding more surface area. Those three are the main reasons the build is at 7/10 rather than 9–10/10.
- **First implementation slice:** Islamicons swap + app icon/ornament; invalid/empty states; drop-target/active-section clarity; palette keyboard access; inspector sticky layout; conditional inspector props; list/footer type scale and elision.
