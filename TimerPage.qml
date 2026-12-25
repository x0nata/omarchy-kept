import QtQuick
import "Kept.js" as K

Item {
  id: root
  readonly property var tm: Store.timer
  property string pick: ""
  readonly property var t: tm ? Store.task[tm.task] || null : Store.task[pick] || Store.due[0] || null
  readonly property real part: tm ? Store.left / Math.max(1, tm.len) : 1
  Head { id: head; back: true; title: Look.t("page.timer"); small: "" }
  // what is left fills the card
  Rectangle {
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; top: head.bottom; topMargin: Look.px(14) }
    radius: Look.r(18); color: Look.hush; clip: true
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: root.tm ? parent.height * root.part : 0; radius: parent.radius; color: Look.mix(Look.accent, Look.card, 0.3) }
    Column {
      anchors.centerIn: parent; anchors.verticalCenterOffset: -Look.px(40); width: parent.width - Look.px(50); spacing: Look.px(6)
      T { anchors.horizontalCenter: parent.horizontalCenter; text: root.tm ? When.left(Store.left) : When.left(Store.set.timer * 60); size: 92; bold: 700; font.features: ({ tnum: 1 }); opacity: root.tm && root.tm.paused ? 0.5 : 1 }
      T { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 3; text: root.t ? root.t.title : Look.t("timer.nothing"); size: 19; bold: 600 }
    }
    Column {
      anchors { bottom: parent.bottom; bottomMargin: Look.px(22) } width: parent.width; spacing: Look.px(16)
      Flow {
        id: due; visible: !root.tm; anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(6)
        Repeater { model: Store.due.slice(0, 5); delegate: Btn { required property var modelData; size: 13; label: modelData.title.length > 26 ? modelData.title.slice(0, 25) + "…" : modelData.title; on: !!root.t && root.t.id === modelData.id; onClicked: root.pick = modelData.id } }
        width: parent.width - Look.px(60)
      }
      Row {
        visible: !root.tm; anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(8)
        Repeater { model: [10, 15, 25, 45, 60]; delegate: Btn { required property int modelData; implicitHeight: Look.px(40); label: Look.t("minutes").arg(Look.n(modelData)); kind: modelData === Store.set.timer ? "solid" : "chip"; onClicked: Store.startTimer(root.t ? root.t.id : "", modelData) } }
      }
      Row {
        visible: !!root.tm; anchors.horizontalCenter: parent.horizontalCenter; spacing: Look.px(8)
        Btn { visible: !!root.t; kind: "solid"; icon: "check"; label: Look.t("done"); onClicked: Store.setDone(root.t.id, true) }
        Btn { implicitHeight: Look.px(38); icon: root.tm && root.tm.paused ? "play" : "pause"; label: Look.t(root.tm && root.tm.paused ? "resume" : "pause"); onClicked: Store.pauseTimer() }
        Btn { implicitHeight: Look.px(38); label: Look.t("timer.more"); onClicked: Store.moreTimer() }
        Btn { implicitHeight: Look.px(38); label: Look.t("stop"); onClicked: Store.timer = null }
      }
    }
  }
}
