import QtQuick

// A section's icon: from the set, or the emoji somebody picked on the phone.
Item {
  property string name: ""
  property color color: Look.fg
  property real size: 18
  width: Look.px(size)
  height: Look.px(size)
  Ic { anchors.fill: parent; kind: "section"; name: parent.name; color: parent.color; size: parent.size }
  T { anchors.centerIn: parent; visible: Look.icon("section", parent.name, parent.color) === ""; text: parent.name; size: parent.size * 0.82; font.family: "Noto Color Emoji" }
}
