import QtQuick
import "Kept.js" as K

Item {
  id: root
  readonly property var sec: Store.section(Nav.id)
  readonly property var l: Store.inSection(Nav.id)
  readonly property string view: Store.views.indexOf(Store.set.view) >= 0 ? Store.set.view : "list"
  property bool editing: false
  Head {
    id: head
    back: true
    small: Look.tn("open", root.l.length)
    title: root.sec.name
    Btn { kind: "icon"; icon: "edit"; tip: Look.t("section.edit"); on: root.editing; onClicked: root.editing = !root.editing }
    Seg { visible: Store.views.length > 1; value: root.view; model: Store.views.map(function (v) { return { k: v, icon: v, iconKind: "view", tip: Look.t("view." + v) } }); onPicked: function (k) { Nav.quiet = false; root.editing = false; Store.change({ view: k }) } }
  }
  Loader {
    anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom }
    sourceComponent: root.editing ? form : root.view === "list" ? list : views
  }
  Component { id: form; Scroll { SectionForm { sec: root.sec; onDone: root.editing = false } } }
  Component { id: views; TaskViews { view: root.view; tasks: root.l } }
  Component {
    id: list
    Scroll {
      Row {
        spacing: Look.px(6); x: Look.px(4)
        Repeater { model: ["date", "priority", "none"]; delegate: Btn { required property string modelData; size: 13; implicitHeight: Look.px(30); kind: "plain"; label: Look.t("by." + modelData); on: Store.set.groupBy === modelData; onClicked: Store.change({ groupBy: modelData }) } }
      }
      Blank { visible: !root.l.length; width: parent.width; topPadding: Look.px(40); title: Look.t("section.empty"); text: Look.t("section.emptyText") }
      TaskGroups { sectionShown: false; groups: K.groups(root.l, Store.set.groupBy, Store.today).map(function (g) { return { k: g.k, title: g.k === "all" ? "" : Look.t("group." + g.k), l: g.l, sameDay: g.k === "today" } }) }
      Item { width: 1; height: Look.px(8) }
      Btn { icon: "plus"; label: Look.t("add"); x: Look.px(5); onClicked: Nav.create({ sectionId: Nav.id }) }
    }
  }
}
