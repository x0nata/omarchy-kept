import QtQuick
import qs.Commons
import "Kept.js" as K

Rectangle {
  id: root
  property string tid: ""
  property bool dayShown: true // the day is not said above it already
  property bool sectionShown: true
  property bool personShown: true
  property bool compact: false
  readonly property var t: Store.task[tid] || Store.none
  readonly property bool late: K.isLate(t, Store.today, Store.clock)
  readonly property var sec: Store.section(t.sectionId)
  readonly property var person: t.personId ? Store.rows.people[t.personId] : null
  readonly property bool hot: mouse.containsMouse || later.hovered || activeFocus
  width: parent ? parent.width : 0
  height: Look.px(compact ? 32 : 38)
  radius: Look.r(11)
  color: hot ? Look.hover : "transparent"
  border.width: activeFocus ? 2 : 0
  border.color: Look.accent
  activeFocusOnTab: true
  Accessible.role: Accessible.ListItem
  Accessible.name: t.title
  Keys.onPressed: function (e) {
    e.accepted = true
    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) Nav.task(tid)
    else if (e.key === Qt.Key_Space) check.press()
    else if (e.key === Qt.Key_T) Store.later(tid)
    else if (e.key === Qt.Key_Delete) Store.drop(tid)
    else if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) { var n = nextItemInFocusChain(e.key === Qt.Key_Down); if (n) n.forceActiveFocus() }
    else e.accepted = false
  }
  MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.task(root.tid) }
  Check {
    id: check
    anchors.verticalCenter: parent.verticalCenter; x: Look.px(9)
    done: root.t.done; ring: Look.pri(root.t.priority); name: root.t.title
    onToggled: function (d) { Store.setDone(root.tid, d) }
  }
  T {
    anchors { left: check.right; leftMargin: Look.px(11); right: meta.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter }
    text: root.t.title; bold: 500; opacity: root.t.done ? 0.5 : 1; font.strikeout: root.t.done
  }
  Row {
    id: meta
    anchors { right: parent.right; rightMargin: Look.px(9); verticalCenter: parent.verticalCenter }
    spacing: Look.px(9)
    Btn { id: later; visible: root.hot && !root.t.done && root.t.due !== K.addDays(Store.today, 1); kind: "chip"; size: 12.5; implicitHeight: Look.px(26); label: Look.t("tomorrow"); activeFocusOnTab: false; anchors.verticalCenter: parent.verticalCenter; onClicked: Store.later(root.tid) }
    T { visible: root.personShown && !!root.person && !later.visible; text: root.person ? root.person.name : ""; size: 13; color: Look.sub; width: Math.min(implicitWidth, Look.px(90)); anchors.verticalCenter: parent.verticalCenter }
    T { visible: root.t.steps.length > 0 && !later.visible; text: root.t.steps.filter(function (s) { return s.done }).length + "/" + root.t.steps.length; size: 13; color: Look.sub; anchors.verticalCenter: parent.verticalCenter }
    Ic { visible: root.t.repeat !== "none"; name: "repeat"; size: 14; color: Look.sub; anchors.verticalCenter: parent.verticalCenter }
    T {
      visible: text !== ""
      text: !root.t.due ? "" : root.t.due < Store.today ? When.day(root.t.due)
        : root.dayShown && root.t.due !== Store.today ? When.day(root.t.due) + (root.t.time ? " " + K.clock(root.t.time, Store.h12) : "") : K.clock(root.t.time, Store.h12)
      size: 13; color: root.late ? Look.red : Look.sub; anchors.verticalCenter: parent.verticalCenter
    }
    SecIc { visible: root.sectionShown; name: root.sec.icon; color: Look.ink(root.sec.color); size: 18; anchors.verticalCenter: parent.verticalCenter }
  }
}
