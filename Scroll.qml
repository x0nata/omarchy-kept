import QtQuick
import qs.Commons

Flickable {
  id: root
  default property alias items: column.data
  property alias spacing: column.spacing
  property bool toEnd: false // a chat: stay at the newest
  contentWidth: width
  contentHeight: column.implicitHeight + Look.px(10)
  clip: true
  boundsBehavior: Flickable.StopAtBounds
  interactive: contentHeight > height
  function end() { contentY = Math.max(0, contentHeight - height) }
  onContentHeightChanged: if (toEnd) end()
  onHeightChanged: if (toEnd) end()
  Column { id: column; width: root.width }
  Rectangle {
    parent: root
    anchors.right: parent.right
    width: 3; radius: 2; color: Look.fg
    visible: root.contentHeight > root.height + 1
    opacity: root.moving || hover.hovered ? 0.3 : 0
    Behavior on opacity { NumberAnimation { duration: Style.duration(150) } }
    y: root.visibleArea.yPosition * root.height
    height: Math.max(24, root.visibleArea.heightRatio * root.height)
  }
  HoverHandler { id: hover }
}
