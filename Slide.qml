import QtQuick

Item {
  id: root
  property real from: 0
  property real to: 1
  property real value: 0
  property string name: ""
  signal moved(real v)
  readonly property real part: (value - from) / (to - from)
  height: Look.px(34)
  activeFocusOnTab: true
  Keys.onLeftPressed: moved(Math.max(from, value - (to - from) / 32))
  Keys.onRightPressed: moved(Math.min(to, value + (to - from) / 32))
  Accessible.role: Accessible.Slider; Accessible.name: name
  Rectangle { id: rail; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: Look.px(6); radius: height / 2; color: Look.mix(Look.fg, Look.card, 0.2); Rectangle { width: knob.x + knob.width / 2; height: parent.height; radius: height / 2; color: Look.accent } }
  Rectangle { id: knob; width: Look.px(20); height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter; x: root.part * (parent.width - width); color: Look.fg; border.width: root.activeFocus ? 3 : 0; border.color: Look.accent }
  MouseArea { anchors.fill: parent; preventStealing: true; cursorShape: Qt.PointingHandCursor; function go(x) { root.moved(root.from + Math.max(0, Math.min(1, (x - knob.width / 2) / (root.width - knob.width))) * (root.to - root.from)) } onPressed: function (m) { go(m.x) } onPositionChanged: function (m) { if (pressed) go(m.x) } }
}
