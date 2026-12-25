import QtQuick
import "Kept.js" as K
import "Icons.js" as Icons

// A new section, or changes to one.
Column {
  id: root
  property var sec: null
  property string icon: sec ? sec.icon : "star"
  property string color: sec ? sec.color : K.PALETTE[(Store.sections.length * 4 + 7) % 10]
  signal done()
  width: parent ? parent.width : 0
  spacing: Look.px(14)
  onVisibleChanged: if (visible && !sec) name.focusIt()
  function save() {
    var n = name.text.trim()
    if (!n) return name.focusIt()
    Store.put("sections", K.assign(sec || { id: K.uid(), order: Store.sections.reduce(function (m, s) { return Math.max(m, s.order + 1) }, 0), hidden: false, view: "list", groupBy: "date", createdAt: Date.now() }, { name: n, icon: icon, color: color }))
    done()
  }
  Field { id: name; width: parent.width; size: 18; bold: 600; least: 48; hint: Look.t("section.name"); max: 60; text: root.sec ? root.sec.name : ""; onSent: root.save() }
  Flow {
    width: parent.width; spacing: Look.px(8)
    Repeater {
      model: K.PALETTE
      delegate: Rectangle { required property string modelData; width: Look.px(34); height: width; radius: width / 2; color: modelData; border.width: root.color === modelData ? 3 : 0; border.color: Look.fg; Accessible.role: Accessible.RadioButton; Accessible.name: modelData; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.color = parent.modelData } }
    }
  }
  Flow {
    width: parent.width; spacing: Look.px(4)
    Repeater {
      model: Icons.SECTIONS
      delegate: Rectangle { required property string modelData; width: Look.px(42); height: width; radius: Look.r(12); color: root.icon === modelData ? Look.mix(root.color, Look.card, 0.42) : im.containsMouse ? Look.hover : "transparent"; Accessible.role: Accessible.RadioButton; Accessible.name: modelData; SecIc { anchors.centerIn: parent; name: parent.modelData; size: 23; color: root.icon === parent.modelData ? Look.fg : Look.ink(root.color) } MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.icon = parent.modelData } }
    }
  }
  Row {
    spacing: Look.px(8)
    Btn { kind: "solid"; icon: "check"; label: Look.t(root.sec ? "save" : "section.add"); onClicked: root.save() }
    Btn { implicitHeight: Look.px(38); label: Look.t("cancel"); onClicked: root.done() }
    Btn { visible: !!root.sec; implicitHeight: Look.px(38); label: Look.t(root.sec && root.sec.hidden ? "section.show" : "section.hide"); onClicked: { Store.put("sections", K.assign(root.sec, { hidden: !root.sec.hidden })); root.done() } }
    Btn { visible: !!root.sec && !Store.tasks.some(function (t) { return t.sectionId === root.sec.id }); kind: "icon"; icon: "trash"; implicitHeight: Look.px(38); tip: Look.t("delete"); onClicked: { var s = root.sec; root.done(); Nav.leave(); Store.away("sections", s.id, "deleted", s.name) } }
  }
}
