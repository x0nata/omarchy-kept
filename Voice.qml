import QtQuick

// A voice message. The player itself is only loaded once you press play.
Row {
  id: root
  property var m: null
  property bool wanted: false
  readonly property var p: player.item
  spacing: Look.px(10)
  Btn { anchors.verticalCenter: parent.verticalCenter; implicitHeight: Look.px(36); kind: "icon"; color: Look.accent; ink: Look.accentInk; icon: root.p && root.p.playing ? "pause" : "play"; tip: Look.t(root.p && root.p.playing ? "pause" : "play"); enabled: !!root.m.url; onClicked: { if (root.p) root.p.flip(); else root.wanted = true } }
  Row {
    anchors.verticalCenter: parent.verticalCenter; spacing: 2
    Repeater { model: root.m.wave.length ? root.m.wave : 40; delegate: Rectangle { required property var modelData; required property int index; anchors.verticalCenter: parent.verticalCenter; width: Look.px(2.6); height: Math.max(3, Look.px(28) * (root.m.wave.length ? modelData : 20) / 100); radius: width / 2; color: Look.fg; opacity: root.p && root.p.at > index / 40 ? 1 : 0.42 } }
  }
  T { anchors.verticalCenter: parent.verticalCenter; text: When.left(Math.round(root.m.len || 0)); size: 13; color: Look.sub }
  Loader { id: player; active: root.wanted; source: "Player.qml"; onLoaded: { item.source = root.m.url; item.flip() } }
}
