import QtQuick
import "Kept.js" as K

// One message.
Item {
  id: root
  property string key: ""
  property var friend: null
  readonly property var m: Store.rows.msgs[key] || { id: "", kind: "text", text: "", me: false, at: 0 }
  readonly property var share: m.share ? Store.rows.shares[m.chat + ":" + m.share] || null : null
  readonly property var quoted: m.reply ? Store.rows.msgs[m.chat + ":" + m.reply] || null : null
  readonly property bool line: m.kind === "sys"
  signal replied(var m)
  width: parent ? parent.width : 0
  height: line ? Look.px(30) : box.height + (under.visible ? Look.px(18) : 0)

  T { visible: root.line; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width); size: 12.5; color: Look.sub; text: root.line ? Look.t("sys." + (root.m.sys || "on") + (root.m.sys === "on" ? "" : root.m.me ? ".me" : ".them")).replace("%1", root.share ? root.share.title : "").replace("%2", root.friend ? (Store.rows.people[root.friend.person] || root.friend).name : "") : "" }
  HoverHandler { id: hov }
  Rectangle {
    id: box
    visible: !root.line
    readonly property real most: root.width * 0.78
    anchors.right: root.m.me ? parent.right : undefined
    width: body.item ? body.item.width + Look.px(pic ? 8 : 26) : 0
    height: (body.item ? body.item.height : 0) + (q.visible ? q.height + Look.px(6) : 0) + Look.px(pic ? 8 : 17)
    readonly property bool pic: root.m.kind === "photo"
    radius: Look.r(18)
    color: root.m.me ? Look.mix(Look.accent, Look.card, 0.42) : Look.mix(Look.fg, Look.card, 0.13)
    opacity: root.m.st === "wait" ? 0.65 : 1
    T { id: q; visible: !!root.quoted; x: Look.px(13); y: Look.px(8); width: Math.min(implicitWidth, box.width - 2 * x); text: root.quoted ? root.quoted.text || Look.t("msg." + root.quoted.kind) : ""; size: 12.5; color: Look.sub }
    Loader { id: body; x: Look.px(box.pic ? 4 : 13); y: Look.px(box.pic ? 4 : 8) + (q.visible ? q.height + Look.px(6) : 0); sourceComponent: ({ text: text, photo: photo, voice: voice, task: task })[root.m.kind] || null }
    // reactions from the phone
    Rectangle { visible: rx.text !== ""; anchors { bottom: parent.bottom; bottomMargin: -Look.px(9); right: root.m.me ? undefined : parent.right; left: root.m.me ? parent.left : undefined; margins: Look.px(6) } width: rx.implicitWidth + Look.px(10); height: Look.px(20); radius: height / 2; color: Look.card; Text { id: rx; anchors.centerIn: parent; textFormat: Text.PlainText; font.family: "Noto Color Emoji"; font.pixelSize: Look.px(12); text: root.m.rx ? ((root.m.rx.me || "") + (root.m.rx.them || "")).slice(0, 12) : "" } }
  }
  Btn { visible: hov.hovered && !root.line && !root.m.st; kind: "icon"; icon: "reply"; iconSize: 15; implicitHeight: Look.px(28); tip: Look.t("reply"); activeFocusOnTab: false; anchors.verticalCenter: box.verticalCenter; x: root.m.me ? box.x - width - Look.px(4) : box.width + Look.px(4); onClicked: root.replied(root.m) }
  T {
    id: under
    visible: !root.line && (hov.hovered || root.m.st === "fail"); anchors.top: box.bottom; anchors.right: root.m.me ? parent.right : undefined; leftPadding: Look.px(8); rightPadding: Look.px(8)
    size: 11.5; color: root.m.st === "fail" ? Look.red : Look.sub; text: root.m.st === "fail" ? Look.t("msg.failed") : When.ago(root.m.at) + (root.m.edited ? " · " + Look.t("edited") : "")
    MouseArea { anchors.fill: parent; enabled: root.m.st === "fail"; cursorShape: Qt.PointingHandCursor; onClicked: Store.again(root.m) }
  }
  Component { id: text; TextEdit { readOnly: true; selectByMouse: true; textFormat: TextEdit.PlainText; text: root.m.text || ""; wrapMode: TextEdit.Wrap; color: Look.fg; selectionColor: Qt.alpha(Look.accent, 0.5); font.family: Look.font; font.pixelSize: Look.px(15); width: Math.min(implicitWidth, box.most) } }
  Component {
    id: photo
    Item {
      readonly property real k: Math.min(box.most, Look.px(280)) / Math.max(1, root.m.w || 4)
      width: Math.min(box.most, Look.px(280)); height: Math.min(Look.px(360), Math.max(Look.px(60), k * (root.m.h || 3)))
      Pic { anchors.fill: parent; source: root.m.url || ""; r: Look.r(15); shape: "rounded" }
      MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.m.url) Store.browse(root.m.url) }
    }
  }
  Component { id: voice; Voice { m: root.m } }
  Component {
    id: task
    Column {
      width: Math.min(box.most, Look.px(270)); spacing: Look.px(5)
      readonly property var s: root.share || { title: Look.t("share.gone"), state: "gone", due: null, time: null, done: false }
      Row {
        spacing: Look.px(9)
        Ic { name: parent.parent.s.done ? "check" : "target"; size: 18; color: Look.accent; anchors.verticalCenter: parent.verticalCenter }
        T { text: parent.parent.s.title; bold: 600; width: Math.min(implicitWidth, Look.px(235)); font.strikeout: parent.parent.s.done; wrapMode: Text.Wrap; maximumLineCount: 3 }
      }
      T { text: (parent.s.due ? When.day(parent.s.due) + (parent.s.time ? " " + K.clock(parent.s.time, Store.h12) : "") + " · " : "") + Look.t(parent.s.done ? "done" : "share." + parent.s.state); size: 13; color: Look.sub; width: parent.width }
      Row { visible: !!root.share && root.share.state === "asked" && !root.share.mine; spacing: Look.px(6); topPadding: Look.px(4); Btn { kind: "solid"; implicitHeight: Look.px(32); size: 13.5; label: Look.t("share.yes"); onClicked: Store.answer(root.share, true) } Btn { implicitHeight: Look.px(32); size: 13.5; label: Look.t("share.no"); onClicked: Store.answer(root.share, false) } }
    }
  }
}
