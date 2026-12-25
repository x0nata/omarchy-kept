import QtQuick
import "Kept.js" as K

// A month to look at or pick from.
Column {
  id: root
  property string value: ""
  property bool dots: true
  property int year: Nav.year
  property int month: Nav.month
  signal picked(string day)
  width: parent ? parent.width : 0
  spacing: Look.px(2)
  function turn(n) { var d = new Date(year, month + n, 1); year = d.getFullYear(); month = d.getMonth() }
  readonly property var byDay: { var o = {}; Store.todo.forEach(function (t) { if (t.due) (o[t.due] || (o[t.due] = [])).push(t) }); return o }
  readonly property var days: K.monthDays(year, month, Store.first)
  Item {
    width: parent.width; height: Look.px(38)
    T { anchors.centerIn: parent; text: Look.day(K.ymd(new Date(root.year, root.month, 1)), "MMMM yyyy"); bold: 700 }
    Btn { kind: "icon"; icon: "back"; tip: Look.t("month.before"); onClicked: root.turn(-1) }
    Btn { kind: "icon"; icon: "chev"; tip: Look.t("month.after"); anchors.right: parent.right; onClicked: root.turn(1) }
  }
  Grid {
    id: grid
    width: parent.width; columns: 7
    readonly property real cell: width / 7
    Repeater { model: root.days.slice(0, 7); delegate: T { required property string modelData; width: grid.cell; height: Look.px(24); horizontalAlignment: Text.AlignHCenter; text: Look.day(modelData, "ddd"); size: 12; color: Look.sub } }
    Repeater {
      model: root.days
      delegate: Item {
        id: d
        required property string modelData
        readonly property bool out: +modelData.slice(5, 7) !== root.month + 1
        readonly property bool on: modelData === root.value
        readonly property var l: root.dots ? root.byDay[modelData] || [] : []
        width: grid.cell; height: Look.px(root.dots ? 46 : 40)
        activeFocusOnTab: on
        Accessible.role: Accessible.Button; Accessible.name: Look.day(modelData, "d MMMM")
        Keys.onPressed: function (e) { var n = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -7, [Qt.Key_Down]: 7 }[e.key]; if (n) { e.accepted = true; root.picked(K.addDays(modelData, n)) } }
        Rectangle { anchors.centerIn: parent; width: Math.min(parent.width - 4, Look.px(46)); height: parent.height - 4; radius: Look.r(13); color: d.on ? Look.accent : m.containsMouse ? Look.hover : d.modelData === Store.today ? Look.hush : "transparent" }
        T { anchors.horizontalCenter: parent.horizontalCenter; y: root.dots ? Look.px(6) : (parent.height - height) / 2; text: +d.modelData.slice(8); size: 15; bold: d.on || d.modelData === Store.today ? 700 : 500; color: d.on ? Look.accentInk : d.modelData === Store.today ? Look.accent : Look.fg; opacity: d.out && !d.on ? 0.4 : 1 }
        Row { anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(30); spacing: Look.px(3); Repeater { model: d.l.slice(0, 4); delegate: Rectangle { required property var modelData; width: Look.px(5); height: width; radius: width / 2; color: d.on ? Look.accentInk : Look.ink(Store.section(modelData.sectionId).color) } } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.picked(d.modelData) }
      }
    }
  }
}
