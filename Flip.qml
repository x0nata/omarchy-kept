import QtQuick
import qs.Commons

Rectangle {
  id: root
  property bool on: false
  property string name: ""
  signal flipped()
  width: Look.px(46); height: Look.px(27); radius: height / 2
  color: on ? Look.accent : Look.mix(Look.fg, Look.card, 0.2)
  Behavior on color { ColorAnimation { duration: Style.duration(130) } }
  border.width: activeFocus ? 2 : 0; border.color: Look.fg
  activeFocusOnTab: true
  Keys.onSpacePressed: flipped()
  Keys.onReturnPressed: flipped()
  Accessible.role: Accessible.CheckBox; Accessible.name: name; Accessible.checked: on
  Rectangle { width: Look.px(21); height: width; radius: width / 2; y: Look.px(3); x: root.on ? root.width - width - Look.px(3) : Look.px(3); color: root.on ? Look.accentInk : Look.fg; Behavior on x { NumberAnimation { duration: Style.duration(130); easing.type: Easing.OutCubic } } }
  MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.flipped() }
}
