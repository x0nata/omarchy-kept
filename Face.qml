import QtQuick

Rectangle {
  property string name: ""
  property color c: "#6b6f78"
  property real size: 38
  width: Look.px(size); height: width; radius: width / 2; color: c
  T { anchors.centerIn: parent; text: (parent.name.trim()[0] || "?").toUpperCase(); size: parent.size * 0.42; bold: 700; color: Look.on(parent.c) }
}
