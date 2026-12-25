import QtQuick
import "Kept.js" as K

Item {
  id: root
  readonly property var s: K.stats(Store.tasks, Store.today, Store.first)
  readonly property int most: Math.max(1, s.days.reduce(function (m, d) { return Math.max(m, d.n) }, 0))
  Head { id: head; small: Look.t("progress.from").arg(Look.day(root.s.ws, "d MMMM")); title: Look.t("page.progress") }
  Scroll {
    anchors { top: head.bottom; topMargin: Look.px(14); left: parent.left; right: parent.right; bottom: parent.bottom }
    spacing: Look.px(20)
    Row {
      id: three
      width: parent.width; spacing: Look.px(9)
      Repeater {
        model: [{ n: Look.n(root.s.week), t: root.s.last ? Look.t("progress.last").arg(Look.n(root.s.last)) : Look.t("progress.week") }, { n: Look.n(root.s.streak), t: Look.t("progress.streak") }, { n: root.s.promises ? Math.round(root.s.kept / root.s.promises * 100) + "%" : "–", t: Look.t("progress.kept") }]
        delegate: Rectangle { required property var modelData; width: (three.width - 2 * three.spacing) / 3; height: Look.px(104); radius: Look.r(18); color: Look.hush; T { x: Look.px(14); y: Look.px(12); text: modelData.n; size: 34; bold: 700 } T { x: Look.px(14); y: Look.px(58); width: parent.width - 2 * x; height: Look.px(36); text: modelData.t; size: 13; color: Look.sub; wrapMode: Text.Wrap; verticalAlignment: Text.AlignTop; maximumLineCount: 2 } }
      }
    }
    Row {
      id: bars
      width: parent.width - Look.px(12); x: Look.px(6); height: Look.px(150)
      Repeater {
        model: root.s.days
        delegate: Item {
          id: b
          required property var modelData
          readonly property bool now: modelData.d === Store.today
          width: bars.width / 7; height: bars.height
          Rectangle { id: bar; anchors { bottom: name.top; bottomMargin: Look.px(6); horizontalCenter: parent.horizontalCenter } width: Look.px(34); height: Math.max(Look.px(5), Look.px(96) * b.modelData.n / root.most); radius: Look.r(9); color: b.now ? Look.accent : b.modelData.n ? Look.mix(Look.tint, Look.card, 0.62) : Look.line }
          T { visible: b.modelData.n > 0; anchors { bottom: bar.top; bottomMargin: Look.px(3); horizontalCenter: parent.horizontalCenter } text: Look.n(b.modelData.n); size: 13; bold: 600 }
          T { id: name; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: Look.day(b.modelData.d, "ddd"); size: 12.5; color: b.now ? Look.fg : Look.sub; bold: b.now ? 700 : 400 }
        }
      }
    }
    Column {
      width: parent.width; spacing: Look.px(4)
      T { x: Look.px(6); text: Look.t("progress.bySection"); bold: 700; height: Look.px(28) }
      Repeater {
        model: Store.sections
        delegate: Item {
          id: r
          required property var modelData
          readonly property int done: Store.tasks.filter(function (t) { return t.sectionId === modelData.id && t.done && t.doneAt && K.ymd(new Date(t.doneAt)) >= root.s.ws }).length
          readonly property int open: Store.inSection(modelData.id).length
          visible: done + open > 0
          width: parent.width; height: Look.px(42)
          SecIc { id: si; x: Look.px(8); anchors.verticalCenter: parent.verticalCenter; name: r.modelData.icon; color: Look.ink(r.modelData.color); size: 20 }
          T { id: sn; anchors { left: si.right; leftMargin: Look.px(11); verticalCenter: parent.verticalCenter } text: r.modelData.name; width: Look.px(110); bold: 500 }
          Rectangle { anchors { left: sn.right; leftMargin: Look.px(8); right: sv.left; rightMargin: Look.px(12); verticalCenter: parent.verticalCenter } height: Look.px(8); radius: height / 2; color: Look.line; Rectangle { width: parent.width * r.done / Math.max(1, r.done + r.open); height: parent.height; radius: height / 2; color: Look.ink(r.modelData.color) } }
          T { id: sv; anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } text: Look.t("progress.row").arg(Look.n(r.done)).arg(Look.n(r.open)); size: 13; color: Look.sub }
        }
      }
    }
    Column {
      id: worth
      readonly property var l: Store.tasks.filter(function (t) { return !t.done && t.moved >= 3 }).sort(function (a, b) { return b.moved - a.moved }).slice(0, 3)
      visible: l.length > 0; width: parent.width; spacing: Look.px(8)
      T { x: Look.px(6); text: Look.t("progress.look"); bold: 700; height: Look.px(28) }
      Repeater {
        model: worth.l
        delegate: Rectangle {
          id: w
          required property var modelData
          width: parent.width; height: wc.implicitHeight + Look.px(26); radius: Look.r(18); color: Look.hush
          Column {
            id: wc
            x: Look.px(14); y: Look.px(13); width: parent.width - 2 * x; spacing: Look.px(3)
            T { width: parent.width; text: w.modelData.title; bold: 700 }
            T { width: parent.width; text: Look.tn("progress.moved", w.modelData.moved); size: 13.5; color: Look.sub; wrapMode: Text.Wrap }
            Row {
              topPadding: Look.px(8); spacing: Look.px(6)
              Btn { label: Look.t("saturday"); onClicked: Store.patch(w.modelData.id, { due: K.addDays(Store.today, (6 - K.parse(Store.today).getDay() + 7) % 7), moved: 0, notified: false }) }
              Btn { label: Look.t("someday"); onClicked: Store.patch(w.modelData.id, { due: null, time: null, moved: 0 }) }
              Btn { label: Look.t("progress.drop"); onClicked: Store.drop(w.modelData.id) }
            }
          }
        }
      }
    }
  }
}
