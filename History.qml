import QtQuick

Item {
  id: root
  Head { id: head; back: true; small: Look.t("history.here"); title: Look.t("page.history") }
  Blank { visible: !Store.hist.length; anchors.centerIn: parent; width: parent.width; title: Look.t("history.none") }
  Scroll {
    anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom }
    Repeater {
      model: Store.hist
      delegate: Item {
        id: h
        required property var modelData
        required property int index
        width: parent.width; height: Look.px(52)
        Rectangle { anchors.fill: parent; radius: Look.r(12); color: hh.hovered ? Look.hush : "transparent" }
        HoverHandler { id: hh }
        Ic { id: i; x: Look.px(12); anchors.verticalCenter: parent.verticalCenter; size: 18; color: Look.sub; name: ({ done: "check", reopened: "undo", tomorrow: "chev", moved: "cal", deleted: "trash", added: "plus", changed: "edit" })[h.modelData.what] || "clock" }
        Column {
          anchors { left: i.right; leftMargin: Look.px(13); right: u.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter }
          T { width: parent.width; text: h.modelData.title; bold: 500 }
          T { width: parent.width; text: Look.t("history." + h.modelData.what) + " · " + When.ago(h.modelData.at); size: 12.5; color: Look.sub }
        }
        Btn { id: u; anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } label: Look.t("undo"); size: 13; implicitHeight: Look.px(30); onClicked: Store.undo(h.index) }
      }
    }
  }
}
