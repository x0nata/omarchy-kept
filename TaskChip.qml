import QtQuick

// A task as a pill.
Rectangle {
  id: root
  property var t: Store.none
  property bool dated: false
  readonly property color c: Look.ink(Store.section(t.sectionId).color)
  implicitHeight: Look.px(32)
  implicitWidth: row.implicitWidth + Look.px(24)
  radius: height / 2
  color: m.containsMouse ? Look.hover : Look.hush
  border.width: activeFocus ? 2 : 0; border.color: Look.accent
  activeFocusOnTab: true
  Keys.onReturnPressed: Nav.task(t.id)
  Keys.onSpacePressed: Store.setDone(t.id, true)
  Accessible.role: Accessible.Button; Accessible.name: t.title
  MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.task(root.t.id) }
  Row {
    id: row
    x: Look.px(9); anchors.verticalCenter: parent.verticalCenter; spacing: Look.px(8)
    Check { size: 15; anchors.verticalCenter: parent.verticalCenter; ring: root.c; name: root.t.title; onToggled: Store.setDone(root.t.id, true) }
    T { text: root.t.title; size: 13.5; bold: 500; width: Math.min(implicitWidth, Look.px(260)); anchors.verticalCenter: parent.verticalCenter; color: late ? Look.red : Look.fg }
  }
  readonly property bool late: !!t.due && t.due < Store.today
}
