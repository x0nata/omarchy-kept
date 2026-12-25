import QtQuick
import qs.Commons

// The ring you tick. It shows the tick first, then says it is done.
Item {
  id: root
  property bool done: false
  property color ring: Look.sub
  property real size: 20
  property string name: ""
  property bool going: false
  signal toggled(bool done)
  function press() { if (going) return; if (done) return toggled(false); going = true; wait.restart() }
  width: Look.px(size); height: Look.px(size)
  Timer { id: wait; interval: Style.duration(190) + 1; onTriggered: { root.going = false; root.toggled(true) } }
  Component.onDestruction: if (going) toggled(true)
  Rectangle {
    anchors.fill: parent; radius: width / 2
    color: root.done || root.going ? root.ring : m.containsMouse ? Qt.alpha(root.ring, 0.2) : "transparent"
    border.width: Math.max(1.6, Look.px(2)); border.color: root.ring
    Behavior on color { ColorAnimation { duration: Style.duration(120) } }
    Ic {
      anchors.centerIn: parent; name: "check"; size: root.size * 0.72; line: 3; color: Look.card
      opacity: root.done || root.going ? 1 : 0; scale: opacity ? 1 : 0.95
      Behavior on opacity { NumberAnimation { duration: Style.duration(120) } }
    }
  }
  MouseArea { id: m; anchors.fill: parent; anchors.margins: -Look.px(7); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.press() }
  Accessible.role: Accessible.CheckBox
  Accessible.name: name
  Accessible.checked: done
}
