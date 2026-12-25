import QtQuick

// One day's tasks, with its name above.
Column {
  id: root
  property string d: ""
  readonly property var l: Store.todo.filter(function (t) { return t.due === d })
  width: parent ? parent.width : 0
  Item {
    width: parent.width; height: Look.px(46)
    T { x: Look.px(9); anchors.verticalCenter: parent.verticalCenter; text: Look.day(root.d, "dddd d MMMM"); bold: 700 }
    Btn { kind: "icon"; icon: "plus"; tip: Look.t("add.on"); anchors { right: parent.right; verticalCenter: parent.verticalCenter } onClicked: Nav.create({ due: root.d }) }
  }
  TaskGroups { groups: [{ k: "d", l: root.l, sameDay: true }] }
  T { visible: !root.l.length; x: Look.px(9); text: Look.t("day.empty"); color: Look.sub; height: Look.px(34) }
}
