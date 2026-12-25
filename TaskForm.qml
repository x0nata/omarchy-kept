import QtQuick
import "Kept.js" as K

// A new task like a pass you fill in, and the same for one that exists: there, every change counts at once.
Item {
  id: root
  readonly property bool fresh: Nav.page === "new"
  readonly property var t: (fresh ? Nav.draft : Store.task[Nav.id]) || Store.none
  readonly property var sec: Store.section(t.sectionId)
  readonly property var friend: t.personId ? Store.linkOfPerson(t.personId) : null
  readonly property var shared: fresh ? null : Store.shareOf(t.id)
  readonly property var said: fresh ? K.when(title.text, new Date()) : null // a date in the words
  property bool own: false // the day was picked by hand: the words no longer decide it
  readonly property string due: said && !own ? said.due : t.due || ""
  readonly property string time: said && !own ? said.time || "" : t.time || ""
  readonly property bool gone: !fresh && !Store.task[Nav.id]
  onGoneChanged: if (gone) Qt.callLater(Nav.check)
  function set(p) { if (fresh) Nav.draft = K.assign(Nav.draft, p); else Store.patch(t.id, p) }
  function setWhen(d, h) {
    if (fresh && !own) { own = true; if (said) title.text = said.title }
    var p = { due: d || null, time: d ? h || null : null, notified: false }
    if (!d) { p.repeat = "none"; p.remind = null }
    if (!fresh && t.due && d && d > t.due) p.moved = t.moved + 1
    set(p)
  }
  function save() {
    var n = (said && !own ? said.title : title.text).replace(/\s+/g, " ").trim()
    if (!n) return title.focusIt()
    var p = K.assign(Nav.draft, { title: n, note: note.text.trim(), due: due || null, time: time || null }), f = p.friend
    delete p.raw; delete p.friend
    if (p.note.length > 20000) p.note = p.note.slice(0, 20000)
    if (step.text.trim()) p.steps = p.steps.concat([{ id: K.uid(), title: step.text.trim(), done: false }])
    Store.change({ section: p.sectionId })
    Store.add(p, f || "")
    Nav.leave()
  }
  Component.onCompleted: { title.text = fresh ? Nav.draft.raw || Nav.draft.title : t.title; note.text = t.note; if (fresh) title.focusIt(); own = fresh && !!Nav.draft.time }
  Component.onDestruction: if (!fresh && !gone) flush()
  function flush() { var n = title.text.replace(/\s+/g, " ").trim(), p = {}, now = Store.task[t.id]; if (!now) return; if (n && n !== now.title) p.title = n; if (note.text !== now.note) p.note = note.text; if (Object.keys(p).length) Store.patch(t.id, p) }
  Timer { id: typed; interval: 900; onTriggered: root.flush() }
  Connections { target: Store; function onOpenChanged() { if (!root.fresh) root.flush() } }
  Connections { target: Nav; function onTyping() { title.focusIt() } }

  Head {
    id: head
    back: !root.fresh; small: root.fresh || !root.shared ? "" : Look.t("share." + root.shared.state)
    title: Look.t(root.fresh ? "new.title" : root.t.done ? "task.done" : "task.title")
    Btn { visible: !root.fresh; kind: "icon"; icon: "clock"; tip: Look.t("timer.start"); onClicked: { Store.startTimer(root.t.id, Store.set.timer); Nav.go("timer") } }
    Btn { visible: !root.fresh; kind: "icon"; icon: "copy"; tip: Look.t("task.copy"); onClicked: { root.flush(); var c = Store.copy(root.t.id); Nav.leave(); Nav.task(c) } }
    Btn { visible: !root.fresh; kind: "icon"; icon: "trash"; tip: Look.t("delete"); onClicked: { var i = root.t.id; Nav.leave(); Store.drop(i) } }
  }
  Scroll {
    anchors { top: head.bottom; topMargin: Look.px(8); left: parent.left; right: parent.right; bottom: foot.top; bottomMargin: Look.px(8) }
    spacing: Look.px(10)
    Field { id: title; width: parent.width - Look.px(12); x: Look.px(6); bare: true; size: 23; bold: 700; least: 40; max: 500; hint: Look.t("new.hint"); onEdited: function (x) { if (root.fresh) Nav.draft = K.assign(Nav.draft, { raw: x }); else typed.restart() } onSent: root.fresh ? root.save() : root.flush() }
    Grid {
      id: pass
      width: parent.width; columns: 2; spacing: Look.px(6)
      Repeater {
        model: ["section", "date", "time", "priority", "repeat", "remind", "person"].concat(root.t.personId ? ["owner"] : [])
        delegate: Rectangle {
          id: tile
          required property string modelData
          readonly property bool on: Nav.field === modelData
          readonly property string value: ({ section: root.sec.name, date: When.day(root.due || null), time: When.time(root.time), priority: Look.t("pri." + root.t.priority), repeat: Look.t("repeat." + root.t.repeat), remind: When.remind(root.t.remind), person: root.t.personId && Store.rows.people[root.t.personId] ? Store.rows.people[root.t.personId].name : Look.t("noone"), owner: Look.t("owner." + root.t.owner) })[modelData]
          readonly property bool asked: !!root.said && !root.own && (modelData === "date" || (modelData === "time" && !!root.said.time))
          width: (pass.width - pass.spacing) / 2; height: Look.px(56); radius: Look.r(14)
          color: on ? Qt.alpha(Look.fg, 0.17) : tm.containsMouse ? Look.hover : Look.hush
          border.width: activeFocus || asked ? 2 : 0; border.color: Look.accent
          activeFocusOnTab: true
          Keys.onReturnPressed: tm.clicked(null)
          Keys.onSpacePressed: tm.clicked(null)
          Accessible.role: Accessible.Button; Accessible.name: Look.t("field." + modelData) + ": " + value
          T { x: Look.px(13); y: Look.px(8); text: Look.t("field." + tile.modelData); size: 12.5; color: Look.sub }
          Row { x: Look.px(13); y: Look.px(27); spacing: Look.px(7); Rectangle { visible: tile.modelData === "priority" && root.t.priority > 0; width: Look.px(9); height: width; radius: width / 2; color: Look.pri(root.t.priority); anchors.verticalCenter: parent.verticalCenter } T { text: tile.value; size: 15.5; bold: 600; width: Math.min(implicitWidth, tile.width - Look.px(tile.modelData === "priority" ? 44 : 28)) } }
          SecIc { visible: tile.modelData === "section" && name !== ""; anchors { right: parent.right; rightMargin: Look.px(13); verticalCenter: parent.verticalCenter } name: root.sec.icon; color: Look.ink(root.sec.color); size: 21 }
          MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Nav.field = tile.on ? "" : tile.modelData }
        }
      }
    }
    Loader { width: parent.width; active: Nav.field !== ""; visible: active; sourceComponent: ({ section: secs, date: dates, time: times, priority: pris, repeat: reps, remind: rems, person: folk, owner: owns })[Nav.field] || null }
    Column {
      width: parent.width
      Repeater {
        model: root.t.steps
        delegate: StepRow { required property var modelData; required property int index; step: modelData; edit: true
          onChanged: function (p) { root.set({ steps: root.t.steps.map(function (s, i) { return i === index ? K.assign(s, p) : s }) }) }
          onRemoved: root.set({ steps: root.t.steps.filter(function (s, i) { return i !== index }) }) }
      }
      Row {
        x: Look.px(9); spacing: Look.px(11); width: parent.width - 2 * x
        Ic { name: "plus"; size: 18; color: Look.sub; anchors.verticalCenter: parent.verticalCenter }
        Field { id: step; bare: true; least: 36; width: parent.width - Look.px(29); hint: Look.t("step.add"); size: 14.5; max: 300; onSent: { var s = text.trim(); if (!s) return; text = ""; root.set({ steps: root.t.steps.concat([{ id: K.uid(), title: s, done: false }]) }); Qt.callLater(focusIt) } }
      }
    }
    Field { id: note; width: parent.width; multi: true; least: 66; hint: Look.t("note"); size: 14.5; max: 20000; onEdited: if (!root.fresh) typed.restart(); onSent: if (root.fresh) root.save() }
    Btn { visible: !root.fresh && !!root.friend && !root.shared; icon: "send"; label: root.friend ? Look.t(root.t.owner === "them" ? "share.askThem" : "share.showThem").arg(Store.called(root.friend)) : ""; onClicked: Store.share(root.friend.id, root.t.id) }
    Btn { visible: !root.fresh && root.goals; icon: "target"; label: root.t.goalId && Store.rows.goals[root.t.goalId] ? Store.rows.goals[root.t.goalId].title : Look.t("goal.link"); tip: Look.t("goal.link"); onClicked: { var ids = [null].concat(Store.goals.map(function (g) { return g.id })); root.set({ goalId: ids[(ids.indexOf(root.t.goalId) + 1) % ids.length] }) } }
  }
  readonly property bool goals: Store.goals.length > 0
  Row {
    id: foot
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    spacing: Look.px(8)
    Btn { id: c; implicitHeight: Look.px(42); label: Look.t(root.fresh ? "cancel" : "close"); onClicked: Nav.leave() }
    Btn { kind: "solid"; implicitHeight: Look.px(42); size: 15; width: foot.width - c.width - foot.spacing; icon: root.t.done ? "undo" : "check"; label: Look.t(root.fresh ? "new.add" : root.t.done ? "task.reopen" : "task.finish"); onClicked: { if (root.fresh) return root.save(); root.flush(); var i = root.t.id, d = !root.t.done; Nav.leave(); Store.setDone(i, d) } }
  }

  Component { id: secs; Flow { spacing: Look.px(6); Repeater { model: Store.sections.filter(function (s) { return !s.hidden }); delegate: Btn { required property var modelData; iconKind: "section"; icon: Look.icon("section", modelData.icon, "#000") ? modelData.icon : ""; label: modelData.name; on: root.t.sectionId === modelData.id; onClicked: { root.set({ sectionId: modelData.id }); Nav.field = "" } } } } }
  Component { id: pris; Flow { spacing: Look.px(6); Repeater { model: [1, 2, 3, 0]; delegate: Btn { required property int modelData; label: Look.t("pri." + modelData); ink: modelData ? Look.mix(Look.pri(modelData), Look.fg, 0.75) : Look.fg; on: root.t.priority === modelData; onClicked: { root.set({ priority: modelData }); Nav.field = "" } } } } }
  Component { id: reps; Flow { spacing: Look.px(6); Repeater { model: K.REPEATS; delegate: Btn { required property string modelData; label: Look.t("repeat." + modelData); on: root.t.repeat === modelData; onClicked: { if (modelData !== "none" && !root.due) root.setWhen(Store.today, ""); root.set({ repeat: modelData }); Nav.field = "" } } } } }
  Component { id: rems; Flow { spacing: Look.px(6); Repeater { model: K.REMINDS.length; delegate: Btn { required property int index; readonly property var v: K.REMINDS[index]; label: When.remind(v); on: root.t.remind === v; onClicked: { if (v !== null && !root.due) root.setWhen(Store.today, ""); root.set({ remind: v, notified: false }); Nav.field = "" } } } } }
  Component { id: owns; Flow { spacing: Look.px(6); Repeater { model: ["me", "them"]; delegate: Btn { required property string modelData; label: Look.t("owner." + modelData); on: root.t.owner === modelData; onClicked: { root.set({ owner: modelData }); Nav.field = "" } } } } }
  Component {
    id: folk
    Column {
      spacing: Look.px(8)
      Flow {
        width: parent.width; spacing: Look.px(6)
        Btn { label: Look.t("noone"); on: !root.t.personId; onClicked: { root.set({ personId: null, owner: "me" }); Nav.field = "" } }
        Repeater { model: Store.people; delegate: Btn { required property var modelData; label: modelData.name; on: root.t.personId === modelData.id; onClicked: { root.set({ personId: modelData.id }); Nav.field = "" } } }
      }
      Field { id: who; width: parent.width; hint: Look.t("person.new"); max: 60; onSent: { if (!text.trim()) return; root.set({ personId: Store.addPerson(text) }); Nav.field = "" } }
    }
  }
  Component {
    id: dates
    Column {
      spacing: Look.px(6)
      Flow {
        width: parent.width; spacing: Look.px(6)
        Repeater {
          model: [{ k: "today", d: Store.today }, { k: "tomorrow", d: K.addDays(Store.today, 1) }, { k: "monday", d: K.addDays(Store.today, (8 - K.parse(Store.today).getDay()) % 7 || 7) }, { k: "week", d: K.addDays(Store.today, 7) }, { k: "someday", d: "" }]
          delegate: Btn { required property var modelData; label: Look.t(modelData.k); on: root.due === modelData.d; onClicked: { root.setWhen(modelData.d, root.time); Nav.field = "" } }
        }
      }
      Month { value: root.due; Component.onCompleted: { var d = K.parse(root.due || Store.today); year = d.getFullYear(); month = d.getMonth() } onPicked: function (d) { root.setWhen(d, root.time); Nav.field = "" } }
    }
  }
  Component {
    id: times
    Column {
      id: tp
      spacing: Look.px(8)
      readonly property string h: root.time.slice(0, 2)
      readonly property string m: root.time.slice(3)
      function to(h, m) { root.setWhen(root.due || Store.today, h + ":" + m) }
      Btn { label: Look.t("anytime"); on: !root.time; onClicked: { root.setWhen(root.due, ""); Nav.field = "" } }
      Grid {
        id: hours
        width: parent.width; columns: 6; spacing: Look.px(5)
        Repeater { model: 24; delegate: Btn { required property int index; readonly property string v: K.pad((index + 6) % 24); width: (hours.width - 5 * hours.spacing) / 6; radius: Look.r(11); label: Store.h12 ? K.clock(v + ":00", true) : v; on: tp.h === v; onClicked: tp.to(v, tp.m || "00") } }
      }
      Row {
        id: mins
        visible: root.time !== ""; width: parent.width; spacing: Look.px(5)
        Repeater { model: ["00", "10", "15", "20", "30", "40", "45", "50"]; delegate: Btn { required property string modelData; width: (mins.width - 7 * mins.spacing) / 8; radius: Look.r(11); label: ":" + modelData; on: tp.m === modelData; onClicked: { tp.to(tp.h, modelData); Nav.field = "" } } }
      }
    }
  }
}
