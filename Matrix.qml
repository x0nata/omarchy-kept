import QtQuick
import "Kept.js" as K

// Four corners: how much it matters, and how soon. A task can be dragged into another.
Item {
  id: root
  property var tasks: []
  readonly property var q: K.matrix(tasks, Store.today)
  property var held: null // the task in the hand
  property real hx: 0
  property real hy: 0
  readonly property int under: held ? (hy > height / 2 ? 2 : 0) + (hx > width / 2 ? 1 : 0) : -1
  // into a corner = as important and as soon as that corner says
  function put(t, i) {
    var big = i < 2, near = i % 2 === 0, p = {}
    if (big !== (t.priority === 1 || t.priority === 2)) p.priority = big ? 2 : 3
    if (near !== (!!t.due && t.due <= K.addDays(Store.today, 2))) { p.due = near ? Store.today : null; if (!near) p.time = null }
    if (Object.keys(p).length) Store.patch(t.id, p)
  }
  Grid {
    id: grid
    anchors.fill: parent; columns: 2; spacing: Look.px(8)
    Repeater {
      model: [{ k: "now", c: Look.red }, { k: "plan", c: Look.blue }, { k: "quick", c: Look.green }, { k: "maybe", c: Look.purple }]
      delegate: Rectangle {
        id: cell
        required property var modelData
        required property int index
        width: (grid.width - grid.spacing) / 2; height: (grid.height - grid.spacing) / 2
        radius: Look.r(16)
        color: Look.mix(modelData.c, Look.card, root.under === index ? 0.34 : 0.17)
        T { id: name; x: Look.px(14); y: Look.px(12); text: Look.t("matrix." + cell.modelData.k); bold: 700 }
        T { anchors { right: parent.right; rightMargin: Look.px(14); baseline: name.baseline } text: Look.n(root.q[cell.index].length); size: 14; color: Look.sub }
        Scroll {
          anchors { top: name.bottom; topMargin: Look.px(6); left: parent.left; right: parent.right; bottom: parent.bottom; margins: Look.px(6) }
          Repeater {
            model: root.q[cell.index]
            delegate: Rectangle {
              id: it
              required property var modelData
              width: parent.width; height: Look.px(34); radius: Look.r(10)
              color: m.containsMouse ? Look.hover : "transparent"
              opacity: root.held && root.held.id === modelData.id ? 0.3 : 1
              MouseArea {
                id: m
                property real px: 0
                property real py: 0
                anchors.fill: parent; hoverEnabled: true; preventStealing: true; cursorShape: root.held ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                onPressed: function (e) { px = e.x; py = e.y }
                onPositionChanged: function (e) {
                  if (!pressed || !root.held && Math.hypot(e.x - px, e.y - py) < 6) return
                  var p = mapToItem(root, e.x, e.y)
                  root.hx = p.x; root.hy = p.y; root.held = it.modelData
                }
                onReleased: {
                  var t = root.held, i = root.under
                  root.held = null
                  if (t) root.put(t, i); else Nav.task(it.modelData.id)
                }
                onCanceled: root.held = null
              }
              Check { id: ck; x: Look.px(6); size: 17; anchors.verticalCenter: parent.verticalCenter; ring: Look.pri(it.modelData.priority); name: it.modelData.title; onToggled: Store.setDone(it.modelData.id, true) }
              T { anchors { left: ck.right; leftMargin: Look.px(8); right: parent.right; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter } text: it.modelData.title; size: 13.5; bold: 500 }
            }
          }
        }
      }
    }
  }
  Rectangle {
    visible: !!root.held; z: 10
    x: Math.max(0, Math.min(root.width - width, root.hx - width / 2)); y: Math.max(0, Math.min(root.height - height, root.hy - height / 2))
    width: Math.min(root.width * 0.5, ht.implicitWidth + Look.px(28)); height: Look.px(36); radius: Look.r(12)
    color: Look.mix(Look.fg, Look.card, 0.24)
    T { id: ht; x: Look.px(14); width: parent.width - 2 * x; anchors.verticalCenter: parent.verticalCenter; text: root.held ? root.held.title : ""; size: 13.5; bold: 600 }
  }
}
