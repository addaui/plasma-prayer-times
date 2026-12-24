<p align="center"><img src="docs/icon/icon-512.png" width="150" alt="The app icon: a golden crescent around an arch with a clock"></p>

<h1 align="center">Prayer Times</h1>

<p align="center">
  <b>The next prayer, always in sight. The whole day, one click away.</b><br>
  A widget for KDE Plasma 6 that works offline, speaks ten languages and is made to be looked at.
</p>

<p align="center">
  <a href="https://store.kde.org/p/2385213/"><img src="https://img.shields.io/badge/Get_it_on_the-KDE_Store-F5B942?style=for-the-badge&logo=kdeplasma&logoColor=white&labelColor=141C46" alt="Get it on the KDE Store" height="36"></a>
  &nbsp;
  <a href="https://github.com/addaui/plasma-prayer-times/releases/latest"><img src="https://img.shields.io/github/v/release/addaui/plasma-prayer-times?style=for-the-badge&logo=github&label=Download&labelColor=141C46&color=1F6B68" alt="Download the latest release from GitHub" height="36"></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Plasma-6.0+-4A3F7C?logo=kdeplasma&logoColor=white" alt="For Plasma 6.0 or later">
  <img src="https://img.shields.io/badge/Network_requests-none-1F6B68" alt="Makes no network requests">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/addaui/plasma-prayer-times?label=Licence&color=C46A6E" alt="Licence: GPL-3.0"></a>
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;&nbsp;
  <a href="#seven-themes">Themes</a> &nbsp;&nbsp;
  <a href="#make-it-yours">Make it yours</a> &nbsp;&nbsp;
  <a href="#questions">Questions</a> &nbsp;&nbsp;
  <a href="#build-and-contribute">Contribute</a>
</p>

<p align="center">
  <img src="docs/images/hero.png" alt="Prayer Times for KDE Plasma 6: a sunset popup counting down to Maghrib, beside tiles for ten languages, offline use, seven themes, the layout editor, the athan and duas">
</p>

You look at your desktop all day. It should be able to tell you when Asr is without opening a browser, asking for your location or showing you an ad.

So this widget does the math on your own computer. It never connects to the internet, and there is no account to make. Then it goes one step further and makes the wait beautiful: a sun that sets behind the minarets as Maghrib comes closer, a word that fills with gold, a wall whose windows light up one prayer at a time.

### A whole day in twelve seconds

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/day-still.png">
    <img src="docs/images/day.webp" alt="Three popups going through a day: the light travels around a 24-hour dial, the sky goes from night to noon to sunset, and the prayer's name fills with gold">
  </picture>
</p>

This is the real widget, only faster.

## Seven themes

These are not color swaps. Each theme has its own popup, drawn from scratch, and each one shows the passing of time in its own way.

![The seven themes: Ufuq, Layl, Khatt, Sadu, Sahar, Fajr and Zellij](docs/images/themes.png)

- **Ufuq**: a landscape under the real sky of this very minute. The moon follows its Hijri phase, and in Ramadan the lanterns come out.
- **Layl**: your whole day on a 24-hour dial, under the stars.
- **Khatt**: the prayer's name in huge Kufic letters that fill as you wait.
- **Sadu**: a strip of Al-Sadu, the traditional Bedouin weaving of Saudi Arabia and Kuwait. It is woven while you wait and finished when the prayer begins, with its own figure for each prayer.
- **Sahar**: a clay wall with triangular windows that light up as the prayers pass.
- **Fajr**: soft dawn colors, different for every prayer.
- **Zellij**: a tile for each prayer, and a rosette that fills petal by petal.

Prefer calm? Leave it on your system's colors and it blends right into Plasma, light or dark.

## At home in your taskbar

Let the text sit directly on the panel, or give it a card that changes with the time of day. Vertical panels work too.

![Taskbar cards in six themes and five languages](docs/images/taskbar.png)

Click it, and the whole day opens above your panel.

![The widget on a Plasma desktop, with its popup open above the taskbar](docs/images/desktop.png)

## Make it yours

Don't like where something is? Drag it somewhere else. The editor has 14 blocks, among them the countdown, the sun's path, Hijri and Gregorian dates and a dua that changes every hour. Arrange them in rows and columns, adjust every size and gap, and watch the result as you go. Undo is always there.

![The layout editor with its live preview, blocks and options](docs/images/editor.png)

## Ten languages

English, العربية, Español, فارسی, Français, اردو, Türkçe, हिन्दी, Bahasa Indonesia and 中文. Each one has its own date order and writing direction, not just translated labels.

![The popup in Arabic, Chinese, Hindi and Urdu](docs/images/languages.png)

## And the things that matter most

