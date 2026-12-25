import QtQuick
import "Kept.js" as K
import "Icons.js" as Icons

Item {
  id: root
  readonly property var board: Store.rows.boards[Store.set.board] || Store.boards[0] || null
  readonly property var goals: Store.goals
  readonly property string how: Store.set.vision
  property string picked: "" // the piece you clicked
  property string adding: "" // text, sticker, goal
  function add(p) {
    var b = board
    if (!b) { b = { id: K.uid(), name: Store.today.slice(0, 4), tagline: "", backdrop: "dots", order: 0, createdAt: Date.now() }; Store.put("boards", b) }
    var z = Store.list("items").reduce(function (m, i) { return i.boardId === b.id ? Math.max(m, i.z + 1) : m }, 1)
    var top = view.item && view.item.contentY !== undefined ? view.item.contentY / view.item.k : 0
    var it = K.assign({ id: K.uid(), boardId: b.id, x: 180 - p.w / 2 + (Math.random() - 0.5) * 40, y: top + 120 + (Math.random() - 0.5) * 40, rot: Math.round((Math.random() - 0.5) * 8), z: z }, p)
    Store.put("items", it); picked = it.id; adding = ""
  }
  Head {
    id: head
    small: root.board && root.how === "board" ? root.board.tagline || root.board.name : Look.tn("goals", root.goals.length)
    title: Look.t("page.vision")
    Btn { visible: Store.boards.length > 1 && root.how === "board"; label: root.board ? root.board.name : ""; tip: Look.t("board.next"); onClicked: { var i = Store.boards.indexOf(root.board); root.picked = ""; Store.change({ board: Store.boards[(i + 1) % Store.boards.length].id }) } }
    Seg { value: root.how; model: ["board", "goals"].map(function (k) { return { k: k, label: Look.t("vision." + k) } }); onPicked: function (k) { Nav.quiet = false; Store.change({ vision: k }) } }
  }
  Loader { id: view; anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom } sourceComponent: root.how === "board" ? boardC : goalsC }

  Component {
    id: boardC
    Item {
      id: stage
      readonly property real k: width / 360
      readonly property alias contentY: flick.contentY
      readonly property var pieces: root.board ? Store.list("items").filter(function (i) { return i.boardId === root.board.id }).sort(function (a, b) { return a.z - b.z }) : []
      readonly property string bd: root.board ? root.board.backdrop : "dots"
      readonly property bool night: ["dark", "night", "walnut"].indexOf(bd) >= 0 || (["dots", "grid"].indexOf(bd) >= 0 && Look.dark)
      Rectangle {
        anchors.fill: parent; radius: Look.r(16); clip: true
        color: ({ paper: "#f4efe4", cork: "#c9a271", dark: "#15161a", night: "#2b2749", blush: "#fad2e1", sky: "#dfe6ff" })[stage.bd] || Look.mix(Look.bg, Look.card, 0.5)
        gradient: ({ night: ng, sky: sg, blush: bg })[stage.bd] || null
        Gradient { id: ng; GradientStop { position: 0; color: "#1b2440" } GradientStop { position: 0.7; color: "#3a2a55" } GradientStop { position: 1; color: "#5a3650" } }
        Gradient { id: sg; GradientStop { position: 0; color: "#cfe3ff" } GradientStop { position: 0.6; color: "#f5e8ff" } GradientStop { position: 1; color: "#fff4e6" } }
        Gradient { id: bg; GradientStop { position: 0; color: "#fde2e4" } GradientStop { position: 0.4; color: "#fad2e1" } GradientStop { position: 1; color: "#e2ece9" } }
        Image { visible: ["dots", "grid"].indexOf(stage.bd) >= 0; anchors.fill: parent; fillMode: Image.Tile; sourceSize: Qt.size(22, 22); opacity: 0.16; source: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22">' + (stage.bd === "grid" ? '<path d="M0 .5H22M.5 0V22" stroke="' + Look.fg + '"/>' : '<circle cx="11" cy="11" r="1.4" fill="' + Look.fg + '"/>') + '</svg>') }
        Image { visible: source != ""; anchors.fill: parent; fillMode: Image.Tile; source: stage.bd === "oak" || stage.bd === "walnut" ? Qt.resolvedUrl("art/" + stage.bd + ".jpg") : "" }
      }
      Flickable {
        id: flick
        anchors.fill: parent; clip: true; boundsBehavior: Flickable.StopAtBounds
        contentHeight: Math.max(height, stage.pieces.reduce(function (m, i) { return Math.max(m, (i.y + i.h) * stage.k) }, 0) + Look.px(90))
        MouseArea { width: parent.width; height: flick.contentHeight; onClicked: root.picked = "" }
        Repeater {
          model: stage.pieces
          delegate: Item {
            id: pc
            required property var modelData
            readonly property var i: modelData
            readonly property bool on: root.picked === i.id
            property real dx: 0
            property real dy: 0
            property real grow: 1
            x: i.x * stage.k + dx; y: i.y * stage.k + dy; width: i.w * stage.k; height: i.h * stage.k
            rotation: i.rot; scale: grow
            Piece { anchors.fill: parent; it: pc.i; k: stage.k; ink: stage.night ? "#f3f1ec" : "#1b1d22" }
            Rectangle { visible: pc.on; anchors.fill: parent; anchors.margins: -4; color: "transparent"; border.width: 2; border.color: Look.accent; radius: 6 }
            Accessible.role: Accessible.Graphic; Accessible.name: pc.i.text || pc.i.kind
            MouseArea {
              id: pm
              anchors.fill: parent; preventStealing: true; hoverEnabled: true; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
              property point p0
              property bool moved: false
              onPressed: function (m) { p0 = mapToItem(flick.contentItem, m.x, m.y); moved = false; root.picked = pc.i.id }
              onPositionChanged: function (m) { if (!pressed) return; var p = mapToItem(flick.contentItem, m.x, m.y); if (Math.abs(p.x - p0.x) + Math.abs(p.y - p0.y) > 4) moved = true; if (moved) { pc.dx = p.x - p0.x; pc.dy = p.y - p0.y } }
              onReleased: { if (!moved) return; var w = pc.i.w, n = K.assign(pc.i, { x: Math.max(20 - w, Math.min(340, pc.i.x + pc.dx / stage.k)), y: Math.max(-20, pc.i.y + pc.dy / stage.k) }); Store.put("items", n) }
              onDoubleClicked: if (pc.i.goalId) Store.change({ vision: "goals" })
            }
            Rectangle {
              visible: pc.on; width: Look.px(18); height: width; radius: width / 2; color: Look.accent; border.width: 2; border.color: "#ffffff"; x: parent.width - width / 2; y: parent.height - height / 2
              MouseArea {
                anchors.fill: parent; anchors.margins: -6; preventStealing: true; cursorShape: Qt.SizeFDiagCursor
                property real d0: 1
                function far(m) { var p = mapToItem(flick.contentItem, m.x, m.y); return Math.hypot(p.x - pc.x - pc.width / 2, p.y - pc.y - pc.height / 2) }
                onPressed: function (m) { d0 = Math.max(4, far(m)) }
                onPositionChanged: function (m) { if (pressed) pc.grow = Math.max(24 / Math.max(pc.i.w, pc.i.h), Math.min(500 / Math.max(pc.i.w, pc.i.h), far(m) / d0)) }
                onReleased: { var g = pc.grow, i = pc.i, p = { w: i.w * g, h: i.h * g, x: i.x + i.w * (1 - g) / 2, y: i.y + i.h * (1 - g) / 2 }; if (i.kind === "draw") return pc.grow = 1; if (Math.abs(g - 1) > 0.01) Store.put("items", K.assign(i, p)); else pc.grow = 1 }
              }
            }
          }
        }
        Blank { visible: !stage.pieces.length; anchors.horizontalCenter: parent.horizontalCenter; y: flick.height * 0.36; width: parent.width - Look.px(80); title: Look.t("board.empty"); text: Look.t("board.emptyText") }
      }
      // what you are adding
      Rectangle {
        visible: root.adding !== ""
        anchors { left: parent.left; right: parent.right; bottom: tools.top; margins: Look.px(8) }
        height: opts.implicitHeight + Look.px(24); radius: Look.r(18); color: Look.mix(Look.fg, Look.card, 0.1)
        MouseArea { anchors.fill: parent }
        Column {
          id: opts
          x: Look.px(12); y: Look.px(12); width: parent.width - 2 * x; spacing: Look.px(10)
          Row {
            visible: root.adding === "text"; width: parent.width; spacing: Look.px(6)
            property string font: "hand"
            id: tx
            function put() { var t = words.text.trim(); if (!t) return; var l = t.split("\n"), long = l.reduce(function (m, x) { return Math.max(m, x.length) }, 1), h = 34 * l.length; root.add({ kind: "text", text: t, font: font, color: "ink", w: Math.min(330, long * (font === "hand" ? 14 : 18) + (font === "sticker" ? 40 : 8)), h: h }); words.text = "" }
            Field { id: words; width: parent.width - fonts.width - ok.width - 2 * parent.spacing; hint: Look.t("board.text"); max: 200; onSent: tx.put() }
            Btn { id: fonts; readonly property var all: ["hand", "serif", "sans", "sticker"]; label: Look.t("font." + tx.font); implicitHeight: Look.px(40); onClicked: tx.font = all[(all.indexOf(tx.font) + 1) % 4] }
            Btn { id: ok; kind: "solid"; icon: "check"; tip: Look.t("add"); implicitHeight: Look.px(40); onClicked: tx.put() }
          }
          Flow { visible: root.adding === "sticker"; width: parent.width; spacing: Look.px(2); Repeater { model: Icons.STICKERS; delegate: Btn { required property string modelData; required property int index; kind: "icon"; iconKind: "section"; icon: modelData; iconSize: 24; implicitHeight: Look.px(42); ink: Look.ink(K.PALETTE[index % 10]); tip: ""; Accessible.name: modelData; onClicked: root.add({ kind: "sticker", icon: modelData, color: K.PALETTE[index % 10], w: 60, h: 60 }) } } }
          Flow { visible: root.adding === "goal"; width: parent.width; spacing: Look.px(6); Repeater { model: root.goals; delegate: Btn { required property var modelData; label: modelData.title; onClicked: root.add({ kind: "goal", goalId: modelData.id, layout: "ring", w: 130, h: 130 }) } } Btn { icon: "plus"; label: Look.t("goal.new"); onClicked: { root.adding = ""; Store.change({ vision: "goals" }) } } }
        }
      }
      Rectangle {
        id: tools
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(12) }
        width: tr.implicitWidth + Look.px(14); height: Look.px(46); radius: height / 2; color: Look.mix(Look.fg, Look.card, 0.1)
        Row {
          id: tr
          anchors.centerIn: parent; spacing: Look.px(2)
          readonly property var it: root.picked ? Store.rows.items[root.picked] || null : null
          Btn { kind: "icon"; icon: "image"; tip: Look.t("board.picture"); enabled: !Store.working; onClicked: Store.picture(function (p) { var id = K.uid(), h = 180 * p.h / p.w; Store.put("images", { id: id, w: p.w, h: p.h, createdAt: Date.now(), url: p.url }, p.fileId); root.add({ kind: "photo", imageId: id, shape: "rounded", w: h > 260 ? 260 / h * 180 : 180, h: Math.min(260, h) }) }) }
          Btn { kind: "icon"; icon: "type"; tip: Look.t("board.addText"); on: root.adding === "text"; onClicked: { root.adding = on ? "" : "text"; if (root.adding) words.focusIt() } }
          Btn { kind: "icon"; icon: "smile"; tip: Look.t("board.addSticker"); on: root.adding === "sticker"; onClicked: root.adding = on ? "" : "sticker" }
          Btn { kind: "icon"; icon: "target"; tip: Look.t("board.addGoal"); on: root.adding === "goal"; onClicked: root.adding = on ? "" : "goal" }
          Rectangle { visible: !!tr.it; width: 1; height: Look.px(22); color: Look.line; anchors.verticalCenter: parent.verticalCenter }
          Btn { visible: !!tr.it; kind: "icon"; icon: "repeat"; tip: Look.t("board.tilt"); onClicked: Store.put("items", K.assign(tr.it, { rot: tr.it.rot >= 9 ? -9 : tr.it.rot + 3 })) }
          Btn { visible: !!tr.it; kind: "icon"; icon: "front"; tip: Look.t("board.front"); onClicked: Store.put("items", K.assign(tr.it, { z: stage.pieces[stage.pieces.length - 1].z + 1 })) }
          Btn { visible: !!tr.it; kind: "icon"; icon: "trash"; tip: Look.t("board.remove"); onClicked: { Store.away("items", tr.it.id, "deleted", tr.it.text || Look.t("piece." + tr.it.kind)); root.picked = "" } }
        }
      }
    }
  }
  Component {
    id: goalsC
    Scroll {
      id: gs
      property bool making: false
      property string open: ""
      spacing: Look.px(8)
      Blank { visible: !root.goals.length && !gs.making; width: parent.width; topPadding: Look.px(50); bottomPadding: Look.px(16); title: Look.t("goals.none"); text: Look.t("goals.noneText") }
      Repeater {
        model: root.goals
        delegate: Rectangle {
          id: g
          required property var modelData
          readonly property var p: K.goalOf(modelData, Store.tasks)
          readonly property bool up: gs.open === modelData.id
          readonly property real step: !modelData.target ? 1 : modelData.target >= 1000 ? Math.pow(10, Math.floor(Math.log10(modelData.target)) - 1) : modelData.target >= 100 ? 10 : 1
          width: parent.width; height: Look.px(84) + (up ? gf.implicitHeight + Look.px(14) : 0); radius: Look.r(18); color: Look.mix(modelData.color, Look.card, gm.containsMouse || up ? 0.3 : 0.2)
          MouseArea { id: gm; width: parent.width; height: Look.px(84); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: gs.open = g.up ? "" : g.modelData.id }
          Ring { id: rg; x: Look.px(14); y: Look.px(14); width: Look.px(56); height: width; v: g.p.v; c: Look.ink(g.modelData.color); T { anchors.centerIn: parent; text: Math.round(g.p.v * 100) + "%"; size: 13; bold: 700 } }
          Column {
            anchors { left: rg.right; leftMargin: Look.px(14); right: plus.left; rightMargin: Look.px(10) } y: Look.px(21)
            T { width: parent.width; text: g.modelData.title; size: 16.5; bold: 700 }
            T { width: parent.width; size: 13.5; color: Look.sub; text: g.p.linked ? Look.t("goal.tasks").arg(Look.n(g.p.a)).arg(Look.n(g.p.b)) : g.modelData.target ? Look.t("goal.of").arg(Look.n(g.modelData.current)).arg(Look.n(g.modelData.target)).arg(g.modelData.unit) : Look.t("goal.open") }
          }
          Btn { id: plus; visible: !g.p.linked && !!g.modelData.target; anchors { right: parent.right; rightMargin: Look.px(14) } y: Look.px(25); label: "+" + Look.n(g.step); tip: Look.t("goal.add").arg(Look.n(g.step)); onClicked: Store.put("goals", K.assign(g.modelData, { current: g.modelData.current + g.step })) }
          GoalForm { id: gf; visible: g.up; x: Look.px(14); y: Look.px(84); width: parent.width - 2 * x; goal: g.modelData; onDone: gs.open = "" }
        }
      }
      GoalForm { visible: gs.making; board: root.board ? root.board.id : ""; onDone: gs.making = false }
      Btn { visible: !gs.making; icon: "plus"; label: Look.t("goal.new"); onClicked: gs.making = true }
    }
  }
}
