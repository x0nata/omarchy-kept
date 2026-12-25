import QtQuick
import Quickshell
import qs.Commons
import qs.Ui
import "Kept.js" as K

// Kept in the bar: its mark and what is left today. A click opens the wallet at the edge of the screen.
Panel {
  id: root
  ipcTarget: "x0nata.kept"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  readonly property bool up: opened
  readonly property bool timing: !!Store.timer
  onUpChanged: { Store.open = up; if (up) { Store.tick(); Nav.quiet = true } }
  function create() { open(); if (Store.phase === "on") { Nav.quiet = true; Nav.create() } }

  ShellIpc { target: "x0nata.kept.new"; function open(): void { root.create() } }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    active: root.opened
    useActiveColor: false
    readonly property var next: Store.due[0] || null
    readonly property string words: next ? next.title + (next.time ? " " + K.clock(next.time, Store.h12) : "") : ""
    labelText: root.timing ? When.left(Store.left) : root.bar && root.bar.vertical ? "" : Store.set.bar === "count" ? (Store.due.length ? String(Store.due.length) : "") : Store.set.bar === "next" ? (words.length > 32 ? words.slice(0, 31) + "…" : words) : ""
    tooltipText: Store.phase === "on" ? (Store.due.length ? Look.tn("stat.left", Store.due.length) : Look.t("stat.clear")) + (Store.unread ? " · " + Look.tn("messages.new", Store.unread) : "") : Look.t("link.go")
    iconComponent: Component {
      Item {
        Image {
          anchors.centerIn: parent; width: button.iconSize; height: width; sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.PreserveAspectFit
          source: Look.icon("mark", "", button.foreground)
        }
        Rectangle { visible: Store.unread > 0; x: parent.width - width; width: 5; height: 5; radius: 3; color: Look.red }
      }
    }
    onPressed: function (b) { if (b === Qt.RightButton) root.create(); else root.toggle() }
  }

  // the edge the panel hangs from, whatever the icon's place in the bar
  Item { id: edge; width: 1; height: 1; x: Store.set.side === "left" ? -10000 : 10000 }

  KeyboardPanel {
    id: panel
    anchorItem: edge
    owner: root
    bar: root.bar
    open: root.opened
    margin: 0
    gap: 0
    padding: 0
    borderSpec: Border.none()
    yielding: Store.picking
    contentWidth: Math.min(Look.px(560), availableCardWidth)
    contentHeight: availableCardHeight
    focusTarget: loadedContent
    content: Component { Deck { anchors.fill: parent; focus: true; onClosed: root.close() } }
  }
}
