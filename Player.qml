import QtQuick
import QtMultimedia

MediaPlayer {
  readonly property bool playing: playbackState === MediaPlayer.PlayingState
  readonly property real at: duration > 0 ? position / duration : 0
  function flip() { playing ? pause() : play() }
  audioOutput: AudioOutput {}
  onErrorOccurred: Store.say(Look.t("problem.sound"))
}
