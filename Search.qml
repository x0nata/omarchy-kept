import QtQuick
import "Kept.js" as K

Item {
  id: root
  readonly property var l: K.search(Nav.query, Store.tasks)
  Component.onCompleted: q.focusIt()
  Connections { target: Nav; function onTyping() { q.focusIt() } }
  Head { id: head; back: true; title: Look.t("page.search") }
  Field { id: q; anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right } least: 48; size: 18; hint: Look.t("search.hint"); max: 100; text: Nav.query; onEdited: function (t) { Nav.query = t } onSent: if (root.l.length) Nav.task(root.l[0].id) }
  Scroll {
    anchors { top: q.bottom; topMargin: Look.px(6); left: parent.left; right: parent.right; bottom: parent.bottom }
    Blank { visible: Nav.query.trim() !== "" && !root.l.length; width: parent.width; topPadding: Look.px(50); title: Look.t("search.none"); text: Look.t("search.noneText") }
    TaskGroups { groups: [{ k: "open", title: Look.t("group.open"), l: root.l.filter(function (t) { return !t.done }) }, { k: "done", title: Look.t("done"), l: root.l.filter(function (t) { return t.done }) }].filter(function (g) { return g.l.length }) }
  }
}
