.pragma library
.import "PrayerEngine.js" as PrayerEngine

// Mock state used in the customizer preview: today at 15:20 Makkah time.
function make() {
    var now = new Date();
    now.setHours(15, 20, 0, 0);
    var real = Date.now();
    var state = PrayerEngine.computeState(now.getTime(), {
        latitude: 21.4225,
        longitude: 39.8262,
        method: "UmmAlQura",
        madhab: "shafi",
        adjustments: {},
        hijriOffset: 0
    });
    // The dua is the one that the widget shows right now.
    state.duaTime = real;
    return state;
}
