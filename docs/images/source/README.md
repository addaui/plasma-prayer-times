# Pictures

Every picture is drawn from the real widget. Run from the repository's root in a Plasma session:

```bash
QT_SCALE_FACTOR=2 qml docs/images/source/Hero.qml -- "$PWD/docs/images/hero.png"
```

`Themes.qml`, `Taskbar.qml`, `Languages.qml` and `Social.qml` (without the scale factor) work the same way. `editor-crop.png` is a screenshot of the Layout settings page, used in the hero. `desktop.png` is a screenshot of Plasma with `Wallpaper.qml` as the wallpaper.
