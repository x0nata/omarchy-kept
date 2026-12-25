import QtQuick

Text {
  property real size: 15
  property int bold: 400
  textFormat: Text.PlainText
  color: Look.fg
  font.family: Look.font
  font.pixelSize: Look.px(size)
  font.variableAxes: ({ wght: bold })
  elide: Text.ElideRight
  verticalAlignment: Text.AlignVCenter
}
