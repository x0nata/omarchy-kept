import QtQuick
import "Kept.js" as K

Item {
  id: root
  property var step: ({ title: "", done: false })
  property string tid: ""
  property int at: 0
  property bool edit: false
  signal changed(var steps)
  signal removed()
  width: parent ? parent.width : 0
  height: Look.px(34)
  function flip(d) { if (edit) return changed({ done: d }); var t = Store.task[tid]; if (t) Store.patch(tid, { steps: t.steps.map(function (s, i) { return i === root.at ? K.assign(s, { done: d }) : s }) }) }
  Check { id: c; anchors.verticalCenter: parent.verticalCenter; x: Look.px(9); size: 18; done: root.step.done; name: root.step.title; onToggled: function (d) { root.flip(d) } }
  T { anchors { left: c.right; leftMargin: Look.px(11); right: x.left; verticalCenter: parent.verticalCenter } text: root.step.title; size: 14.5; opacity: root.step.done ? 0.5 : 1; font.strikeout: root.step.done }
  Btn { id: x; visible: root.edit; width: root.edit ? implicitWidth : 0; kind: "icon"; icon: "close"; iconSize: 14; implicitHeight: Look.px(28); tip: Look.t("step.remove"); anchors { right: parent.right; verticalCenter: parent.verticalCenter } onClicked: root.removed() }
}
