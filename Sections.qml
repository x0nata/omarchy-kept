import QtQuick
import "Kept.js" as K

Item {
  id: root
  property bool making: false
  Head {
    id: head
    small: Look.tn("open", Store.todo.length)
    title: Look.t("page.sections")
    Btn { kind: "icon"; icon: root.making ? "close" : "plus"; tip: Look.t("section.new"); onClicked: root.making = !root.making }
  }
  Scroll {
    anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom }
    SectionForm { visible: root.making; onDone: root.making = false }
    Grid {
      id: grid
      visible: !root.making
      width: parent.width; columns: 2; spacing: Look.px(9)
      Repeater {
        model: Store.sections
        delegate: Rectangle {
          id: c
          required property var modelData
          readonly property var l: Store.inSection(modelData.id)
          width: (grid.width - grid.spacing) / 2; height: Look.px(168); radius: Look.r(18)
          color: Look.mix(modelData.color, Look.card, m.containsMouse ? 0.52 : 0.42)
          opacity: modelData.hidden ? 0.55 : 1
          border.width: activeFocus ? 2 : 0; border.color: Look.fg
          activeFocusOnTab: true
          Keys.onReturnPressed: Nav.go("section", modelData.id)
          Accessible.role: Accessible.Button; Accessible.name: modelData.name
          SecIc { x: Look.px(14); y: Look.px(15); name: c.modelData.icon; size: 19 }
          T { anchors { right: parent.right; rightMargin: Look.px(15) } y: Look.px(9); text: Look.n(c.l.length); size: 29; bold: 700 }
          T { x: Look.px(14); y: Look.px(42); width: parent.width - 2 * x; text: c.modelData.name; size: 18; bold: 700 }
          Column {
            x: Look.px(14); width: parent.width - 2 * x; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(13); spacing: Look.px(1)
            Repeater { model: c.l.length ? c.l.slice(0, 3).map(function (t) { return t.title }) : [Look.t("section.empty")]; delegate: T { required property string modelData; width: parent.width; text: modelData; size: 13; opacity: 0.86 } }
          }
          MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.go("section", c.modelData.id) }
        }
      }
    }
  }
}
