import QtQuick
import qs.Commons
import "Kept.js" as K

Item {
  id: root
  readonly property string how: Store.set.upcoming
  function on(d) { return Store.todo.filter(function (t) { return t.due === d }) }
  Head {
    id: head
    small: Look.day(Nav.day || Store.today, "MMMM yyyy")
    title: Look.t("page.upcoming")
    Seg { value: root.how; model: ["agenda", "week", "month"].map(function (k) { return { k: k, label: Look.t("upcoming." + k) } }); onPicked: function (k) { Nav.quiet = false; Store.change({ upcoming: k }) } }
  }
  Loader { anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom } sourceComponent: ({ agenda: agenda, week: week, month: month })[root.how] }

  Component {
    id: agenda
    Scroll {
      spacing: Look.px(4)
      Repeater {
        model: 21
        delegate: Rectangle {
          id: day
          required property int index
          readonly property string d: K.addDays(Store.today, index)
          readonly property bool up: Nav.day === d
          readonly property var l: root.on(d)
          width: parent.width; height: top.height + (up ? more.implicitHeight : 0)
          radius: Look.r(16); color: up ? Look.hush : "transparent"; clip: true
          Behavior on height { enabled: !Nav.quiet; NumberAnimation { duration: Style.duration(170); easing.type: Easing.OutCubic } }
          Rectangle {
            id: top
            width: parent.width; height: Look.px(50); radius: parent.radius
            color: m.containsMouse && !day.up ? Look.hush : "transparent"
            border.width: activeFocus ? 2 : 0; border.color: Look.accent
            activeFocusOnTab: true
            Keys.onReturnPressed: m.clicked(null)
            Accessible.role: Accessible.Button; Accessible.name: When.day(day.d)
            T { x: Look.px(8); width: Look.px(44); horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; text: +day.d.slice(8); size: 24; bold: 700; color: day.index ? Look.fg : Look.tint }
            T { x: Look.px(64); anchors.verticalCenter: parent.verticalCenter; text: day.index < 7 ? When.day(day.d) : Look.day(day.d, "dddd d MMM"); bold: 500 }
            Row { anchors { right: n.left; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter } spacing: Look.px(4); Repeater { model: day.l.slice(0, 6); delegate: Rectangle { required property var modelData; width: Look.px(6); height: width; radius: width / 2; color: Look.ink(Store.section(modelData.sectionId).color) } } }
            T { id: n; anchors { right: parent.right; rightMargin: Look.px(14); verticalCenter: parent.verticalCenter } text: day.l.length ? Look.n(day.l.length) : Look.t("free"); size: 13; color: Look.sub }
            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Nav.quiet = false; Nav.day = day.up ? "" : day.d } }
          }
          Column {
            id: more
            anchors.top: top.bottom; x: Look.px(4); width: parent.width - 2 * x; bottomPadding: Look.px(8); visible: day.up
            TaskGroups { groups: day.up ? [{ k: "d", l: day.l, sameDay: true }] : [] }
            Item { width: 1; height: Look.px(4) }
            Btn { icon: "plus"; label: Look.t("add"); x: Look.px(5); onClicked: Nav.create({ due: day.d }) }
          }
        }
      }
      TaskGroups { groups: [{ k: "later", title: Look.t("group.later"), l: Store.todo.filter(function (t) { return t.due && t.due > K.addDays(Store.today, 20) }) }].filter(function (g) { return g.l.length }) }
    }
  }
  Component {
    id: week
    Item {
      readonly property string ws: K.weekStart(Nav.day || Store.today, Store.first)
      Row {
        id: strip
        width: parent.width
        Repeater {
          model: 7
          delegate: Rectangle {
            id: w
            required property int index
            readonly property string d: K.addDays(strip.parent.ws, index)
            readonly property bool up: d === (Nav.day || Store.today)
            readonly property var l: root.on(d)
            width: strip.width / 7; height: Look.px(84); radius: Look.r(16)
            color: up ? Look.accent : wm.containsMouse ? Look.hover : "transparent"
            Accessible.role: Accessible.Button; Accessible.name: When.day(d)
            readonly property color ink: up ? Look.accentInk : Look.fg
            T { anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(9); text: Look.day(w.d, "ddd"); size: 12.5; color: w.up ? w.ink : Look.sub }
            T { anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(27); text: +w.d.slice(8); size: 24; bold: 700; color: w.d === Store.today && !w.up ? Look.accent : w.ink }
            Row { anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(65); spacing: Look.px(3); Repeater { model: w.l.slice(0, 5); delegate: Rectangle { required property var modelData; width: Look.px(5); height: width; radius: width / 2; color: w.up ? w.ink : Look.ink(Store.section(modelData.sectionId).color) } } }
            MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.day = w.d }
          }
        }
      }
      Item {
        id: turn
        anchors.top: strip.bottom; anchors.topMargin: Look.px(6); width: parent.width; height: Look.px(34)
        Btn { kind: "icon"; icon: "back"; tip: Look.t("week.before"); onClicked: Nav.day = K.addDays(Nav.day || Store.today, -7) }
        Btn { anchors.centerIn: parent; kind: "plain"; label: Look.t("today"); visible: Nav.day !== Store.today; onClicked: Nav.day = Store.today }
        Btn { anchors.right: parent.right; kind: "icon"; icon: "chev"; tip: Look.t("week.after"); onClicked: Nav.day = K.addDays(Nav.day || Store.today, 7) }
      }
      Scroll { anchors { top: turn.bottom; left: parent.left; right: parent.right; bottom: parent.bottom } DayList { d: Nav.day || Store.today } }
    }
  }
  Component {
    id: month
    Scroll { Month { value: Nav.day || Store.today; onPicked: function (d) { Nav.day = d; year = K.parse(d).getFullYear(); month = K.parse(d).getMonth() } } DayList { d: Nav.day || Store.today } }
  }
}
