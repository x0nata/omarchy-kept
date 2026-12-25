pragma Singleton
import QtQuick
import Quickshell
import "Kept.js" as K

// Which card is up, and what is on it. One panel is open at a time, so there is one of this.
Singleton {
  id: root
  readonly property var cards: ["today", "upcoming", "sections", "people", "vision", "progress"]
  readonly property var tools: ["timer", "history", "search", "settings"]
  property string page: "today"
  property string card: "today" // the card this page belongs to
  property string id: "" // the open task, section or friend
  property string day: Store.today
  property int year: new Date().getFullYear()
  property int month: new Date().getMonth()
  property string query: ""
  property string message: ""
  property string field: "" // the part of a task being chosen
  property var draft: null
  property var back: []
  property bool quiet: false // moved by a key: no motion
  signal typing() // something wants the first text field

  function go(p, i) {
    if (page === p && (i || "") === id) return
    field = ""
    if (page !== "new") back = back.concat([{ page: page, id: id }]).slice(-12)
    set(p, i)
  }
  function set(p, i) {
    id = i || ""; page = p
    if (cards.indexOf(p) >= 0) { card = p; back = [] } else if (p === "section") card = "sections"
    field = ""
  }
  function leave() { var l = back.slice(), b = l.pop() || { page: card, id: "" }; set(b.page, b.id); if (cards.indexOf(b.page) < 0) back = l }
  // the open task went away, here or on the phone
  function check() { if (page === "task" && !Store.task[id]) leave() }
  function task(i) { go("task", i) }
  function create(p) {
    var from = { sectionId: page === "section" ? id : Store.startSection(), due: page === "upcoming" ? day : Store.today, raw: "" }
    draft = K.newTask(K.assign(from, p || {}))
    go("new")
  }
  function nextView(step) { var l = Store.views, i = l.indexOf(Store.set.view); if (l.length) Store.change({ view: l[(i + step + l.length) % l.length] }) }
  onDayChanged: { var d = K.parse(day || Store.today); // no day is open: this month
    year = d.getFullYear(); month = d.getMonth() }
}
