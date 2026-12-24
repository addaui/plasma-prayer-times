# Prayer Times

Offline prayer times for KDE Plasma 6, in ten languages. It shows the next prayer in the panel and the whole day in a popup, and you can rearrange both. Current version: **0.12.1**.

## What it does

- **Works offline.** Times are calculated on your computer with [Adhan.js](https://github.com/batoulapps/adhan-js): 12 calculation methods, Shafi'i or Hanafi Asr, and a correction in minutes for each prayer. Choose one of 55 cities or enter coordinates. Nothing is sent anywhere.
- **Six themes** besides your system's colors. Each has its own popup:
  - **Sahar** (light): a clay wall whose triangular openings light up as the prayers pass.
  - **Fajr** (light): drifting dawn colors, different for every prayer.
  - **Layl** (dark): a 24-hour dial under the stars.
  - **Ufuq** (dark): a landscape that follows the real time, with the moon in its Hijri phase and lanterns in Ramadan.
  - **Khatt** (dark): the prayer's name in large Kufic letters that fill as the wait passes.
  - **Zellij** (dark): a tile for each prayer, with a rosette that fills petal by petal.
- **In the panel**, the text can stand directly on the panel or on a rounded card in the theme's colors. The card follows the time of day, and its padding is adjustable.
- **Layout editor.** Drag blocks into rows and columns for the taskbar, a side panel and the popup, with undo and a live preview. There are 14 blocks, among them the countdown, the sun's path, the prayer list, Hijri and Gregorian dates, and a dua that changes every hour.
- **Athan** (off by default): plays a recording you choose from your computer. None is included. Needs Qt Multimedia.
- **Reminders** (off by default): a notification at or before each prayer, and random duas during the day. The 24 duas come from the Quran and from hadiths graded sahih or hasan, each with its source.
- **Ten languages**: Arabic, English, Chinese (simplified), French, Hindi, Indonesian, Persian, Spanish, Turkish and Urdu, each with its own digits, date order and writing direction. The settings can use another language than the widget. Duas appear in Arabic, with an English meaning when the widget is in English.

Not included yet: iqamah times, a monthly timetable, and qibla.

## Requirements

KDE Plasma 6.0 or later, on X11 or Wayland. It is a Plasma widget, so it does not run in GNOME, Cinnamon, Xfce or other desktops.

## Install

Download the `.plasmoid` file, then right-click the desktop or panel → **Add Widgets…** → **Get New Widgets…** → **Install Widget From Local File…**. Or from the source:

```bash
./scripts/install.sh
```

Then add **Prayer Times** from **Add Widgets…**. After an update, log out and in again, or restart Plasma:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

## Settings

Right-click the widget → **Configure Prayer Times…**. On every page, what affects the most comes first.

| Page | What you set there |
|---|---|
| General | Languages, location, calculation, digits and clock, corrections |
| Appearance | Theme, font and text size, popup background, taskbar card |
| Layout | The blocks in the taskbar, side panel and popup |
| Athan and reminders | Athan, prayer notifications, dua reminders |

The athan and reminders work only while the widget is running. An athan more than two minutes late, for example after sleep, is not played.

If corrections produce an impossible timetable, such as Dhuhr after Asr, the widget explains the problem instead of showing wrong times.

## Fonts

Reem Kufi, Noto Naskh Arabic and Vazirmatn are included under the Open Font License. Any installed font can replace them. Chinese and Hindi use your system's fonts, such as Noto Sans CJK and Noto Sans Devanagari. Thmanyah cannot be included because its [licence](https://font.thmanyah.com/licenses-en) forbids it; if you have the official files, install them and choose the font in Appearance.

## Development

```bash
node --test tests/*.test.mjs
QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/qml/tst_layout_page.qml   # and the other tst_*.qml files
plasmawindowed org.addaui.prayertimes                                          # the widget in a window
./scripts/package.sh                                                           # writes dist/*.plasmoid
```

On Fedora the Qt tools are in `/usr/lib64/qt6/bin`. [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) explains the architecture and how to add a block, theme or language. Corrections to the translations are welcome: apart from Arabic and English, they have not been checked by native speakers yet.

## Licence

Adhan.js and font notices are in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). This project is GPL-3.0-or-later; see [`LICENSE`](LICENSE).
