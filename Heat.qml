import QtQuick
import "Kept.js" as K

// Bigger is more important, stronger is sooner.
Item {
  id: root
  property var tasks: []
  readonly property var groups: K.heat(tasks, Store.sections, Store.today)
  readonly property real gap: Look.px(6)
  readonly property real total: groups.reduce(function (n, g) { return n + g.w + 1 }, 0)
  Blank { visible: !root.groups.length; width: parent.width; anchors.verticalCenter: parent.verticalCenter; title: Look.t("clear"); text: Look.t("clearText") }
  Column {
    anchors { fill: parent; bottomMargin: Look.px(24) }
    spacing: root.gap
    Repeater {
      model: root.groups
      delegate: Item {
        id: grp
        required property var modelData
        readonly property color c: Look.ink(modelData.s.color)
        width: parent.width
        height: (parent.height - root.gap * (root.groups.length - 1)) * (modelData.w + 1) / root.total
        T { id: name; text: grp.modelData.s.name; size: 13; bold: 700; color: grp.c; x: Look.px(6); height: Look.px(20) }
        // rows of tiles, each row as tall as what is in it weighs
        Column {
          id: rowsBox
          anchors { top: name.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
          spacing: Look.px(4)
          readonly property var lines: {
            var n = grp.modelData.ts.length, room = Math.max(1, Math.floor((height + 4) / Look.px(34)))
            var per = Math.max(1, Math.ceil(n / Math.min(room, Math.ceil(n / 3)))), out = []
            for (var i = 0; i < n; i += per) out.push(grp.modelData.ts.slice(i, i + per))
            return out
          }
          function weigh(l) { return l.reduce(function (n, t) { return n + K.PRI_W[t.priority] }, 0) }
          readonly property real all: lines.reduce(function (n, l) { return n + Math.sqrt(weigh(l)) }, 0)
          Repeater {
            model: rowsBox.lines
            delegate: Row {
              id: line
              required property var modelData
              readonly property real w: rowsBox.weigh(modelData)
              spacing: Look.px(4)
              height: (rowsBox.height - rowsBox.spacing * (rowsBox.lines.length - 1)) * Math.sqrt(w) / rowsBox.all
              Repeater {
                model: line.modelData
                delegate: Rectangle {
                  id: tile
                  required property var modelData
                  readonly property real k: K.shade(modelData, Store.today)
                  width: (rowsBox.width - line.spacing * (line.modelData.length - 1)) * K.PRI_W[modelData.priority] / line.w
                  height: line.height
                  radius: Look.r(10)
                  color: Look.mix(grp.modelData.s.color, Look.card, k + (m.containsMouse ? 0.12 : 0))
                  border.width: activeFocus ? 2 : 0; border.color: Look.fg
                  activeFocusOnTab: true
                  Keys.onReturnPressed: Nav.task(modelData.id)
                  Accessible.role: Accessible.Button; Accessible.name: modelData.title
                  readonly property color ink: k > 0.4 ? Look.on(color) : Look.fg
                  T { id: tt; x: Look.px(9); y: Look.px(parent.height < Look.px(44) ? 0 : 7); width: parent.width - 2 * x; height: Math.min(implicitHeight, parent.height - y); text: tile.modelData.title; size: 13.5; bold: 600; wrapMode: Text.Wrap; color: tile.ink; maximumLineCount: Math.max(1, Math.floor((tile.height - Look.px(8)) / Look.px(18))); verticalAlignment: tile.height < Look.px(44) ? Text.AlignVCenter : Text.AlignTop; Binding on height { when: tile.height < Look.px(44); value: tile.height } }
                  T { visible: tile.height > Look.px(56) && tile.height - tt.y - tt.height > Look.px(20); x: tt.x; width: tt.width; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(7); text: When.day(tile.modelData.due); size: 12; color: tile.ink; opacity: 0.8 }
                  MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.task(tile.modelData.id) }
                }
              }
            }
          }
        }
      }
    }
  }
  T { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: Look.t("heat.key"); size: 12.5; color: Look.sub }
}
