import QtQuick
import Quickshell

// Tasks under their headings. groups = [{ k, title, l: [tasks] }]
Column {
  id: root
  property var groups: []
  property bool dayShown: true
  property bool sectionShown: true
  property bool personShown: true
  width: parent ? parent.width : 0
  readonly property var by: { var o = {}; groups.forEach(function (g) { o[g.k] = g }); return o }
  Repeater {
    model: ScriptModel { values: root.groups.map(function (g) { return g.k }) }
    delegate: Column {
      id: grp
      required property string modelData
      readonly property var g: root.by[modelData] || { title: "", l: [] }
      width: root.width
      Item {
        visible: !!grp.g.title
        width: parent.width; height: Look.px(40)
        T { id: a; text: grp.g.title || ""; size: 14; bold: 700; x: Look.px(9); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(7); color: grp.modelData === "late" ? Look.red : Look.fg }
        T { text: Look.n(grp.g.l.length); size: 14; color: Look.sub; anchors.left: a.right; anchors.leftMargin: Look.px(8); anchors.baseline: a.baseline }
      }
      Repeater {
        model: ScriptModel { values: grp.g.l.map(function (t) { return t.id }) }
        delegate: TaskRow { required property string modelData; tid: modelData; dayShown: root.dayShown && !grp.g.sameDay; sectionShown: root.sectionShown; personShown: root.personShown }
      }
    }
  }
}
