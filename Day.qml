import QtQuick
import Quickshell
import "Kept.js" as K

// The day by the hour. Drag something to give it another time, click an empty hour to fill it.
Item {
  id: root
  property var tasks: []
  readonly property var mine: tasks.filter(function (t) { return t.due && t.due <= Store.today })
  readonly property var timed: mine.filter(function (t) { return t.time && t.due === Store.today })
  readonly property var any: mine.filter(function (t) { return !t.time || t.due < Store.today })
  readonly property int from: timed.reduce(function (n, t) { return Math.min(n, +t.time.slice(0, 2)) }, 7)
  readonly property real hour: Look.px(52)
  function yOf(hm) { return (K.minutes(hm) / 60 - from) * hour }
  // two things at the same moment sit side by side
  readonly property var lanes: { var o = {}, ends = []; timed.slice().sort(K.sort).forEach(function (t) { var s = K.minutes(t.time), i = 0; while (ends[i] > s) i++; ends[i] = s + 44; o[t.id] = i }); return { of: o, n: Math.max(1, ends.length) } }
  Flow {
    id: chips
    width: parent.width; spacing: Look.px(6); leftPadding: Look.px(4)
    Repeater { model: root.any; delegate: TaskChip { required property var modelData; t: modelData } }
  }
  Scroll {
    id: sc
    anchors { top: chips.bottom; topMargin: root.any.length ? Look.px(12) : 0; left: parent.left; right: parent.right; bottom: parent.bottom }
    // to the hour it is now, once the hours are laid out
    Timer { interval: 1; running: true; onTriggered: sc.contentY = Math.max(0, Math.min(sc.contentHeight - sc.height, root.yOf(Store.clock) - sc.height * 0.3)) }
    Item {
      width: parent.width
      height: (24 - root.from) * root.hour + Look.px(12)
      Repeater {
        model: 24 - root.from
        delegate: Item {
          id: hr
          required property int index
          readonly property string hm: K.pad(root.from + index) + ":00"
          y: index * root.hour; width: parent.width; height: root.hour
          Rectangle { x: Look.px(56); width: parent.width - x; height: 1; color: Look.line }
          T { x: Look.px(6); y: -height / 2 + (hr.index ? 0 : Look.px(8)); text: K.clock(hr.hm, Store.h12); size: 12; color: Look.sub }
          Rectangle { anchors.fill: parent; anchors.leftMargin: Look.px(56); anchors.margins: 2; radius: Look.r(10); color: h.containsMouse ? Look.hush : "transparent"; Ic { visible: h.containsMouse; anchors { right: parent.right; rightMargin: Look.px(12); verticalCenter: parent.verticalCenter } name: "plus"; size: 16; color: Look.sub } }
          MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; onClicked: Nav.create({ due: Store.today, time: hr.hm }) }
        }
      }
      Repeater {
        model: ScriptModel { values: root.timed.map(function (t) { return t.id }) }
        delegate: Rectangle {
          id: ev
          required property string modelData
          readonly property var t: Store.task[modelData] || Store.none
          readonly property color c: Look.ink(Store.section(t.sectionId).color)
          property real shift: 0
          readonly property string to: { var m = Math.max(0, Math.min(1425, Math.round((K.minutes(t.time || "00:00") + shift / root.hour * 60) / 15) * 15)); return K.pad(Math.floor(m / 60)) + ":" + K.pad(m % 60) }
          readonly property real lane: (parent.width - Look.px(60)) / root.lanes.n
          x: Look.px(60) + lane * (root.lanes.of[modelData] || 0); width: lane - Look.px(4)
          y: root.yOf(t.time || "00:00") + shift + 2; height: Look.px(38); z: grab.drag.active || shift ? 5 : 1
          radius: Look.r(11)
          color: Look.mix(c, Look.card, grab.containsMouse || shift ? 0.46 : 0.34)
          MouseArea {
            id: grab
            property real y0: 0
            anchors.fill: parent; hoverEnabled: true; preventStealing: true
            cursorShape: Qt.PointingHandCursor
            onPressed: function (m) { y0 = mapToItem(ev.parent, 0, m.y).y }
            onPositionChanged: function (m) { if (!pressed) return; var d = mapToItem(ev.parent, 0, m.y).y - y0; if (ev.shift || Math.abs(d) > 5) ev.shift = d }
            onReleased: { var to = ev.to; if (!ev.shift) return Nav.task(ev.modelData); ev.shift = 0; if (to !== ev.t.time) Store.patch(ev.modelData, { time: to }) }
            onCanceled: ev.shift = 0
          }
          Check { id: ck; anchors.verticalCenter: parent.verticalCenter; x: Look.px(10); size: 18; ring: Look.pri(ev.t.priority); name: ev.t.title; onToggled: Store.setDone(ev.modelData, true) }
          T { anchors { left: ck.right; leftMargin: Look.px(9); right: at.left; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter } text: ev.t.title; size: 14; bold: 600 }
          T { id: at; anchors { right: parent.right; rightMargin: Look.px(11); verticalCenter: parent.verticalCenter } text: K.clock(ev.shift ? ev.to : ev.t.time, Store.h12); size: 12.5; bold: ev.shift ? 700 : 400; color: ev.shift ? Look.fg : Look.sub }
        }
      }
      Item {
        visible: K.minutes(Store.clock) >= root.from * 60
        y: root.yOf(Store.clock); z: 6; width: parent.width
        Rectangle { x: Look.px(56); width: parent.width - x; height: 2; radius: 1; color: Look.red; y: -1 }
        Rectangle { x: Look.px(52); y: -Look.px(4); width: Look.px(8); height: width; radius: width / 2; color: Look.red }
      }
    }
  }
}
