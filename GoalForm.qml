import QtQuick
import "Kept.js" as K

Column {
  id: root
  property var goal: null
  property string board: ""
  signal done()
  width: parent ? parent.width : 0
  spacing: Look.px(8)
  onVisibleChanged: if (visible && !goal) name.focusIt()
  function read(s) { var n = Number(s.replace(/[\s']/g, "").replace(",", ".")); return isFinite(n) && Math.abs(n) < 1e12 ? n : 0 }
  function save() {
    var n = name.text.trim(), b = board
    if (!n) return name.focusIt()
    if (!goal && !b) { b = K.uid(); Store.put("boards", { id: b, name: Store.today.slice(0, 4), tagline: "", backdrop: "dots", order: 0, createdAt: Date.now() }) }
    var p = { title: n, target: read(target.text) || null, current: read(cur.text), unit: unit.text.trim() }
    Store.put("goals", goal ? K.assign(goal, p) : K.assign({ id: K.uid(), boardId: b, sectionId: null, color: K.PALETTE[(Store.goals.length * 3 + 5) % 10], by: null, coverId: null, gradient: "", createdAt: Date.now() }, p))
    if (!goal) name.text = ""
    done()
  }
  Field { id: name; width: parent.width; bold: 600; hint: Look.t("goal.name"); max: 120; text: root.goal ? root.goal.title : ""; onSent: root.save() }
  Row {
    width: parent.width; spacing: Look.px(8)
    Field { id: cur; width: (parent.width - 2 * parent.spacing) / 3; hint: Look.t("goal.now"); max: 14; text: root.goal ? String(root.goal.current) : ""; onSent: root.save() }
    Field { id: target; width: cur.width; hint: Look.t("goal.target"); max: 14; text: root.goal && root.goal.target ? String(root.goal.target) : ""; onSent: root.save() }
    Field { id: unit; width: cur.width; hint: Look.t("goal.unit"); max: 20; text: root.goal ? root.goal.unit : ""; onSent: root.save() }
  }
  Row {
    spacing: Look.px(8)
    Btn { kind: "solid"; icon: "check"; label: Look.t(root.goal ? "save" : "goal.make"); onClicked: root.save() }
    Btn { implicitHeight: Look.px(38); label: Look.t("cancel"); onClicked: root.done() }
    Btn { visible: !!root.goal; kind: "icon"; icon: "trash"; implicitHeight: Look.px(38); tip: Look.t("delete"); onClicked: Store.away("goals", root.goal.id, "deleted", root.goal.title) }
  }
}
