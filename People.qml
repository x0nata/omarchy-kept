import QtQuick
import Quickshell
import "Kept.js" as K

Item {
  id: root
  readonly property string how: Store.set.people
  readonly property var friend: Store.rows.links[Nav.id] && Store.rows.links[Nav.id].state === "on" ? Store.rows.links[Nav.id] : Store.links[0] || null
  Head {
    id: head
    small: Store.unread ? Look.tn("messages.new", Store.unread) : Look.tn("people", Store.people.length)
    title: Look.t("page.people")
    Seg { value: root.how; model: ["chats", "me", "them"].map(function (k) { return { k: k, label: Look.t("people." + k) } }); onPicked: function (k) { Nav.quiet = false; Store.change({ people: k }) } }
  }
  Loader { anchors { top: head.bottom; topMargin: Look.px(12); left: parent.left; right: parent.right; bottom: parent.bottom } sourceComponent: root.how === "chats" ? (root.friend ? chats : noone) : deals }

  Component { id: noone; Item { Blank { anchors.centerIn: parent; width: parent.width - Look.px(60); title: Look.t("friends.none"); text: Look.t("friends.noneText") } Btn { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } label: Look.t("open.kept"); icon: "link"; onClicked: Store.browse(Store.site) } } }
  Component {
    id: deals
    Scroll {
      id: sc
      readonly property var l: Store.todo.filter(function (t) { return t.personId && Store.rows.people[t.personId] && t.owner === root.how })
      readonly property var ids: Store.people.filter(function (p) { return l.some(function (t) { return t.personId === p.id }) })
      Blank { visible: !sc.l.length; width: parent.width; topPadding: Look.px(50); title: Look.t("deals.none"); text: Look.t("deals." + root.how) }
      Repeater {
        model: sc.ids
        delegate: Column {
          id: p
          required property var modelData
          width: parent.width; bottomPadding: Look.px(14)
          Item {
            width: parent.width; height: Look.px(46)
            Face { id: f; x: Look.px(6); anchors.verticalCenter: parent.verticalCenter; size: 32; name: p.modelData.name; c: p.modelData.color }
            T { anchors { left: f.right; leftMargin: Look.px(10); verticalCenter: parent.verticalCenter } text: p.modelData.name; size: 16; bold: 700 }
            Btn { kind: "icon"; icon: "plus"; tip: Look.t("add"); anchors { right: parent.right; verticalCenter: parent.verticalCenter } onClicked: Nav.create({ personId: p.modelData.id, owner: root.how }) }
          }
          TaskGroups { personShown: false; groups: [{ k: "p", l: sc.l.filter(function (t) { return t.personId === p.modelData.id }) }] }
        }
      }
    }
  }
  Component {
    id: chats
    Item {
      id: chat
      readonly property var f: root.friend
      readonly property var msgs: f ? Store.messages(f.id) : []
      property var reply: null
      property bool sharing: false
      readonly property bool showing: Store.open && Nav.page === "people"
      function look() { Qt.callLater(function () { if (chat.showing && chat.f && chat.f.unread) Store.seen(chat.f.id) }) }
      onFChanged: look()
      onShowingChanged: look()
      Component.onCompleted: look()
      Connections { target: Nav; function onIdChanged() { chat.reply = null; chat.sharing = false } }
      function send() { var t = box.text.trim(); if (!t || !f) return; var m = { kind: "text", text: t }; if (reply) m.reply = reply.id; Store.send(f.id, m); box.text = ""; reply = null; list.end() }
      Flow {
        id: who
        width: parent.width; spacing: Look.px(6)
        Repeater {
          model: Store.links
          delegate: Rectangle {
            id: pill
            required property var modelData
            readonly property var person: Store.rows.people[modelData.person] || { name: modelData.name, color: "#6b6f78" }
            readonly property bool on: root.friend && root.friend.id === modelData.id
            height: Look.px(44); width: pr.implicitWidth + Look.px(18); radius: height / 2
            color: on ? Qt.alpha(Look.fg, 0.16) : pm.containsMouse ? Look.hover : Look.hush
            border.width: activeFocus ? 2 : 0; border.color: Look.accent
            activeFocusOnTab: true; Keys.onReturnPressed: Nav.go("people", modelData.id)
            Accessible.role: Accessible.Button; Accessible.name: person.name
            Row {
              id: pr
              x: Look.px(5); anchors.verticalCenter: parent.verticalCenter; spacing: Look.px(9)
              Face { size: 34; name: pill.person.name; c: pill.person.color }
              T { anchors.verticalCenter: parent.verticalCenter; text: pill.person.name; bold: 600; width: Math.min(implicitWidth, Look.px(140)) }
              Rectangle { visible: pill.modelData.unread > 0; anchors.verticalCenter: parent.verticalCenter; width: Math.max(height, un.implicitWidth + Look.px(10)); height: Look.px(20); radius: height / 2; color: Look.accent; T { id: un; anchors.centerIn: parent; text: Look.n(pill.modelData.unread); size: 12; bold: 700; color: Look.accentInk } }
            }
            MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Nav.set("people", pill.modelData.id); Nav.typing() } }
          }
        }
        T { visible: Store.asking.length > 0; height: Look.px(44); text: Look.tn("friends.asking", Store.asking.length); size: 13; color: Look.sub }
      }
      Scroll {
        id: list
        toEnd: true
        anchors { top: who.bottom; topMargin: Look.px(8); left: parent.left; right: parent.right; bottom: foot.top; bottomMargin: Look.px(8) }
        spacing: Look.px(5)
        Repeater { model: ScriptModel { values: chat.msgs.map(function (m) { return m.chat + ":" + m.id }) } delegate: Bubble { required property string modelData; key: modelData; friend: chat.f; onReplied: function (m) { chat.reply = m; box.focusIt() } } }
        T { visible: !!chat.f && chat.msgs.length > 0 && chat.msgs[chat.msgs.length - 1].me && chat.f.theirs >= chat.msgs[chat.msgs.length - 1].at; anchors.right: parent.right; rightPadding: Look.px(8); text: Look.t("read"); size: 12; color: Look.sub }
      }
      Column {
        id: foot
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        spacing: Look.px(6)
        Rectangle {
          visible: !!chat.reply; width: parent.width; height: Look.px(36); radius: Look.r(12); color: Look.hush
          Ic { id: ri; x: Look.px(10); anchors.verticalCenter: parent.verticalCenter; name: "reply"; size: 16; color: Look.sub }
          T { anchors { left: ri.right; leftMargin: Look.px(8); right: rx.left; verticalCenter: parent.verticalCenter } text: chat.reply ? chat.reply.text || Look.t("msg." + chat.reply.kind) : ""; size: 13.5; color: Look.sub }
          Btn { id: rx; kind: "icon"; icon: "close"; iconSize: 14; anchors.right: parent.right; tip: Look.t("cancel"); onClicked: chat.reply = null }
        }
        Rectangle {
          visible: chat.sharing; width: parent.width; height: Math.min(Look.px(230), sl.contentHeight); radius: Look.r(14); color: Look.hush
          Scroll {
            id: sl
            anchors.fill: parent
            readonly property var l: chat.f ? Store.todo.filter(function (t) { return t.personId === chat.f.person && !Store.shareOf(t.id) }) : []
            Repeater {
              model: sl.l
              delegate: Rectangle { required property var modelData; width: parent.width; height: Look.px(38); radius: Look.r(12); color: sm.containsMouse ? Look.hover : "transparent"; T { x: Look.px(13); width: parent.width - 2 * x; anchors.verticalCenter: parent.verticalCenter; text: Look.t(modelData.owner === "them" ? "share.ask" : "share.show").arg(modelData.title); size: 14 } MouseArea { id: sm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { chat.sharing = false; Store.share(chat.f.id, parent.modelData.id) } } }
            }
            Btn { kind: "plain"; icon: "plus"; label: chat.f ? Look.t("share.new").arg(Store.called(chat.f)) : ""; onClicked: Nav.create({ personId: chat.f.person, owner: "them", friend: chat.f.id }) }
          }
        }
        Row {
          id: say
          width: parent.width; spacing: Look.px(4)
          Btn { id: s1; kind: "icon"; icon: "check"; tip: Look.t("share.task"); on: chat.sharing; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(4); onClicked: chat.sharing = !chat.sharing }
          Btn { id: s2; kind: "icon"; icon: "image"; tip: Look.t("send.picture"); enabled: !Store.working; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(4); onClicked: { var f = chat.f.id; Store.picture(function (p) { Store.send(f, { kind: "photo", fileId: p.fileId, w: p.w, h: p.h, url: p.url }) }) } }
          Field { id: box; visible: !Store.recording; width: say.width - s1.width - s2.width - go.width - say.spacing * 3; multi: false; least: 42; radius: Look.r(20); max: 4000; hint: chat.f ? Look.t("message.to").arg(Store.called(chat.f)) : ""; onSent: chat.send(); text: Nav.message; onEdited: function (t) { Nav.message = t }
            Connections { target: Nav; function onTyping() { box.focusIt() } } }
          Rectangle {
            visible: Store.recording; width: box.width; height: Look.px(42); radius: Look.r(20); color: Look.hush
            property int secs: 0
            Timer { interval: 250; running: Store.recording; repeat: true; triggeredOnStart: true; onTriggered: parent.secs = (Date.now() - Store.recordedFrom) / 1000 }
            Rectangle { x: Look.px(16); anchors.verticalCenter: parent.verticalCenter; width: Look.px(9); height: width; radius: width / 2; color: Look.red }
            T { x: Look.px(34); anchors.verticalCenter: parent.verticalCenter; text: Look.t("recording").arg(When.left(parent.secs)) }
            Btn { kind: "plain"; label: Look.t("cancel"); anchors { right: parent.right; rightMargin: Look.px(4); verticalCenter: parent.verticalCenter } onClicked: Store.stopRecording(null) }
          }
          Btn {
            id: go
            readonly property bool talk: !Store.recording && box.text.trim() === ""
            kind: "icon"; icon: talk ? "mic" : "send"; implicitHeight: Look.px(40); enabled: !Store.working; anchors.bottom: parent.bottom; anchors.bottomMargin: 1
            tip: Look.t(talk ? "record" : "send"); color: talk ? (hovered ? Look.hover : "transparent") : Look.accent; ink: talk ? Look.fg : Look.accentInk
            onClicked: { if (talk) return Store.record(); if (!Store.recording) return chat.send(); var f = chat.f.id; Store.stopRecording(function (m) { Store.send(f, m) }) }
          }
        }
      }
    }
  }
}