- **Times you can match to your mosque.** 12 calculation methods, Shafi'i or Hanafi Asr, and a correction in minutes for each prayer. Pick one of 55 cities or enter your coordinates.
- **Athan**, if you want it. Choose a recording from your own computer, with a separate one for Fajr if you like.
- **Gentle reminders.** A notification at or before each prayer, and a few duas spread through your day.
- **Duas with their sources.** 24 of them, from the Quran and from hadiths graded sahih or hasan.

The athan and all reminders are off until you turn them on.

## Install

You need **KDE Plasma 6.0 or later**, on Wayland or X11. To check your version, run `plasmashell --version`.

### From the KDE Store or GitHub

1. Download the `.plasmoid` file from the [KDE Store](https://store.kde.org/p/2385213/) or the [latest release](https://github.com/addaui/plasma-prayer-times/releases/latest).
2. Right-click your desktop or panel and choose **Add Widgets…**
3. Choose **Get New Widgets…**, then **Install Widget From Local File…**, and pick the file.

### From the source

```bash
git clone https://github.com/addaui/plasma-prayer-times.git
cd plasma-prayer-times
./scripts/install.sh
```

It installs for your user only, so it doesn't need `sudo`.

### Then

1. Right-click your panel, choose **Add Widgets…**, search for **Prayer Times** and drag it where you want it.
2. Right-click the widget and choose **Configure Prayer Times…**
3. Set your city and calculation method.

> [!IMPORTANT]
> The widget starts in Makkah with the Umm al-Qura method, so **the times are wrong for you until you set your own city**.

For the athan you also need Qt Multimedia. Many systems already have it:

| System | Command |
|---|---|
| Fedora | `sudo dnf install qt6-qtmultimedia` |
| Arch | `sudo pacman -S qt6-multimedia` |
| Debian, Ubuntu, KDE neon | `sudo apt install qml6-module-qtmultimedia` |

### Update

Install the new file the same way, or run this in the folder you cloned:

```bash
git pull && ./scripts/install.sh
```

Then log out and in again, or restart Plasma:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

### Remove

```bash
kpackagetool6 --type Plasma/Applet --remove org.addaui.prayertimes
```

## Questions

<details>
<summary><b>The times are a few minutes off from my mosque.</b></summary>

Check the city and the calculation method first. If a small difference remains, correct each prayer by minutes on the General page.

</details>

<details>
<summary><b>Does it send anything anywhere?</b></summary>

No. The widget makes no network requests, and your location stays in its settings on your computer.

</details>

<details>
<summary><b>I don't hear the athan.</b></summary>

Choose a recording under <b>Athan and reminders</b>, as none is included. Your computer must be awake: an athan that is more than two minutes late, for example after sleep, is skipped.

</details>

<details>
<summary><b>Why are the duas in Arabic when my language is different?</b></summary>

A dua deserves a translation someone has checked. English has the meanings. The other languages show the Arabic until there is a translation with a source.

</details>

<details>
<summary><b>Does it work in GNOME, Cinnamon or Xfce?</b></summary>

No, it is made for Plasma.

</details>

<details>
<summary><b>Which features are missing?</b></summary>

Iqamah times, a monthly timetable and the qibla direction.

</details>

## Build and contribute

There is nothing to compile: the widget is QML and JavaScript. To make a `.plasmoid` file of your own (this needs `zip`):

```bash
./scripts/package.sh
```

The file lands in `dist/`. To try your changes in a window:

```bash
./scripts/install.sh && plasmawindowed org.addaui.prayertimes
```

To run the tests:

```bash
node --test tests/*.test.mjs
QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/qml/tst_scenes.qml
```

The other `tst_*.qml` files run the same way. On Fedora, `qmltestrunner` is in `/usr/lib64/qt6/bin`. [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) explains how everything fits together and how to add a block, a theme or a language.

**Do you speak one of the ten languages?** Apart from Arabic and English, no native speaker has checked the translations yet. If something sounds odd, [open an issue](https://github.com/addaui/plasma-prayer-times/issues). Even a single corrected word helps.

## Thanks

- [Adhan.js](https://github.com/batoulapps/adhan-js) by Batoul Apps calculates the prayer times.
- [Reem Kufi](https://github.com/aliftype/reem-kufi), [Noto Naskh Arabic](https://github.com/notofonts/arabic) and [Vazirmatn](https://github.com/rastikerdar/vazirmatn) are the included fonts. You can use any other installed font instead. Chinese and Hindi use your system's fonts.
- The Quran verses are excerpts of the [Tanzil](https://tanzil.net) Quran text (CC BY 3.0), compared with the Madinah Mushaf of the King Fahd Complex. The hadiths come from Sunni collections and were checked on [HadeethEnc](https://hadeethenc.com).

Their licences are in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

## Licence

[GPL-3.0-or-later](LICENSE). Use it, change it, share it.

If it helps you catch a prayer on time, remember us in your duas. And a rating on the [KDE Store](https://store.kde.org/p/2385213/) helps others find it.
