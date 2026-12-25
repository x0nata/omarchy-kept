import QtQuick

// Before this computer is let in.
Item {
  Column {
    anchors.centerIn: parent; width: parent.width - Look.px(70); spacing: Look.px(14)
    Ic { anchors.horizontalCenter: parent.horizontalCenter; kind: "mark"; size: 74; color: Look.accent }
    Item { width: 1; height: Look.px(6) }
    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; size: 27; bold: 700; text: Look.t(Store.phase === "wait" && Store.code ? "link.wait" : "link.title") }
    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; color: Look.sub; lineHeight: 1.15; text: Look.t(Store.phase === "wait" && Store.code ? "link.waitText" : "link.text") }
    Rectangle { visible: Store.phase === "wait" && Store.code !== ""; anchors.horizontalCenter: parent.horizontalCenter; width: ct.implicitWidth + Look.px(48); height: Look.px(76); radius: Look.r(20); color: Look.hush; T { id: ct; anchors.centerIn: parent; text: Store.code; size: 38; bold: 700; font.letterSpacing: 3; Accessible.name: text } }
    Row {
      anchors.horizontalCenter: parent.horizontalCenter; topPadding: Look.px(8); spacing: Look.px(8)
      Btn { kind: "solid"; implicitHeight: Look.px(44); size: 15.5; icon: "link"; label: Look.t(Store.phase === "wait" && Store.code ? "link.again" : "link.go"); onClicked: Store.link() }
      Btn { visible: Store.phase === "wait"; implicitHeight: Look.px(44); label: Look.t("cancel"); onClicked: { Store.phase = "link"; Store.code = "" } }
    }
    T { visible: Store.offline; width: parent.width; horizontalAlignment: Text.AlignHCenter; color: Look.red; text: Look.t("problem.offline"); wrapMode: Text.Wrap; size: 14 }
  }
}
