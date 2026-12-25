import QtQuick
import qs.Commons
import "Kept.js" as K

// One thing at a time.
Item {
  id: root
  property var tasks: []
  readonly property var due: tasks.filter(function (t) { return t.due && t.due <= Store.today && t.owner === "me" })
  property string skip: ""
  readonly property int at: { for (var i = 0; i < due.length; i++) if (due[i].id === skip) return i; return 0 }
  readonly property var t: due[at] || Store.none
  readonly property var next: due.length > 1 ? due[(at + 1) % due.length] : null
  readonly property var sec: Store.section(t.sectionId)
  Blank { visible: !root.due.length; anchors.centerIn: parent; width: parent.width; title: Look.t("today.clear"); text: Look.t("today.clearText") }
  Column {
    visible: root.due.length > 0
    anchors.centerIn: parent; anchors.verticalCenterOffset: -Look.px(16)
    width: parent.width - Look.px(40)
    spacing: Look.px(16)
    Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(8); SecIc { name: root.sec.icon; color: Look.ink(root.sec.color); size: 20 } T { text: root.sec.name; bold: 600; color: Look.ink(root.sec.color) } }
    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.t.title; size: root.t.title.length > 60 ? 26 : 34; bold: 700; wrapMode: Text.Wrap; maximumLineCount: 5; lineHeight: 1.02 }
    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.t.due && root.t.due < Store.today ? When.day(root.t.due) : When.time(root.t.time); color: K.isLate(root.t, Store.today, Store.clock) ? Look.red : Look.sub }
    Column {
      width: parent.width
      Repeater {
        model: root.t.steps.slice(0, 6)
        delegate: StepRow { required property var modelData; required property int index; step: modelData; tid: root.t.id; at: index }
      }
    }
    Row {
      anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(8); topPadding: Look.px(6)
      Btn { label: Look.t("tomorrow"); implicitHeight: Look.px(38); onClicked: Store.later(root.t.id) }
      Btn { kind: "solid"; icon: "check"; label: Look.t("done"); onClicked: Store.setDone(root.t.id, true) }
      Btn { icon: "clock"; label: Look.t("timer"); implicitHeight: Look.px(38); onClicked: { Store.startTimer(root.t.id, Store.set.timer); Nav.go("timer") } }
    }
  }
  Btn { visible: !!root.next; kind: "plain"; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } width: Math.min(implicitWidth, parent.width); label: root.next ? Look.t("focus.next").arg(root.next.title) : ""; ink: Look.sub; onClicked: root.skip = root.next.id }
}
