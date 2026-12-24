# AGENTS.md — Prayer Times Plasma widget

Offline prayer-times widget for **KDE Plasma 6** (`org.addaui.prayertimes`), currently **v0.13.0**, installed for the current user. It is a pure QML + JavaScript KPackage: `package/` is the installable widget, `README.md` describes user-facing behavior, and `docs/DEVELOPMENT.md` is the deep engineering guide.

## Read the right reference before changing code

- Changing the engine, Hijri data, notifications, layout model, element registry, translations, theme tokens, settings pages, build/install flow → read **[`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md)** first.
- Product intent and original decisions → [`docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md`](docs/superpowers/specs/2026-12-23-prayer-times-widget-design.md).
- UI/UX findings, priorities, and deferred work → [`docs/reviews/2026-12-23-ui-ux-review.md`](docs/reviews/2026-12-23-ui-ux-review.md).
- Sources on Adhan.js, Union, Thmanyah licence, icon alternatives → [`docs/research/2026-12-23-prayer-times-widget-research.md`](docs/research/2026-12-23-prayer-times-widget-research.md).
- Current behavior is defined by `package/` and `tests/`; the plan/design/review docs describe history and intent, not everything that is already built.

## Work in this environment

Fedora 45, KDE Plasma 6.8.4, Qt 6.12.1, Wayland. Qt tools live in `/usr/lib64/qt6/bin` and are **not on `PATH`**: `qml`, `qmltestrunner`, `qmllint`. `plasmawindowed` and `kpackagetool6` are on `PATH`; `plasmoidviewer` is not installed. This is a local git repository with no remote yet. Qt logs go to the journal unless `QT_FORCE_STDERR_LOGGING=1` is set, so an empty stderr proves nothing.

```bash
# Node unit tests (63)
node --test tests/*.test.mjs

# QML tests (76)
for t in tst_engine tst_layout_page tst_notification tst_general_page tst_scenes tst_panel_dua; do
  QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/$t.qml &
done; QT_QUICK_CONTROLS_STYLE=org.kde.desktop QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qmltestrunner -input tests/qml/tst_dropdowns.qml & wait

# Every language in every theme, layout and size, and every settings page.
# Prints text that is cut off, overlaps, leaves its card or gets too small.
for l in ar en id es fr tr fa ur hi zh; do echo $l; done | QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 \
  xargs -P 5 -I{} sh -c '/usr/lib64/qt6/bin/qml tests/qml/LanguageSweep.qml -- {}; /usr/lib64/qt6/bin/qml tests/qml/SettingsSweep.qml -- {}'

# Install / upgrade the widget for the current user
./scripts/install.sh

# Preview the applet in a window
plasmawindowed org.addaui.prayertimes

# Read QML errors (plasmawindowed prints nothing to stdout)
journalctl --user --since '30 sec ago' --no-pager | grep -iE 'plasmawindowed\[.*(qml|error|TypeError|ReferenceError|Binding loop|Unable)'

# Screenshot the active window, then open the PNG with the read tool
timeout 10 spectacle -b -n -a -o /tmp/opencode/shot.png

# `spectacle -a` captures whatever window has focus, which may be the user's.
# Prefer Item.grabToImage() from a harness when you only need the widget.

# Build a .plasmoid archive in dist/
./scripts/package.sh

# Refresh the applet list if the Add Widgets chooser looks stale
kbuildsycoca6 --noincremental
```

Settings pages are standalone QML files and can be smoke-tested directly (they deliberately contain no `i18n()` calls):

```bash
/usr/lib64/qt6/bin/qml package/contents/ui/config/configGeneral.qml
/usr/lib64/qt6/bin/qml package/contents/ui/config/configLayout.qml
/usr/lib64/qt6/bin/qml package/contents/ui/config/configAppearance.qml
/usr/lib64/qt6/bin/qml package/contents/ui/config/configReminders.qml
```

Standalone/offscreen runs may print `ComboBox: Binding loop detected for property "implicitWidth"` or `OverlaySheet: Binding loop detected` warnings. Those come from running KCM pages away from a real Plasma config dialog and have been benign; treat any `ReferenceError`, `TypeError`, or missing-property error as real.

`plasmawindowed` uses a fixed window size, so a screenshot can show blank space below the applet content. That is the harness, not the widget layout.

## Finish every change

1. Run all Node and QML tests above; every test must pass.
2. Upgrade the installed package (`./scripts/install.sh`) and run `plasmawindowed org.addaui.prayertimes`; check the journal for QML errors.
3. Look at every affected UI state in a screenshot (read the image). Engine tests do not catch layout breakage.
4. For user-facing changes: bump `KPlugin.Version` in `package/metadata.json`, update `README.md` when a feature changes, redraw its pictures if they are outdated (`docs/images/source/`), rebuild with `./scripts/package.sh`, and run `kbuildsycoca6 --noincremental`.
5. Report exactly what was verified and what was not. If a step was skipped, say so.

## Project rules

- **Offline only.** No network calls at runtime, no accounts, no APIs. Prayer times are calculated locally; location comes from the offline city presets or custom coordinates, using the device's local time zone.
- **Thmanyah is local-only and never bundled.** Its licence forbids redistributing, hosting, or making the files extractable, and a `.plasmoid` is a plain zip. It is not a default: the user can pick the locally installed family in Appearance. Never add Thmanyah files to `package/`, the repo, or `dist/`.
- **Typography:** Reem Kufi (`tokens.displayFamily`) is only for the prayer name at size `l` and up. `tokens.fontFamily` is for everything else: Noto Naskh Arabic in Arabic, Vazirmatn in English. All are bundled under the OFL.
- **Mizan is a paid font**, not MIT: TPTQ Arabic, licence Paid. Do not fetch it from unofficial mirrors. Free fonts listed by AllArabicFonts include Readex Pro, Amiri, Parastoo, Mada, and Rubik.
- **Icons:** prayer glyphs and ornaments are original solid shapes on a 24px grid, each with its own silhouette; check them at 18px. The app icon is the author's artwork (`app.png`, other sizes in `docs/icon/`); use `icon-small.svg` below 48px. UI actions use Breeze icons. The sun path (`elements/SunArc.qml`) is the popup's only decoration, except in themes with a `scene`. In a scene, never draw a pattern behind text: art and small text get separate areas (Rawshan was replaced for breaking this). Do not add badges or watermarks.
- **Do not touch the user's panel config or the older unrelated “Salaat Prayer Times” widget.** `scripts/install.sh` only installs/upgrades this package; the user adds or removes the widget.
- **Stay Plasma 6.0+ compatible.** `X-Plasma-API-Minimum-Version` is `6.0`; avoid hard dependencies on APIs newer than Qt 6.6 without a runtime guard. Never import Union; use standard Plasma/Kirigami components and semantic tokens so Union styling is inherited automatically.
- **Settings are translated.** Every text on a settings page goes through `tr("English text")` and needs an entry in every `code/Settings*.js`; a test finds missing and unused ones. No `i18n()`. Names of blocks and options come from `L10n`. Never translate a dua without a checked source: the other languages show the Arabic.
- **No athan audio in the package.** The user chose not to download or bundle recordings; the athan plays a file they pick. Qt Multimedia is optional, so load it only through `AthanPlayer.qml` in a Loader.
- **Duas are quoted exactly**, with their source, from the Quran or from hadiths in Sunni collections graded sahih or hasan. Check any new text against its source.
- **A drop-down whose choice rebuilds its own list or controls** applies it through `Qt.callLater`. Doing it during the click crashes Plasma; `tst_dropdowns.qml` covers this and only means something in the `org.kde.desktop` style.
- **Settings order:** on every page and panel, what affects the most comes first. Each setting has one home, and an option that would do nothing right now is hidden.
- **Keep edits scoped.** Preserve the user's existing settings schema keys and layout JSON compatibility; add migrations/defaults rather than renaming existing keys or element types.

## Code map (details in `docs/DEVELOPMENT.md`)

| Area | Files |
|---|---|
| Applet entry / state wiring | `package/contents/ui/main.qml`, `CompactRepresentation.qml` → `PanelStrip.qml` + `PanelArt.qml` (panel content, with or without the card), `FullRepresentation.qml` |
| Rendering pipeline | `SurfaceView.qml` (bands, columns) → `SectionStack.qml` → `SectionView.qml` → `ElementHost.qml` → `elements/*.qml` |
| Themes / fonts | `ThemeTokens.qml`, `FontBundle.qml`, `code/ThemePresets.js` |
| Sun path | `elements/SunArc.qml`, `code/SunCurve.js` |
| Themes with their own popup | `SceneBase.qml` (shared logic), `SceneSahar.qml` + `WallCanvas.qml`, `SceneFajr.qml` + `DawnCanvas.qml`, `SceneLayl.qml` + `DialCanvas.qml`, `SceneUfuq.qml` + `SkyCanvas.qml` + `code/Sky.js`, `SceneKhatt.qml`, `SceneZellij.qml` + `Rosette.qml` + `code/Khatam.js`, `SceneSadu.qml` + `WeaveCanvas.qml` + `code/Sadu.js`, `SceneRows/SceneDates/SceneText.qml`, `ThemeSwatch.qml` |
| Pure logic | `code/PrayerEngine.js`, `Hijri.js`, `HijriData.js`, `L10n*.js`, `LayoutModel.js`, `Presets.js`, `ElementRegistry.js`, `Notifications.js`, `CityPresets.js`, `PreviewState.js`, `LayoutEdit.js` (block moves, undo), `Bands.js` (rows in columns), `PanelLook.js` (panel card colors by time of day), `Duas.js`, `SettingsText.js` + `Settings*.js` (one per language), `CityNames.js` |
| Adhan wrapper | `code/Adhan.js` (generated by `scripts/vendor-adhan.mjs` from `vendor/adhan.umd.min.js`) |
| Settings pages | `ui/config/configGeneral.qml`, `configLayout.qml`, `configAppearance.qml`, `configReminders.qml`; parts: `BlockCanvas.qml`, `Pane.qml`, `Desk.qml`, `Segments.qml`, `NumberField.qml`, `SaveStatus.qml`, `SettingsLanguage.qml` |
| Schema / package | `contents/config/main.xml`, `config.qml`, `metadata.json` |
| Assets | `contents/icons/*` (original glyphs), `contents/fonts/*` (Reem Kufi, Noto Naskh Arabic, Vazirmatn + OFL texts) |
| Verification | `tests/*.test.mjs`, `tests/qml/tst_*.qml`, visual harnesses `tests/qml/{DayHarness,SceneHarness,VisualHarness,GalleryHarness,StatusHarness}.qml` |
