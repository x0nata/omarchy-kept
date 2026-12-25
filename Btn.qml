import QtQuick
import qs.Commons

// kind: "chip" (a quiet pill), "solid" (the one that matters), "icon", "plain"
Rectangle {
  id: root
  property string kind: "chip"
  property string icon: ""
  property string iconKind: "ui"
  property string label: ""
  property string tip: ""
  property bool tight: false
  property bool on: false
  property real size: 14
  property real iconSize: kind === "icon" ? 19 : 17
  property color ink: kind === "solid" ? Look.accentInk : Look.fg
  readonly property bool hovered: mouse.containsMouse
  signal clicked()

  implicitHeight: Look.px(kind === "solid" ? 38 : kind === "icon" ? 34 : 34)
  implicitWidth: label === "" ? implicitHeight : row.implicitWidth + Look.px(kind === "solid" ? 34 : tight ? 18 : 26)
  radius: height / 2
  color: kind === "solid" ? (hovered ? Look.mix(Look.accent, "#ffffff", 0.88) : Look.accent)
    : on ? Qt.alpha(Look.fg, 0.16) : hovered ? Look.hover : kind === "chip" ? Look.hush : "transparent"
  opacity: enabled ? 1 : 0.45
  scale: mouse.pressed ? 0.97 : 1
  Behavior on scale { NumberAnimation { duration: Style.duration(100); easing.type: Easing.OutCubic } }
  border.width: activeFocus ? 2 : 0
  border.color: kind === "solid" ? Look.fg : Look.accent

  activeFocusOnTab: true
  Keys.onReturnPressed: clicked()
  Keys.onEnterPressed: clicked()
  Keys.onSpacePressed: clicked()
  Accessible.role: Accessible.Button
  Accessible.name: tip || label
  Accessible.onPressAction: clicked()

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Look.px(7)
    Ic { visible: root.icon !== ""; anchors.verticalCenter: parent.verticalCenter; kind: root.iconKind; name: root.icon; size: root.iconSize; color: root.ink; line: root.kind === "solid" ? 2.2 : 0 }
    T {
      visible: text !== ""
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, Math.max(20, root.width - Look.px(tight ? 12 : 22) - (root.icon ? Look.px(root.iconSize + 7) : 0)))
      text: root.label; size: root.size; bold: root.kind === "solid" ? 700 : root.on ? 600 : 500; color: root.ink
    }
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
    onContainsMouseChanged: {
      if (containsMouse && root.tip) { Look.tipText = root.tip; Look.tipItem = root }
      else if (Look.tipItem === root) Look.tipItem = null
    }
  }
  Component.onDestruction: if (Look.tipItem === root) Look.tipItem = null
}
