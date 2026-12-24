# 0.9: block editor, living themes, athan and duas

The user asked for all of this in one message and said to go with the recommended options, so the choices below are recorded as made, not as open questions.

## Intent

The popup themes Ufuq, Khatt and Zellij are liked. The first three themes look dated, and the Layout settings page breaks, hides its own preview, edits in dialogs, mixes languages and offers only coarse sizes. Two features are new: the athan, and a random dua reminder.

## Choices

| Question | Options | Picked |
|---|---|---|
| Web page in settings? | QtWebEngine page / native QML | **Native.** WebEngine is a ~200 MB dependency many Plasma installs lack, and it could not show the widget's real renderer as the preview. |
| Editor model | list of sections / free x,y canvas / rows of blocks | **Rows of blocks**, dropped anywhere: between blocks, or between rows to start a new row. Free x,y breaks when text changes length (languages, countdown) and in panels. The saved format is unchanged. |
| Element settings | dialog / panel in the page | **Panel in the page** with three tabs: Selected, Add, Layouts. |
| Preview | scrolls / pinned | **Pinned**, never inside the scrolling part. Clicking something in it selects it. |
| Sizes and spacing | names / numbers | **Numbers in px.** Named sizes still load; editing one stores a number. |
| Saved or not | – | The page says "Saved" or "Not applied yet", with undo, redo and go back to saved. Layout cards say "In use" and "Selected". |
| Languages | one / two settings | **Two**: widget language, and settings language ("same as widget" by default). All settings text is translated. Plasma's own window buttons keep the system language. |
| Athan sound | bundled / user's file | **User's file.** The two openly licensed Makkah recordings found on Wikimedia Commons were offered and the user chose not to download audio. |
| Dua texts | network / bundled | **Bundled**, each with its source: Quran verses, and hadiths graded sahih or hasan on HadeethEnc (a Saudi project). |

## Themes

- **Sahar** (light): sunlight through a carved window falls on a plaster wall and moves with the hour. Text sits beside it, never on it.
- **Fajr** (light): slow drifting dawn colors, one palette for each prayer, with the day as a row of six stops.
- **Layl** (dark): a 24-hour dial under twinkling stars; a hand sweeps to the prayer you point at.

All three reuse `SceneBase`. Motion stops when the popup is closed or animations are off.

## Later, not now

Iqamah countdown, Ramadan mode, monthly timetable, qibla, last third of the night, dua audio.
