import QtQuick
import qs.Commons

// One of a few. model = [{ k, label, icon, iconKind, tip }]
Rectangle {
  id: root
  property var model: []
  property string value: ""
  signal picked(string k)
  readonly property int at: { for (var i = 0; i < model.length; i++) if (model[i].k === value) return i; return -1 }
  implicitHeight: Look.px(36)
  implicitWidth: row.implicitWidth + Look.px(4)
  radius: height / 2
  color: Look.hush

  Rectangle {
    readonly property Item to: rep.count > root.at && root.at >= 0 ? rep.itemAt(root.at) : null
    visible: !!to
    x: to ? to.x + row.x : 0
    y: row.y
    width: to ? to.width : 0
    height: row.height
    radius: height / 2
    color: Look.mix(Look.fg, Look.card, 0.16)
    Behavior on x { enabled: !Nav.quiet && root.visible; NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
  }
  Row {
    id: row
    anchors.centerIn: parent
    Repeater {
      id: rep
      model: root.model
      delegate: Item {
        id: cell
        required property var modelData
        required property int index
        readonly property bool on: index === root.at
        width: modelData.label ? lab.implicitWidth + Look.px(24) : Look.px(35)
        height: Look.px(32)
        activeFocusOnTab: true
        Keys.onReturnPressed: root.picked(modelData.k)
        Keys.onSpacePressed: root.picked(modelData.k)
        Accessible.role: Accessible.RadioButton
        Accessible.name: modelData.tip || modelData.label || ""
        Accessible.checked: on
        Rectangle { anchors.fill: parent; radius: height / 2; color: "transparent"; border.width: cell.activeFocus ? 2 : 0; border.color: Look.accent }
        Ic { visible: !cell.modelData.label; anchors.centerIn: parent; kind: cell.modelData.iconKind || "ui"; name: cell.modelData.icon || ""; size: 18; color: cell.on ? Look.fg : Look.sub }
        T { id: lab; visible: !!cell.modelData.label; anchors.centerIn: parent; text: cell.modelData.label || ""; size: 14; bold: cell.on ? 600 : 500; color: cell.on || m.containsMouse ? Look.fg : Look.sub }
        MouseArea {
          id: m
          anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          onClicked: root.picked(cell.modelData.k)
          onContainsMouseChanged: { if (containsMouse && cell.modelData.tip) { Look.tipText = cell.modelData.tip; Look.tipItem = cell } else if (Look.tipItem === cell) Look.tipItem = null }
        }
        Component.onDestruction: if (Look.tipItem === cell) Look.tipItem = null
      }
    }
  }
}
