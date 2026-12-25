import QtQuick
import "Kept.js" as K

Grid {
  id: root
  property var tasks: []
  readonly property var q: K.matrix(tasks, Store.today)
  columns: 2; spacing: Look.px(8)
  Repeater {
    model: [{ k: "now", c: Look.red }, { k: "plan", c: Look.blue }, { k: "quick", c: Look.green }, { k: "maybe", c: Look.purple }]
    delegate: Rectangle {
      id: cell
      required property var modelData
      required property int index
      width: (root.width - root.spacing) / 2; height: (root.height - root.spacing) / 2
      radius: Look.r(16)
      color: Look.mix(modelData.c, Look.card, over.containsDrag ? 0.34 : 0.17)
      T { id: name; x: Look.px(14); y: Look.px(12); text: Look.t("matrix." + cell.modelData.k); bold: 700 }
      T { anchors { right: parent.right; rightMargin: Look.px(14); baseline: name.baseline } text: Look.n(root.q[cell.index].length); size: 14; color: Look.sub }
      DropArea {
        id: over
        anchors.fill: parent
        // into a corner = as important and as soon as that corner says
        onDropped: function (d) {
          var t = Store.task[d.source.tid], big = cell.index < 2, near = cell.index % 2 === 0, p = {}
          if (!t) return
          if (big !== (t.priority === 1 || t.priority === 2)) p.priority = big ? 2 : 3
          if (near !== (!!t.due && t.due <= K.addDays(Store.today, 2))) { p.due = near ? Store.today : null; if (!near) p.time = null }
          if (Object.keys(p).length) Store.patch(t.id, p)
        }
      }
      Scroll {
        anchors { top: name.bottom; topMargin: Look.px(6); left: parent.left; right: parent.right; bottom: parent.bottom; margins: Look.px(6) }
        Repeater {
          model: root.q[cell.index]
          delegate: Item {
            id: slot
            required property var modelData
            width: parent.width; height: Look.px(34)
            Rectangle {
              id: it
              property string tid: slot.modelData.id
              width: slot.width; height: slot.height; radius: Look.r(10)
              color: m.drag.active ? Look.mix(Look.fg, Look.card, 0.2) : m.containsMouse ? Look.hover : "transparent"
              Drag.active: m.drag.active; Drag.source: it; Drag.hotSpot.x: Look.px(30); Drag.hotSpot.y: height / 2
              states: State { when: m.drag.active; ParentChange { target: it; parent: root.parent } }
              MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; drag.target: it; onReleased: { it.Drag.drop(); it.x = 0; it.y = 0 } onClicked: Nav.task(it.tid) }
              Check { id: ck; x: Look.px(6); size: 17; anchors.verticalCenter: parent.verticalCenter; ring: Look.pri(slot.modelData.priority); name: slot.modelData.title; onToggled: Store.setDone(it.tid, true) }
              T { anchors { left: ck.right; leftMargin: Look.px(8); right: parent.right; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter } text: slot.modelData.title; size: 13.5; bold: 500 }
            }
          }
        }
      }
    }
  }
}
