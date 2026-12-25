import QtQuick
import Quickshell
import qs.Commons
import "Kept.js" as K

// The phone app's bubbles: throw them, push them to the right side to finish, to the left for tomorrow, click to open.
Item {
  id: root
  property var tasks: []
  property var sim: []
  property var pos: ({})
  property int frame: 0
  property string held: ""
  property var target: null
  property string popping: ""
  property double now: 0
  property string feel: Store.set.feel
  property string by: Store.set.bubbles
  // Moving is what this view is, not decoration: it has its own switch and does not follow the one for window animations
  // (a computer with those off had bubbles that stood still unless held, 2026-12-25).
  readonly property bool moves: Store.set.float !== false
  onMovesChanged: { if (moves) K.stir(sim); else rest(); frame++ }
  // the same tasks keep their bubbles, wherever those are flying
  function build() {
    if (field.width < 50 || field.height < 50) return
    var next = K.bubbles(tasks.slice(0, 70), by, Store.today, field.width, field.height, pos), m = {}
    next.forEach(function (b) { m[b.id] = b })
    sim = next; pos = m
    if (held && !m[held]) held = ""
    if (!moves) rest()
    frame++
  }
  // animations are off: they are simply in place
  function rest() { for (var i = 0; i < 400; i++) K.drift(sim, field.width, field.height, feel, held, target, 0, 1) }
  onTasksChanged: build()
  onByChanged: build()
  // a little stir, so the new feel shows at once
  onFeelChanged: { K.stir(sim); if (!moves) rest(); frame++ }
  FrameAnimation {
    running: Store.open && root.sim.length > 0 && (root.moves || root.held !== "")
    onTriggered: {
      var f = Math.min(3, frameTime * 60)
      root.now += frameTime * 1000
      K.drift(root.sim, field.width, field.height, root.feel, root.held, root.target, root.now, f)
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
    // the two sides glow while one is held, brighter as it comes near, and then say what they do
    Repeater {
      model: [{ k: "tomorrow", left: true }, { k: "done", left: false }]
      delegate: Item {
        id: side
        required property var modelData
        readonly property color c: modelData.left ? Look.yellow : Look.green
        readonly property real near: modelData.left ? hand.nearLeft : hand.nearRight
        x: modelData.left ? -Look.px(16) : field.width - width + Look.px(16); width: Math.min(170, field.width * 0.34); height: field.height; z: -1
        opacity: root.held !== "" && hand.moved ? 1 : 0; visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Style.duration(180) } }
        Rectangle {
          anchors.fill: parent; opacity: 0.35 + 0.65 * side.near
          gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(side.c, side.modelData.left ? 0.3 : 0) }
            GradientStop { position: 1; color: Qt.alpha(side.c, side.modelData.left ? 0 : 0.3) }
          }
        }
        Rectangle {
          readonly property real above: hand.y0 - hand.r0 - 34
          parent: field; z: 110; visible: side.visible && opacity > 0
          x: side.modelData.left ? Look.px(8) : field.width - width - Look.px(8)
          y: Math.max(0, Math.min(field.height - height, (above > 6 ? above : hand.y0 + hand.r0 + 34) - height / 2))
          width: word.implicitWidth + Look.px(26); height: Look.px(34); radius: height / 2
          color: side.near === 1 ? side.c : Look.card; opacity: side.near > 0.3 ? 1 : 0; scale: side.near === 1 ? 1.12 : 1
          Behavior on opacity { NumberAnimation { duration: Style.duration(120) } }
          Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
          T { id: word; anchors.centerIn: parent; text: Look.t(side.modelData.k); size: 15; bold: 700; color: side.near === 1 ? Look.on(side.c) : side.c }
        }
      }
    }
    Repeater {
      model: ScriptModel { values: root.sim.map(function (b) { return b.id }) }
      delegate: Item {
        id: bub
        required property string modelData
        readonly property var t: Store.task[modelData] || Store.none
        readonly property color c: Look.ink(Store.section(t.sectionId).color)
        readonly property var b: root.pos[modelData] || { x: 0, y: 0, r: 0, k: 0, a: 0 }
        // the same objects move on every frame, so each frame reads them again
        readonly property real r: (root.frame, b.r)
        readonly property real k: (root.frame, b.k)
        readonly property real angle: (root.frame, b.a * 180 / Math.PI)
        readonly property bool mine: root.held === modelData
        readonly property bool pop: root.popping === modelData
        readonly property bool late: K.isLate(t, Store.today, Store.clock)
        x: (root.frame, b.x - b.r); y: (root.frame, b.y - b.r); z: mine ? 100 : 0
        width: r * 2; height: width
        scale: pop ? 1.35 : mine ? 1.08 : 1; opacity: pop ? 0 : 1
        Behavior on scale { NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Style.duration(180) } }
        Accessible.role: Accessible.Button
        Accessible.name: t.title
        // only the skin is squeezed, the words stay readable
        Rectangle {
          anchors.fill: parent; radius: width / 2; antialiasing: true
          color: Look.mix(bub.c, Look.card, bub.mine || hand.over === bub.modelData ? 0.62 : 0.44)
          border.width: bub.late ? 2 : 1.2
          border.color: bub.late ? Look.red : Look.mix(bub.c, Look.card, 0.85)
          transform: [
            Rotation { origin.x: bub.r; origin.y: bub.r; angle: -bub.angle },
            Scale { origin.x: bub.r; origin.y: bub.r; xScale: 1 + bub.k; yScale: 1 - bub.k },
            Rotation { origin.x: bub.r; origin.y: bub.r; angle: bub.angle }
          ]
        }
        T {
          readonly property real full: bub.b.tr || 20
          anchors.centerIn: parent
          width: full * 1.6; height: Math.min(implicitHeight, full * 1.48); scale: Math.min(1, bub.r / full)
          text: bub.t.title; bold: 600; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter; lineHeight: 0.98
          font.pixelSize: Math.max(10, Math.min(Look.px(18), full * 0.27)); size: 1
          maximumLineCount: full > Look.px(44) ? 4 : 3
        }
      }
    }
    // the splash of one that is done
    Item {
      id: splash
      property real way: 1
      property real r: 0
      property color c: Look.green
      visible: way < 1; z: 120
      function at(b, color) { x = b.x; y = b.y; r = b.r; c = color; if (root.moves) burst.restart() }
      NumberAnimation { id: burst; target: splash; property: "way"; from: 0; to: 1; duration: Style.duration(290); easing.type: Easing.OutCubic }
      Repeater {
        model: 14
        delegate: Rectangle {
          required property int index
          readonly property real far: splash.r + 25 + (index * 37 % 45)
          readonly property real turn: index / 14 * Math.PI * 2 + (index * 13 % 10) / 33
          width: 5 + index * 5 % 8; height: width; radius: width / 2; color: splash.c
          x: Math.cos(turn) * far * splash.way - width / 2; y: Math.sin(turn) * far * splash.way - height / 2
          opacity: 1 - splash.way; scale: 1 - 0.8 * splash.way
        }
      }
    }
    Timer { id: gone; interval: Style.duration(200) + 1; onTriggered: { var id = root.popping; root.popping = ""; Store.setDone(id, true) } }
    MouseArea {
      id: hand
      anchors.fill: parent
      hoverEnabled: true
      preventStealing: true
      property string over: ""
      property bool moved: false
      property real sx: 0
      property real sy: 0
      property real minX: 0
      property real maxX: 0
      property real y0: 0
      property real r0: 0
      property real nearLeft: 0
      property real nearRight: 0
      property var trail: []
      cursorShape: root.held ? Qt.ClosedHandCursor : over ? Qt.PointingHandCursor : Qt.ArrowCursor
      function at(x, y) { for (var i = root.sim.length - 1; i >= 0; i--) { var b = root.sim[i]; if ((b.x - x) * (b.x - x) + (b.y - y) * (b.y - y) < b.r * b.r) return b } return null }
      onPressed: function (m) {
        var b = at(m.x, m.y)
        if (!b || root.popping) { m.accepted = false; return }
        sx = m.x; sy = m.y; minX = maxX = m.x; moved = false; trail = []; nearLeft = nearRight = 0
        b.vx = b.vy = 0; root.target = null; root.held = b.id
      }
      onPositionChanged: function (m) {
        var b = root.held ? root.pos[root.held] : null
        if (!b) { var o = at(m.x, m.y); over = o ? o.id : ""; return }
        if (!moved && Math.hypot(m.x - sx, m.y - sy) < 6) return
        moved = true
        minX = Math.min(minX, m.x); maxX = Math.max(maxX, m.x); y0 = m.y; r0 = b.r
        nearLeft = K.nearness(m.x, maxX - m.x); nearRight = K.nearness(width - m.x, m.x - minX)
        root.target = { x: m.x, y: m.y }
        var t = Date.now()
        trail = trail.concat([{ x: m.x, y: m.y, at: t }]).filter(function (q) { return t - q.at < 90 })
      }
      onReleased: {
        var id = root.held, b = root.pos[id]
        root.held = ""; root.target = null
        if (!b) return
        if (!moved) return Nav.task(id)
        if (nearRight === 1) {
          root.popping = id; splash.at(b, Look.ink(Store.section(b.s).color)); K.shockwave(root.sim, b, root.feel); gone.restart()
        } else if (nearLeft === 1) {
          Store.later(id); K.shockwave(root.sim, b, root.feel)
          b.vx = 13; b.vy = -4 // hop back into the field
        } else K.fling(b, trail, root.feel, Date.now())
        if (!root.moves) root.rest()
        root.frame++
      }
      onCanceled: { root.held = ""; root.target = null }
      onExited: over = ""
    }
  }
}
