import QtQuick

// One of Kept's own icons.
Image {
  property string kind: "ui"
  property string name: ""
  property color color: Look.fg
  property real size: 20
  property real line: 0
  width: Look.px(size)
  height: Look.px(size)
  sourceSize: Qt.size(width * 2, height * 2)
  fillMode: Image.PreserveAspectFit
  source: Look.icon(kind, name, color, line)
}
