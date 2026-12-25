import QtQuick

// A setting: what it is on the left, the control on the right.
Item {
  id: root
  property string label: ""
  property string note: ""
  default property alias items: right.data
  width: parent ? parent.width : 0
  height: Look.px(note ? 62 : 52)
  Column {
    anchors { left: parent.left; leftMargin: Look.px(6); right: right.left; rightMargin: Look.px(12); verticalCenter: parent.verticalCenter }
    T { width: parent.width; text: root.label; bold: 500 }
    T { visible: root.note !== ""; width: parent.width; text: root.note; size: 12.5; color: Look.sub; wrapMode: Text.Wrap; maximumLineCount: 2 }
  }
  Item { id: right; anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: childrenRect.width; height: childrenRect.height }
}
