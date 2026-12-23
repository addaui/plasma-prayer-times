# Third-party notices

## Adhan.js 4.4.6

- Project: https://github.com/batoulapps/adhan-js
- Copyright: Batoul Apps
- License: MIT
- Use here: vendored as `vendor/adhan.umd.min.js` and wrapped for QML as
  `package/contents/ui/code/Adhan.js` by `scripts/vendor-adhan.mjs`.

## Islamicons

- Project: https://islamicons.org — https://github.com/nureddinhaji/islamicons
- Copyright (c) 2026 Nureddin Haji
- License: MIT — full text in `package/contents/icons/LICENSE-islamicons.txt`
- Files: `prayer-fajr.svg`, `prayer-sunrise.svg`, `prayer-dhuhr.svg`,
  `prayer-asr.svg`, `prayer-maghrib.svg`, `prayer-isha.svg`, `prayer-times.svg`,
  `prayer-times-mihrab.svg` (from `fajr`, `sunrise`, `dhuhr`, `asr`, `maghrib`,
  `isha`, `prayer-times`, `prayer-times-mihrab`),
  `ornament-star.svg` (from `rub-el-hizb`), `ornament-arch.svg` (from
  `mihrab`), `ornament-crescent.svg` (from `crescent`), and `app.svg`
  (a custom tile built around the `prayer-times` glyph). `currentColor` was
  replaced with `#000000` in the mask icons so Kirigami can tint them.

## IBM Plex Sans Arabic

- Project: https://github.com/IBM/plex
- Copyright © 2017 IBM Corp. (Reserved Font Name "Plex")
- License: SIL Open Font License 1.1 — full text is in
  `package/contents/fonts/OFL.txt`
- Files bundled: Regular, Medium, SemiBold, Bold (unmodified).

## Thmanyah font

Not bundled or redistributed. Users may install it themselves from
https://font.thmanyah.com/ (for example with
`scripts/install-thmanyah-font.sh`); when a locally installed `thmanyah sans`
is present, the widget uses it automatically for Arabic text. The Thmanyah
Font License permits personal and commercial use but prohibits redistributing
or making the font files available for extraction.

## KDE / Qt

This widget uses public KDE Plasma 6 / Kirigami / Qt 6 QML APIs. No KDE or
Union source code is bundled; Union is not imported or required.
