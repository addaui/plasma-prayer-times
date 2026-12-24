import QtQuick
import QtMultimedia

// Loaded only when a sound is wanted, so the widget works without Qt Multimedia.
Item {
    id: root
    readonly property bool playing: player.playbackState === MediaPlayer.PlayingState
    readonly property string error: player.error === MediaPlayer.NoError ? "" : player.errorString
    property real volume: 0.8
    signal finished()

    function play(file) {
        player.stop();
        player.source = file.charAt(0) === "/" ? "file://" + file : file;
        player.play();
    }
    function stop() {
        player.stop();
    }
    MediaPlayer {
        id: player
        audioOutput: AudioOutput {
            // Loudness is heard on a curve; a linear slider feels wrong.
            volume: Math.pow(Math.max(0, Math.min(1, root.volume)), 2)
        }
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.EndOfMedia) {
                root.finished();
            }
        }
    }
}
