import QtQuick
import qs.Commons
import "Kept.js" as K

// The wallet: the card you are on, and the rest of them waiting below. Click one to pull it up.
FocusScope {
  id: root
  signal closed()
  readonly property bool on: Store.phase === "on" || (Store.phase === "wait" && Store.sections.length > 0)
  readonly property bool form: Nav.page === "new" || Nav.page === "task"
  readonly property var names: ({ today: "home", upcoming: "cal", sections: "layers", people: "people", vision: "vision", progress: "chart" })
  readonly property var below: Nav.cards.filter(function (c) { return c !== Nav.card || root.form })
  function stat(k) {
    if (k === "today") return Store.due.length ? Look.tn("stat.left", Store.due.length) : Look.t("stat.clear")
    if (k === "upcoming") return Look.tn("stat.week", Store.todo.filter(function (t) { return t.due && t.due > Store.today && t.due <= K.addDays(Store.today, 7) }).length)
    if (k === "sections") return Look.tn("open", Store.todo.length)
    if (k === "people") return Store.unread ? Look.tn("messages.new", Store.unread) : Look.tn("people", Store.people.length)
    if (k === "vision") { var g = Store.goals[0]; return g ? Look.t("stat.goal").arg(Math.round(K.goalOf(g, Store.tasks).v * 100)).arg(g.title) : Look.t("stat.dream") }
    return Look.tn("stat.done", K.stats(Store.tasks, Store.today, Store.first).week)
  }

  Keys.onPressed: function (e) {
    if (e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
    e.accepted = true
    Nav.quiet = true
    var n = "1234567890".indexOf(e.text)
    if (e.key === Qt.Key_Escape) {
      var at = root.Window.activeFocusItem
      if (at && "cursorPosition" in at && !root.form && Nav.page !== "search") return root.forceActiveFocus()
      if (Nav.field) Nav.field = ""
      else if (Nav.back.length || root.form) Nav.leave()
      else root.closed()
    } else if (!root.on) e.accepted = false
    else if (Nav.page === "people" && (e.key === Qt.Key_Return || e.key === Qt.Key_M)) Nav.typing()
    else if (e.key === Qt.Key_N) Nav.create()
    else if (e.key === Qt.Key_V) Nav.nextView(e.modifiers & Qt.ShiftModifier ? -1 : 1)
    else if (e.key === Qt.Key_Z) Store.undo(0)
    else if (e.text === "/") { Nav.go("search"); Nav.typing() }
    else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) { var x = card.nextItemInFocusChain(true); if (x) x.forceActiveFocus() }
    else if (e.text && n >= 0) Nav.go(Nav.cards.concat(Nav.tools)[n])
    else e.accepted = false
  }
  Connections { target: Nav; function onPageChanged() { if (["new", "search"].indexOf(Nav.page) < 0) root.forceActiveFocus() } }

  Rectangle { anchors.fill: parent; color: Look.deck }
  MouseArea { anchors.fill: parent; onPressed: { Nav.quiet = false; root.forceActiveFocus() } }
  // any click means the next move may be seen
  TapHandler { gesturePolicy: TapHandler.DragThreshold; onPressedChanged: if (pressed) Nav.quiet = false }

  Item {
    id: top
    anchors { left: parent.left; right: parent.right; top: parent.top; margins: Look.px(10) }
    height: Look.px(46)
    Ic { kind: "mark"; size: 26; x: Look.px(10); anchors.verticalCenter: parent.verticalCenter; color: Look.accent }
    T { visible: root.on && Store.offline; x: Look.px(48); anchors.verticalCenter: parent.verticalCenter; text: Look.t("offline"); size: 13; color: Look.sub }
    Row {
      visible: root.on
      anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: Look.px(3)
      Btn { visible: !!Store.timer; anchors.verticalCenter: parent.verticalCenter; label: When.left(Store.left); icon: "clock"; onClicked: Nav.go("timer") }
      Repeater { model: [["timer", "clock"], ["history", "undo"], ["search", "search"], ["settings", "gear"]]; delegate: Btn { required property var modelData; visible: modelData[0] !== "timer" || !Store.timer; anchors.verticalCenter: parent.verticalCenter; kind: "icon"; icon: modelData[1]; tip: Look.t("page." + modelData[0]); on: Nav.page === modelData[0]; onClicked: on ? Nav.leave() : Nav.go(modelData[0]) } }
      Item { width: Look.px(4); height: 1 }
      Btn { kind: "solid"; icon: "plus"; label: Look.t("new.title"); anchors.verticalCenter: parent.verticalCenter; onClicked: Nav.create() }
    }
  }

  Rectangle {
    id: card
    anchors { left: parent.left; right: parent.right; top: top.bottom; bottom: parent.bottom; leftMargin: Look.px(10); rightMargin: Look.px(10); topMargin: Look.px(6); bottomMargin: root.on ? stack.height + Look.px(10) - Look.px(20) : Look.px(10) }
    radius: Look.r(22); color: Look.card
    Behavior on color { enabled: !Nav.quiet; ColorAnimation { duration: Style.duration(160) } }
    Loader {
      id: page
      anchors { fill: parent; margins: Look.px(16); topMargin: Look.px(18); bottomMargin: root.on ? Look.px(34) : Look.px(16) }
      sourceComponent: !root.on ? (Store.phase === "start" ? null : connect) : ({ today: today, upcoming: upcoming, sections: sections, section: section, people: people, vision: vision, progress: progress, timer: timer, history: history, search: search, settings: settings, "new": form, task: form })[Nav.page] || today
      // the page comes up with its card
      onLoaded: if (!Nav.quiet && Store.open) { rise.restart() } else { rise.stop(); shift.y = 0; opacity = 1 }
      transform: Translate { id: shift }
    }
    ParallelAnimation {
      id: rise
      NumberAnimation { target: shift; property: "y"; from: Look.px(22); to: 0; duration: Style.duration(190); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
      NumberAnimation { target: page; property: "opacity"; from: 0; to: 1; duration: Style.duration(150) }
    }
  }
  Component { id: connect; Connect {} }
  Component { id: today; Today {} }
  Component { id: upcoming; Upcoming {} }
  Component { id: sections; Sections {} }
  Component { id: section; Section {} }
  Component { id: people; People {} }
  Component { id: vision; Vision {} }
  Component { id: progress; Progress {} }
  Component { id: timer; TimerPage {} }
  Component { id: history; History {} }
  Component { id: search; Search {} }
  Component { id: settings; Settings {} }
  Component { id: form; TaskForm {} }

  Item {
    id: stack
    visible: root.on
    readonly property real step: Look.px(root.form ? 11 : 34)
    readonly property int n: root.below.length
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Look.px(10) }
    height: step * (n - 1) + Look.px(root.form ? 34 : 49)
    Behavior on height { enabled: !Nav.quiet; NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic } }
    Repeater {
      model: root.below
      delegate: Rectangle {
        id: tab
        required property string modelData
        required property int index
        readonly property bool last: index === stack.n - 1
        readonly property bool hot: tm.containsMouse || activeFocus
        width: stack.width; height: stack.height - index * stack.step + (hot ? Look.px(6) : 0)
        y: index * stack.step - (hot ? Look.px(6) : 0)
        Behavior on y { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
        radius: Look.r(20)
        color: Look.mix(Look.pageColor[modelData], Look.bg, hot ? 0.58 : 0.48)
        border.width: 1.5; border.color: Look.mix(Look.deck, color, 0.75)
        activeFocusOnTab: true
        Keys.onReturnPressed: go()
        Accessible.role: Accessible.PageTab; Accessible.name: Look.t("page." + modelData) + ", " + root.stat(modelData)
        function go() { if (Nav.page === "new") Nav.back = []; Nav.set(modelData) }
        Item {
          opacity: !root.form || tab.last ? 1 : 0; width: parent.width; height: Look.px(root.form ? 34 : tab.last ? 49 : 34)
          Ic { id: ti; x: Look.px(19); anchors.verticalCenter: parent.verticalCenter; name: root.names[tab.modelData]; size: 19 }
          T { anchors { left: ti.right; leftMargin: Look.px(11); verticalCenter: parent.verticalCenter } text: Look.t("page." + tab.modelData); size: 16; bold: 700 }
          T { anchors { right: parent.right; rightMargin: Look.px(18); verticalCenter: parent.verticalCenter } width: Math.min(implicitWidth, parent.width * 0.55); text: root.stat(tab.modelData); size: 14 }
        }
        MouseArea { id: tm; width: parent.width; height: tab.last ? parent.height : stack.step + Look.px(6); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Nav.quiet = false; tab.go() } }
      }
    }
  }

  // what just happened, and a way back
  Rectangle {
    id: toast
    readonly property var t: Store.toast || Store.working && { text: Look.t("working." + Store.working) } || null
    property string words: ""
    property bool undo: false
    onTChanged: if (t) { words = t.text; undo = !!t.undo }
    anchors.horizontalCenter: parent.horizontalCenter
    y: card.y + card.height - height - Look.px(root.form ? 84 : ["people", "vision", "timer"].indexOf(Nav.page) >= 0 ? 96 : 34)
    width: Math.min(root.width - Look.px(60), tt.implicitWidth + Look.px(undo ? 106 : 36)); height: Look.px(44); radius: height / 2
    color: Look.fg; opacity: t ? 1 : 0; visible: opacity > 0; scale: t ? 1 : 0.97
    Behavior on opacity { NumberAnimation { duration: Style.duration(140) } }
    Behavior on scale { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
    T { id: tt; x: Look.px(18); anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, parent.width - Look.px(toast.undo ? 100 : 34)); text: toast.words; size: 14; bold: 600; color: Look.bg }
    Btn { visible: toast.undo; kind: "plain"; anchors { right: parent.right; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter } implicitHeight: Look.px(32); label: Look.t("undo"); ink: Look.dark ? Look.mix(Look.accent, "#000000", 0.6) : Look.mix(Look.accent, "#ffffff", 0.7); onClicked: Store.undo(0) }
  }
  // the label of whatever the pointer rests on
  Timer { id: tipWait; interval: 450; running: !!Look.tipItem; onTriggered: tip.show() }
  Connections { target: Look; function onTipItemChanged() { tip.visible = false } }
  Rectangle {
    id: tip
    visible: false; z: 50
    width: tl.implicitWidth + Look.px(18); height: Look.px(28); radius: Look.r(9); color: Look.fg
    function show() { var i = Look.tipItem; if (!i) return; var p = i.mapToItem(root, i.width / 2, i.height); x = Math.max(6, Math.min(root.width - width - 6, p.x - width / 2)); y = p.y + 6 + height > root.height ? p.y - i.height - height - 6 : p.y + 6; visible = true }
    T { id: tl; anchors.centerIn: parent; text: Look.tipText; size: 12.5; bold: 600; color: Look.bg }
  }
}
