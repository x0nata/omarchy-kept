import QtQuick
import "Kept.js" as K

Item {
  id: root
  readonly property string view: Store.views.indexOf(Store.set.view) >= 0 ? Store.set.view : Store.views[0] || "list"
  readonly property bool all: ["bubbles", "heat", "matrix"].indexOf(view) >= 0
  property bool someday: false
  property bool finished: false
  Head {
    id: head
    small: Look.day(Store.today, "dddd d MMMM")
    title: root.all ? Look.t("everything") : Look.t("today")
    Seg {
      visible: Store.views.length > 1
      value: root.view
      model: Store.views.map(function (v) { return { k: v, icon: v, iconKind: "view", tip: Look.t("view." + v) } })
      onPicked: function (k) { Nav.quiet = false; Store.change({ view: k }) }
    }
  }
  Loader {
    anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom }
    sourceComponent: root.view === "list" ? list : views
  }
  Component { id: views; TaskViews { view: root.view; tasks: Store.todo } }
  Component {
    id: list
    Scroll {
      id: sc
      readonly property var tomorrow: Store.todo.filter(function (t) { return t.due === K.addDays(Store.today, 1) })
      readonly property var theirs: Store.todo.filter(function (t) { return t.owner === "them" && t.due && t.due <= Store.today })
      readonly property var some: Store.todo.filter(function (t) { return !t.due })
      readonly property var done: Store.shown.filter(function (t) { return t.done && t.doneAt && K.ymd(new Date(t.doneAt)) === Store.today }).sort(function (a, b) { return b.doneAt - a.doneAt })
      Blank { visible: !Store.due.length; width: parent.width; topPadding: Look.px(28); bottomPadding: Look.px(20); title: Look.t("today.clear"); text: Look.t("today.clearText") }
      TaskGroups {
        groups: [
          { k: "now", l: Store.due },
          { k: "theirs", title: Look.t("group.theirs"), l: sc.theirs },
          { k: "tomorrow", title: Look.t("tomorrow"), l: sc.tomorrow, sameDay: true },
          { k: "someday", title: Look.t("someday"), l: root.someday ? sc.some : [] },
          { k: "done", title: Look.t("group.doneToday"), l: root.finished ? sc.done : [], sameDay: true }
        ].filter(function (g) { return g.l.length })
      }
      Row {
        topPadding: Look.px(14); leftPadding: Look.px(6); spacing: Look.px(8)
        Btn { visible: sc.some.length > 0; label: Look.t("someday") + "  " + Look.n(sc.some.length); on: root.someday; onClicked: root.someday = !root.someday }
        Btn { visible: sc.done.length > 0; label: Look.t("done") + "  " + Look.n(sc.done.length); on: root.finished; onClicked: root.finished = !root.finished }
      }
    }
  }
}
