import QtQuick

// Nothing here, said nicely.
Column {
  property string title: ""
  property string text: ""
  spacing: Look.px(6)
  T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: parent.title; size: 20; bold: 700; wrapMode: Text.Wrap }
  T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: parent.text; size: 14; color: Look.sub; wrapMode: Text.Wrap; visible: text !== "" }
}
