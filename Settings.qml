import QtQuick
import qs.Commons
import "Kept.js" as K

Item {
  id: root
  property bool sure: false
  Head { id: head; back: true; title: Look.t("page.settings") }
  Scroll {
    anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom }
    spacing: Look.px(4)
    Line { label: Look.t("set.bar"); Seg { value: Store.set.bar; model: ["icon", "count", "next"].map(function (k) { return { k: k, label: Look.t("set.bar." + k) } }); onPicked: function (k) { Store.change({ bar: k }) } } }
    Line { label: Look.t("set.side"); Seg { value: Store.set.side; model: ["left", "right"].map(function (k) { return { k: k, label: Look.t("set.side." + k) } }); onPicked: function (k) { Store.change({ side: k }) } } }
    Line { label: Look.t("set.size"); Seg { value: String(Store.set.size); model: [["0.9", "small"], ["1", "normal"], ["1.12", "large"], ["1.25", "huge"]].map(function (k) { return { k: k[0], label: Look.t("set.size." + k[1]) } }); onPicked: function (k) { Store.change({ size: +k }) } } }
    Line { label: Look.t("set.corners"); Slide { width: Look.px(230); from: 0; to: 32; value: Store.set.radius; name: Look.t("set.corners"); onMoved: function (v) { Store.change({ radius: Math.round(v) }) } } }
    Line {
      label: Look.t("set.views")
      Row {
        spacing: Look.px(3)
        Repeater { model: K.VIEWS; delegate: Btn { required property string modelData; kind: "icon"; iconKind: "view"; icon: modelData; tip: Look.t("view." + modelData); on: Store.set.views[modelData] !== false; ink: on ? Look.fg : Look.sub; onClicked: { if (on && Store.views.length < 2) return; var p = {}; p[modelData] = !on; Store.change({ views: K.assign(Store.set.views, p) }) } } }
      }
    }
    Line { label: Look.t("set.float"); note: Look.t("set.floatText"); Flip { on: Store.set.float; name: Look.t("set.float"); onFlipped: Store.change({ float: !Store.set.float }) } }
    Line { label: Look.t("set.remind"); note: Look.t("set.remindText"); Flip { on: Store.set.remind; name: Look.t("set.remind"); onFlipped: Store.change({ remind: !Store.set.remind }) } }
    Line { label: Look.t("set.refresh"); note: Look.t("set.refreshText"); Flip { on: Store.set.refresh; name: Look.t("set.refresh"); onFlipped: Store.change({ refresh: !Store.set.refresh }) } }
    Line {
      label: Look.t("set.account"); note: Look.t(Store.offline ? "set.offline" : Object.keys(Store.outbox).length || Store.ops.length ? "set.sending" : "set.synced")
      Row {
        spacing: Look.px(6)
        Btn { label: Look.t("open.kept"); visible: !root.sure; onClicked: Store.browse(Store.site) }
        Btn { label: Look.t(root.sure ? "set.leaveSure" : "set.leave"); ink: root.sure ? Look.red : Look.fg; onClicked: { if (!root.sure) return root.sure = true; root.sure = false; Store.leave() } }
        Btn { visible: root.sure; label: Look.t("cancel"); onClicked: root.sure = false }
      }
    }
    Column {
      width: parent.width; topPadding: Look.px(14); spacing: Look.px(9); leftPadding: Look.px(6)
      T { text: Look.t("set.keys"); bold: 700 }
      Flow {
        width: parent.width - Look.px(12); spacing: Look.px(14)
        Repeater {
          model: [["N", "new"], ["1–6", "cards"], ["7–0", "tools"], ["V", "view"], ["/", "search"], ["Z", "undo"], ["↑ ↓", "rows"], ["M", "message"], ["T", "tomorrow"], ["Esc", "close"]]
          delegate: Row { required property var modelData; spacing: Look.px(7); Rectangle { width: Math.max(height, kt.implicitWidth + Look.px(12)); height: Look.px(24); radius: Look.px(7); color: Look.hush; T { id: kt; anchors.centerIn: parent; text: modelData[0]; size: 12.5; bold: 600 } } T { text: Look.t("key." + modelData[1]); size: 13.5; color: Look.sub; height: Look.px(24) } }
        }
      }
    }
  }
}
