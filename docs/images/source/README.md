# Pictures

Every picture is drawn from the real widget. Run from the repository's root in a Plasma session:

```bash
QT_SCALE_FACTOR=2 qml docs/images/source/Hero.qml -- "$PWD/docs/images/hero.png"
```

`Themes.qml`, `Taskbar.qml`, `Languages.qml` and `Social.qml` work the same way. `editor-crop.png` is a screenshot of the Layout settings page, used in the hero. `desktop.png` is a screenshot of Plasma with `Wallpaper.qml` as the wallpaper.

`Social.qml` is reduced to 1280x640 for GitHub: `magick big.png -resize 1280x640 docs/images/social-preview.png`.

`Day.qml` saves the 96 pictures of `day.webp`, the day in the README. Run it four times at once, for 0, 1, 2 and 3, as its first lines say. Then:

```bash
ffmpeg -framerate 8 -i /that/folder/%03d.png -c:v libwebp_anim -pix_fmt yuva420p -quality 82 -loop 0 docs/images/day.webp
```
