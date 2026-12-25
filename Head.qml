import QtQuick

// The top of every card: a small line, a big one, and what you can switch.
Item {
  id: root
  property string small: ""
  property string title: ""
  property bool back: false
  default property alias items: right.data
  width: parent ? parent.width : 0
  implicitHeight: Look.px(small ? 58 : 44)
  Btn { id: b; visible: root.back; kind: "icon"; icon: "back"; tip: Look.t("back"); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(2); x: -Look.px(6); onClicked: Nav.leave() }
  Column {
    anchors { left: root.back ? b.right : parent.left; leftMargin: Look.px(root.back ? 2 : 6); right: right.left; rightMargin: Look.px(10); bottom: parent.bottom }
    T { visible: root.small !== ""; width: parent.width; text: root.small; size: 13; color: Look.sub }
    T { width: parent.width; text: root.title; size: 29; bold: 700; font.letterSpacing: -0.4 }
  }
  Row { id: right; anchors { right: parent.right; bottom: parent.bottom; bottomMargin: Look.px(1) } spacing: Look.px(4) }
}
