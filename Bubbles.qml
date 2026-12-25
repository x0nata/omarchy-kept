import QtQuick
import Quickshell
import qs.Commons
import "Kept.js" as K

// Drag right to finish, left for tomorrow, click to open.
Item {
  id: root
  property var tasks: []
  property var sim: []
  property var pos: ({})
  property int frame: 0
  property string held: ""
  property int still: 0
  property real time: 0
  readonly property real far: field.width * 0.17
  function build() {
    if (field.width < 50 || field.height < 50) return
    var old = {}, fresh = !sim.length
    sim.forEach(function (b) { old[b.id] = b })
    var next = K.bubbles(tasks.slice(0, 70), Store.set.bubbles, Store.today, field.width, field.height, old)
    // the first time they are already in place, not flying in
    if (fresh) for (var i = 0; i < 240; i++) K.drift(next, field.width, field.height, Store.set.feel, "", 0)
    var m = {}
    next.forEach(function (b) { m[b.id] = b })
    sim = next; pos = m; still = 0; frame++
  }
  onTasksChanged: build()
  Connections { target: Store; function onSetChanged() { root.build() } }
  FrameAnimation {
    running: root.sim.length > 0 && root.still < 40 && Style.duration(100) > 0 || root.held !== ""
    onTriggered: {
      root.time += frameTime
      var e = K.drift(root.sim, field.width, field.height, Store.set.feel, root.held, root.time)
      root.still = e < 0.03 && root.held === "" ? root.still + 1 : 0
      root.frame++
    }
  }
  Row {
    id: bar
    width: parent.width; spacing: Look.px(3); leftPadding: Look.px(4)
    Btn { size: 13; implicitHeight: Look.px(30); label: Look.t("bubbles." + Store.set.bubbles); icon: Store.set.bubbles === "pri" ? "flag" : "cal"; iconSize: 15; tip: Look.t("bubbles.size"); onClicked: Store.change({ bubbles: Store.set.bubbles === "pri" ? "due" : "pri" }) }
    Repeater { model: K.FEELS; delegate: Btn { required property string modelData; kind: "plain"; size: 13; implicitHeight: Look.px(30); tight: true; label: Look.t("feel." + modelData); on: Store.set.feel === modelData; onClicked: Store.change({ feel: modelData }) } }
  }
  Item {
    id: field
    anchors { top: bar.bottom; topMargin: Look.px(8); left: parent.left; right: parent.right; bottom: parent.bottom }
    onWidthChanged: root.build()
    onHeightChanged: root.build()
    Blank { visible: !root.tasks.length; anchors.centerIn: parent; width: parent.width; title: Look.t("clear"); text: Look.t("clearText") }
    // where a dragged one goes
    Repeater {
      model: [{ k: "tomorrow", left: true }, { k: "done", left: false }]
      delegate: T {
        required property var modelData
        readonly property var b: root.held && root.frame >= 0 ? root.pos[root.held] : null
        readonly property real way: b && root.frame >= 0 ? (b.x - drag.fromX) * (modelData.left ? -1 : 1) / root.far : 0
        text: Look.t(modelData.k); size: 17; bold: 700; z: 200
        color: modelData.left ? Look.yellow : Look.green
        opacity: Math.max(0, Math.min(1, way))
        x: modelData.left ? Look.px(6) : field.width - width - Look.px(6)
        y: b && root.frame >= 0 ? Math.max(0, Math.min(field.height - height, b.y - height / 2)) : 0
      }
    }
    Repeater {
      model: ScriptModel { values: root.sim.map(function (b) { return b.id }) }
      delegate: Rectangle {
        id: bub
        required property string modelData
        readonly property var t: Store.task[modelData] || Store.none
        readonly property color c: Look.ink(Store.section(t.sectionId).color)
        readonly property var b: root.frame >= 0 && root.pos[modelData] || { x: 0, y: 0, r: 20, vx: 0, vy: 0 }
        readonly property bool mine: root.held === modelData
        readonly property bool late: K.isLate(t, Store.today, Store.clock)
        width: b.r * 2; height: width; radius: width / 2
        // the same objects move on every frame, so each frame reads them again
        x: (root.frame, b.x - b.r); y: (root.frame, b.y - b.r); z: mine ? 100 : 0
        color: Look.mix(c, Look.card, mine || drag.over === modelData ? 0.62 : 0.44)
        border.width: late ? 2 : 1.2
        border.color: late ? Look.red : Look.mix(c, Look.card, 0.85)
        Accessible.role: Accessible.Button
        Accessible.name: t.title
        transform: Scale {
          readonly property real v: root.frame >= 0 && Store.set.feel === "jelly" ? Math.min(0.12, Math.abs(bub.b.vx) * 0.02 + Math.abs(bub.b.vy) * 0.02) : 0
          origin.x: bub.width / 2; origin.y: bub.height / 2
          xScale: 1 + (root.frame >= 0 && Math.abs(bub.b.vx) > Math.abs(bub.b.vy) ? v : -v); yScale: 2 - xScale
        }
        T {
          anchors.centerIn: parent
          width: parent.width * 0.8; height: Math.min(implicitHeight, parent.height * 0.74)
          text: bub.t.title; bold: 600; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter; lineHeight: 0.98
          font.pixelSize: Math.max(10, Math.min(Look.px(18), bub.b.r * 0.27)); size: 1
          maximumLineCount: bub.b.r > Look.px(44) ? 4 : 3
        }
      }
    }
    MouseArea {
      id: drag
      anchors.fill: parent
      hoverEnabled: true
      property string over: ""
      property real fromX: 0
      property real fromY: 0
      property real dx: 0
      property real dy: 0
      property bool moved: false
      cursorShape: over ? Qt.PointingHandCursor : Qt.ArrowCursor
      function at(x, y) { for (var i = 0; i < root.sim.length; i++) { var b = root.sim[i]; if ((b.x - x) * (b.x - x) + (b.y - y) * (b.y - y) < b.r * b.r) return b } return null }
      onPressed: function (m) { var b = at(m.x, m.y); if (!b) { m.accepted = false; return } fromX = b.x; fromY = b.y; dx = m.x - b.x; dy = m.y - b.y; moved = false; root.held = b.id }
      onPositionChanged: function (m) {
        var b = root.held ? root.pos[root.held] : null
        if (!b) { var o = at(m.x, m.y); over = o ? o.id : ""; return }
        if (Math.abs(m.x - dx - fromX) + Math.abs(m.y - dy - fromY) > 5) moved = true
        if (moved) { b.x = m.x - dx; b.y = Math.max(0, Math.min(field.height, m.y - dy)); root.frame++ }
      }
      onReleased: finish()
      onCanceled: root.held = ""
      onExited: over = ""
      function finish() {
        var id = root.held, b = root.pos[id]
        root.held = ""; root.still = 0
        if (!b) return
        if (!moved) Nav.task(id)
        else if (b.x - fromX > root.far) Store.setDone(id, true)
        else if (b.x - fromX < -root.far) Store.later(id)
      }
    }
  }
}
