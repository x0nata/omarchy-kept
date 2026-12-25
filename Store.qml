pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "Kept.js" as K

// Your Kept account on this computer: a copy of everything, kept in ~/.local/state/kept
// so it opens at once and works offline, and the changes that still have to go up.
// It talks to Kept's own server only, with a secret made here (see link()).
Singleton {
  id: root

  readonly property string dir: Quickshell.env("KEPT_STATE_DIR") || Quickshell.env("HOME") + "/.local/state/kept"
  readonly property string api: Quickshell.env("KEPT_API") || "https://hardy-opossum-324.convex.cloud"
  readonly property string site: Quickshell.env("KEPT_SITE") || "https://kept-two-opal.vercel.app"

  // start → link (nobody let this computer in) → wait (the browser is asking) → on
  property string phase: "start"
  property string code: ""
  property bool offline: false
  property bool loaded: false // the first sync is through
  property bool open: false // the panel is up: look for changes more often
  property string token: ""
  property string linkUrl: ""

  /* ---------- this computer's own settings ---------- */
  readonly property var defaults: ({ float: true, side: "right", size: 1, radius: 22, bar: "count", view: "list", views: { list: true, bubbles: true, heat: true, day: true, focus: true, matrix: true }, bubbles: "pri", feel: "soap", upcoming: "agenda", vision: "board", people: "chats", groupBy: "date", section: "", board: "", remind: false, refresh: true, timer: 25 })
  property var set: defaults
  function change(p) { set = K.assign(set, p); if (phase !== "start") prefsFile.setText(JSON.stringify(set, null, 1)) }
  readonly property var views: K.VIEWS.filter(function (v) { return set.views[v] !== false })

  /* ---------- everything, by kind and id ---------- */
  property var rows: blank()
  property var stamp: ({}) // "kind:id" → when it last changed
  property var outbox: ({}) // "kind:id" → { data, updatedAt, base, fileId }
  property var ops: [] // things to tell friends, in order
  property var hist: [] // what you did here, newest first
  property var timer: null // { task, len, left, end, paused }
  property int seq: 0
  property string user: ""
  function blank() { var o = {}; K.KINDS.forEach(function (k) { o[k] = {} }); return o }
  function list(kind) { var o = rows[kind], out = []; for (var k in o) out.push(o[k]); return out }

  readonly property var none: K.newTask({ id: "", createdAt: 0 })
  readonly property var tasks: list("tasks")
  readonly property var task: rows.tasks
  readonly property var sections: list("sections").sort(function (a, b) { return a.order - b.order })
  readonly property var people: list("people").sort(function (a, b) { return a.name < b.name ? -1 : 1 })
  readonly property var goals: list("goals").sort(function (a, b) { return a.createdAt - b.createdAt })
  readonly property var boards: list("boards").sort(function (a, b) { return a.order - b.order })
  readonly property var links: list("links").filter(function (l) { return l.state === "on" }).sort(function (a, b) { return b.last - a.last })
  readonly property var asking: list("links").filter(function (l) { return l.state === "got" })
  readonly property int unread: links.reduce(function (n, l) { return n + (l.muted ? 0 : l.unread) }, 0)
  // hidden sections stay out of everything but their own page
  readonly property var shown: tasks.filter(function (t) { var s = rows.sections[t.sectionId]; return s && !s.hidden })
  readonly property var todo: shown.filter(function (t) { return !t.done }).sort(K.sort)
  readonly property var due: todo.filter(function (t) { return t.due && t.due <= today && t.owner === "me" })
  readonly property bool h12: !rows.prefs.prefs || rows.prefs.prefs.hour12 !== false
  readonly property string first: rows.prefs.prefs && rows.prefs.prefs.weekStart === "Sun" ? "Sun" : "Mon"

  property string today: K.ymd(new Date())
  property string clock: "00:00"
  function tick() {
    var d = new Date()
    today = K.ymd(d); clock = K.pad(d.getHours()) + ":" + K.pad(d.getMinutes())
    if (set.remind) remind(d.getTime())
    minute.interval = 60050 - (d.getTime() % 60000)
  }
  Timer { id: minute; interval: 1000; running: root.phase !== "start"; repeat: true; triggeredOnStart: true; onTriggered: root.tick() }

  /* ---------- your changes ---------- */
  property var toast: null // { text, undo }
  Timer { id: toastEnd; interval: 6000; onTriggered: root.toast = null }
  function say(text, undo) { toast = { text: text, undo: !!undo }; toastEnd.restart() }

  // writes = [[kind, id, data or null, fileId?]]; what = a word for History
  function write(writes, what, title, quiet) {
    var next = K.assign(rows, {}), box = K.assign(outbox, {}), st = K.assign(stamp, {}), before = []
    writes.forEach(function (w) {
      var kind = w[0], id = w[1], key = kind + ":" + id, old = rows[kind][id] || null
      before.push([kind, id, old])
      next[kind] = K.assign(next[kind], {})
      if (w[2]) next[kind][id] = w[2]; else delete next[kind][id]
      var e = { data: w[2], updatedAt: Math.max(Date.now(), (stamp[key] || 0) + 1) }
      if (w[3]) e.fileId = w[3]
      // a task a friend knows about too: the server puts both your changes together
      if (outbox[key]) { if (outbox[key].base) e.base = outbox[key].base; if (!e.fileId && outbox[key].fileId) e.fileId = outbox[key].fileId }
      else if (kind === "tasks" && old && shareOf(id)) e.base = old
      box[key] = e; st[key] = e.updatedAt
    })
    stamp = st; outbox = box; rows = next
    if (what) {
      var h = hist[0], id0 = writes[0][1]
      if (what === "changed" && h && h.what === what && h.id === id0 && Date.now() - h.at < 300000) hist = [K.assign(h, { title: title, at: Date.now() })].concat(hist.slice(1))
      else hist = [{ what: what, title: title, id: id0, at: Date.now(), before: before }].concat(hist).slice(0, 80)
      if (!quiet) say(Look.t("did." + what).arg(title), true)
    }
    save(); soon.restart()
  }
  function undo(i) {
    var h = hist[i || 0]
    if (!h) return
    var l = hist.slice(); l.splice(i || 0, 1); hist = l
    write(h.before, "", "")
    say(Look.t("did.undone").arg(h.title))
  }

  function patch(id, p) { var t = task[id]; if (t) write([["tasks", id, K.assign(t, p)]], "changed", p.title || t.title, true) }
  function setDone(id, done) {
    var t = task[id]
    if (!t || t.done === done) return
    if (!done) return write([["tasks", id, K.assign(t, { done: false, doneAt: null })]], "reopened", t.title)
    write(K.finish(t, today, Date.now()).map(function (x) { return ["tasks", x.id, x] }), "done", t.title)
    if (timer && timer.task === id) timer = null
  }
  function moveTo(id, day) { var t = task[id]; if (t && t.due !== day) write([["tasks", id, K.move(t, day)]], day === K.addDays(today, 1) ? "tomorrow" : "moved", t.title) }
  function later(id) { moveTo(id, K.addDays(today, 1)) }
  function drop(id) { var t = task[id]; if (t) write([["tasks", id, null]], "deleted", t.title) }
  function add(p, friend) {
    var t = K.newTask(p)
    write([["tasks", t.id, t]], "added", t.title)
    if (friend) op("share", { friend: friend, id: K.uid(), task: t.id })
    return t.id
  }
  function copy(id) { var t = task[id]; return t ? add(K.assign(t, { id: K.uid(), done: false, doneAt: null, moved: 0, createdAt: Date.now() })) : "" }
  function put(kind, data, file) { write([[kind, data.id, data, file]], "", "") }
  function away(kind, id, what, title) { write([[kind, id, null]], what || "", title || "") }
  function addPerson(name) { var p = { id: K.uid(), name: name.trim().slice(0, 60), color: K.PALETTE[people.length * 3 % 10], createdAt: Date.now() }; put("people", p); return p.id }
  function section(id) { return rows.sections[id] || { id: "", name: "", icon: "layers", color: "#6b6f78" } }
  function inSection(id) { return tasks.filter(function (t) { return !t.done && t.sectionId === id }).sort(K.sort) }
  function startSection() { return rows.sections[set.section] && !rows.sections[set.section].hidden ? set.section : (sections.filter(function (s) { return !s.hidden })[0] || { id: "" }).id }

  /* ---------- friends ---------- */
  function linkOfPerson(id) { for (var i = 0; i < links.length; i++) if (links[i].person === id) return links[i]; return null }
  // what you call a friend: the name you gave them, else their username
  function called(f) { return f ? (rows.people[f.person] || f).name : "" }
  function shareOf(id) { var s = rows.shares; for (var k in s) if (s[k].task === id && s[k].state !== "gone") return s[k]; return null }
  function messages(friend) { return list("msgs").filter(function (m) { return m.chat === friend }).sort(function (a, b) { return a.at - b.at }).slice(-120) }
  function op(fn, args) { ops = ops.concat([{ fn: fn, args: args }]); save(); soon.restart() }
  function local(kind, id, data) { var n = K.assign(rows, {}); n[kind] = K.assign(n[kind], {}); if (data) n[kind][id] = data; else delete n[kind][id]; rows = n }
  function send(friend, m) {
    var id = K.uid(), msg = K.assign(m, { id: id, chat: friend, me: true, at: Date.now(), st: "wait" })
    local("msgs", friend + ":" + id, msg)
    var a = { friend: friend, id: id }
    ;["kind", "text", "reply", "fileId", "w", "h", "len", "wave"].forEach(function (k) { if (m[k] !== undefined) a[k] = m[k] })
    op("send", a)
  }
  function again(m) {
    local("msgs", m.chat + ":" + m.id, null)
    var a = {}; for (var k in m) if (["id", "chat", "me", "at", "st"].indexOf(k) < 0) a[k] = m[k]
    send(m.chat, a)
  }
  function seen(friend) {
    var l = rows.links[friend]
    if (!l || !l.unread) return
    local("links", friend, K.assign(l, { unread: 0, read: l.last }))
    op("read", { friend: friend, at: l.last })
  }
  function share(friend, id) { op("share", { friend: friend, id: K.uid(), task: id }) }
  function answer(s, yes) { local("shares", s.with + ":" + s.id, K.assign(s, { state: yes ? "accepted" : "declined" })); op("answer", { friend: s.with, id: s.id, yes: yes }) }

  /* ---------- the server ---------- */
  property bool busy: false
  property int waits: 0
  Component { id: guard; Timer { running: true } }
  // done(value, error): error is "" when it worked, "net" when nobody answered, else what the server said
  function call(kind, fn, args, done) {
    var x = new XMLHttpRequest(), over = false, t = guard.createObject(root, { interval: 20000 })
    function end(v, e) { if (over) return; over = true; t.destroy(); offline = e === "net"; done(v, e) }
    t.triggered.connect(function () { x.abort(); end(null, "net") })
    x.onreadystatechange = function () {
      if (x.readyState !== XMLHttpRequest.DONE) return
      var r = null
      try { if (x.responseText.length < 40000000) r = JSON.parse(x.responseText) } catch (e) { }
      if (r && r.status === "success") end(r.value, "")
      else if (r && r.status === "error") end(null, typeof r.errorData === "string" ? r.errorData : "server")
      else end(null, "net")
    }
    x.open("POST", api + "/api/" + kind)
    x.setRequestHeader("Content-Type", "application/json")
    x.send(JSON.stringify({ path: "desktop:" + fn, args: K.assign({ token: token }, args || {}), format: "json" }))
  }
  function sync() {
    if (busy || !token || (phase !== "on" && phase !== "wait")) return
    busy = true
    call("query", "head", {}, function (h, e) {
      if (e) return end()
      if (!h) { if (phase === "on") { reset(); phase = "link" } return end() }
      if (h.user !== user) { if (user) reset(); user = h.user }
      phase = "on"
      push(function () { h.seq > seq || waits ? pull() : end() })
    })
  }
  function end() { busy = false; if (!offline && phase === "on") loaded = true }
  function push(then) {
    var keys = Object.keys(outbox).slice(0, 40)
    if (!keys.length) return tell(then)
    var sent = outbox
    call("mutation", "push", {
      changes: keys.map(function (k) {
        var e = sent[k], i = k.indexOf(":"), c = { kind: k.slice(0, i), rid: k.slice(i + 1), data: e.data, updatedAt: e.updatedAt }
        if (e.base) c.base = e.base
        if (e.fileId) c.fileId = e.fileId
        return c
      })
    }, function (v, e) {
      if (e === "net") return end()
      waits = 1
      // changed again meanwhile: that goes next. Refused by the server: keeping it would block the rest
      var box = K.assign(outbox, {})
      keys.forEach(function (k) { if (box[k] && box[k].updatedAt === sent[k].updatedAt) delete box[k] })
      outbox = box
      if (e) say(Look.t("problem.refused"))
      save(); push(then)
    })
  }
  function tell(then) {
    if (!ops.length) return then()
    var o = ops[0]
    call("mutation", o.fn, o.args, function (v, e) {
      if (e === "net") return end()
      waits = 1
      ops = ops.slice(1)
      if (e) {
        var key = o.args.friend + ":" + o.args.id, m = rows.msgs[key]
        if (o.fn === "send" && m) local("msgs", key, K.assign(m, { st: "fail" }))
        else say(Look.t("problem.refused"))
      }
      save(); tell(then)
    })
  }
  function pull() {
    waits = 0
    call("query", "pull", { since: seq }, function (l, e) {
      if (e || !Array.isArray(l)) return end()
      var next = K.assign(rows, {}), st = K.assign(stamp, {}), copied = {}, to = seq
      l.forEach(function (r) {
        if (!r || typeof r.seq !== "number" || typeof r.rid !== "string" || r.rid.length > 200) return
        to = Math.max(to, r.seq)
        var key = r.kind + ":" + r.rid
        if (K.KINDS.indexOf(r.kind) < 0 || (outbox[key] && outbox[key].updatedAt > r.updatedAt)) return
        if (!copied[r.kind]) { next[r.kind] = K.assign(next[r.kind], {}); copied[r.kind] = true }
        var d = r.data === null ? null : K.clean(r.kind, r.data)
        if (d) { if (typeof r.fileUrl === "string" && r.fileUrl.indexOf(api + "/") === 0) d.url = r.fileUrl; next[r.kind][r.rid] = d } else delete next[r.kind][r.rid]
        st[key] = r.updatedAt
      })
      var more = l.length >= 300 && to > seq
      seq = to; stamp = st; rows = next
      save()
      more ? pull() : end()
    })
  }
  Timer { interval: root.phase === "wait" ? 2500 : root.open ? 4000 : 60000; running: root.phase === "wait" || (root.phase === "on" && (root.open || root.set.refresh)); repeat: true; triggeredOnStart: true; onTriggered: root.sync() }
  Timer { id: soon; interval: 350; onTriggered: root.busy ? restart() : root.sync() }
  Timer { interval: 900000; running: root.phase === "wait"; onTriggered: root.phase = "link" }

  /* ---------- letting this computer in ---------- */
  // The secret is made here and goes to Kept's server only. The browser is given its fingerprint, which opens nothing.
  function link() { if (!maker.running) maker.running = true }
  Process {
    id: maker
    command: ["sh", "-c", "umask 077; f=\"$1/token\"; [ -s \"$f\" ] || head -c 32 /dev/urandom | od -An -vtx1 | tr -d ' \\n' > \"$f\"; cat \"$f\"; echo; tr -d '\\n' < \"$f\" | sha256sum | cut -c1-64; uname -n", "sh", root.dir]
    stdout: StdioCollector {
      onStreamFinished: {
        var l = text.split("\n")
        if (!/^[0-9a-f]{64}$/.test(l[0]) || !/^[0-9a-f]{64}$/.test(l[1])) return root.say(Look.t("problem.secret"))
        root.token = l[0]
        root.code = (l[1].slice(0, 3) + " " + l[1].slice(3, 6)).toUpperCase()
        root.linkUrl = root.site + "/#desktop=" + l[1] + "&name=" + encodeURIComponent((l[2] || "").slice(0, 40))
        root.phase = "wait"
        root.browse(root.linkUrl)
      }
    }
  }
  function browse(url) { Quickshell.execDetached(["xdg-open", url]) }
  function leave() {
    call("mutation", "leave", {}, function (v, e) {
      if (e === "net") return root.say(Look.t("problem.offline"))
      reset(); phase = "link"; token = ""; forget.running = true
    })
  }
  Process { id: forget; command: ["sh", "-c", "rm -f -- \"$1/token\" \"$1/voice.wav\" \"$1/voice.wav.m4a\" \"$1\"/picture-*.jpg", "sh", root.dir] }
  function reset() { rows = blank(); stamp = {}; outbox = {}; ops = []; hist = []; timer = null; seq = 0; user = ""; loaded = false; save() }

  /* ---------- on disk ---------- */
  function save() { later1.restart() }
  function saveNow() {
    if (phase === "start") return
    later1.stop()
    var calm = {}
    for (var k in rows.msgs) if (rows.msgs[k].st !== "fail") calm[k] = rows.msgs[k]
    cacheFile.setText(JSON.stringify({ v: 1, api: api, user: user, seq: seq, rows: K.assign(rows, { msgs: calm }), stamp: stamp, outbox: outbox, ops: ops, hist: hist, timer: timer }))
  }
  onTimerChanged: if (phase !== "start") save()
  Timer { id: later1; interval: 500; onTriggered: root.saveNow() }
  Component.onDestruction: if (later1.running) saveNow()
  FileView { id: cacheFile; blockLoading: true; blockWrites: true; printErrors: false }
  FileView { id: prefsFile; blockLoading: true; printErrors: false }
  Process {
    running: true
    command: ["sh", "-c", "umask 077; mkdir -p \"$1\" && chmod 700 \"$1\"; find \"$1\" -maxdepth 1 -name 'picture-*.jpg' -mtime +2 -delete; cat \"$1/token\" 2>/dev/null", "sh", root.dir]
    stdout: StdioCollector {
      onStreamFinished: {
        var had = text.trim()
        cacheFile.path = root.dir + "/cache.json"; prefsFile.path = root.dir + "/settings.json"
        try { root.set = K.assign(root.defaults, JSON.parse(prefsFile.text())) } catch (e) { }
        try {
          var c = JSON.parse(cacheFile.text())
          if (had && c.v === 1 && c.api === root.api) {
            root.stamp = c.stamp; root.outbox = c.outbox; root.ops = c.ops; root.hist = c.hist; root.seq = c.seq; root.user = c.user
            root.rows = K.assign(root.blank(), c.rows)
            root.timer = c.timer
          }
        } catch (e) { }
        if (/^[0-9a-f]{64}$/.test(had)) { root.token = had; root.phase = root.user ? "on" : "wait" } else root.phase = "link"
        root.loaded = root.sections.length > 0
      }
    }
  }

  /* ---------- timer and reminders ---------- */
  property int left: 0 // seconds
  function startTimer(id, mins) { change({ timer: mins }); timer = { task: id, len: mins * 60, end: Date.now() + mins * 60000, left: mins * 60, paused: false }; count() }
  function pauseTimer() { timer = timer.paused ? K.assign(timer, { paused: false, end: Date.now() + left * 1000 }) : K.assign(timer, { paused: true, left: left }) }
  function moreTimer() { timer = K.assign(timer, { len: timer.len + 300, left: timer.left + 300, end: timer.end + 300000 }); count() }
  function count() {
    if (!timer) return
    left = timer.paused ? timer.left : Math.max(0, Math.ceil((timer.end - Date.now()) / 1000))
    if (left > 0 || timer.paused) return
    var t = task[timer.task]
    timer = null
    note(Look.t("timer.over"), t ? t.title : "")
    Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/complete.oga"])
  }
  Timer { interval: 500; running: !!root.timer; repeat: true; triggeredOnStart: true; onTriggered: root.count() }
  function note(title, body) {
    // the notification's body reads markup, so a title that looks like it is written out
    Quickshell.execDetached(["omarchy-notification-send", "--app-name", "Kept", "-g", "\u{F012C}", title, body.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")])
  }
  property double told: Date.now()
  function remind(now) {
    var from = Math.max(told, now - 600000)
    todo.forEach(function (t) { var at = K.remindAt(t); if (at > from && at <= now && t.owner === "me") note(t.time ? K.clock(t.time, h12) : Look.t("today"), t.title) })
    told = now
  }

  /* ---------- pictures and voice ---------- */
  property bool picking: false // a window of its own is up: the panel stays, and steps aside
  property string working: ""
  property var onPicture: null
  function picture(then) { onPicture = then; picking = true; picker.running = true }
  Process {
    id: picker
    command: ["zenity", "--file-selection", "--title=" + Look.t("pick.title"), "--file-filter=" + Look.t("pick.kind") + " | *.jpg *.jpeg *.png *.webp *.gif *.heic *.avif *.JPG *.JPEG *.PNG"]
    stdout: StdioCollector { onStreamFinished: { root.picking = false; var f = text.replace(/\n$/, ""); if (f) root.usePicture(f) } }
  }
  function usePicture(file) { working = "picture"; shrink.command = ["sh", "-c", "umask 077; o=\"$2/$3.jpg\"; magick \"$1[0]\" -auto-orient -resize '1600x1600>' -strip -background white -flatten -quality 84 \"jpg:$o\" && magick identify -format '%w %h' \"$o\" && echo && echo \"$o\"", "sh", file, dir, "picture-" + Date.now()]; shrink.running = true }
  Process {
    id: shrink
    stdout: StdioCollector {
      onStreamFinished: {
        var l = text.split("\n"), d = (l[0] || "").split(" ").map(Number)
        if (!l[1] || !(d[0] > 0)) { root.working = ""; return root.say(Look.t("problem.picture")) }
        root.upload(l[1], "image/jpeg", function (id) { if (root.onPicture) root.onPicture({ fileId: id, w: d[0], h: d[1], url: "file://" + l[1] }) })
      }
    }
  }
  property var onUpload: null
  function upload(file, type, then) {
    call("mutation", "uploadUrl", {}, function (url, e) {
      if (e || typeof url !== "string" || url.indexOf(api + "/") !== 0) { working = ""; return say(Look.t("problem.offline")) }
      onUpload = then
      up.command = ["curl", "--silent", "--fail", "--max-time", "90", "--proto", "=https,http", "-H", "Content-Type: " + type, "--data-binary", "@" + file, "--", url]
      up.running = true
    })
  }
  Process {
    id: up
    stdout: StdioCollector {
      onStreamFinished: {
        var id = ""
        try { id = JSON.parse(text).storageId } catch (e) { }
        root.working = ""
        if (id) root.onUpload(id); else root.say(Look.t("problem.offline"))
      }
    }
  }
  property bool recording: false
  property double recordedFrom: 0
  property var onVoice: null
  readonly property string voiceFile: dir + "/voice.wav"
  function record() { recordedFrom = Date.now(); recording = true; mic.running = true }
  function stopRecording(then) { onVoice = then; mic.signal(2) }
  Process {
    id: mic
    command: ["timeout", "-s", "INT", "300", "pw-record", "--rate", "48000", "--channels", "1", root.voiceFile]
    onExited: { root.recording = false; if (root.onVoice) { root.working = "voice"; bars.running = true } else Quickshell.execDetached(["rm", "-f", "--", root.voiceFile]) }
  }
  // the message as every phone plays it, its length, and how loud each of its 40 bars is
  Process {
    id: bars
    command: ["sh", "-c", "umask 077; ffmpeg -v error -y -i \"$1\" -ac 1 -c:a aac -b:a 96k -movflags +faststart \"$1.m4a\" && ffmpeg -v error -i \"$1\" -ac 1 -ar 2000 -f s16le - | od -An -v -td2 -w2 | awk '{v=$1<0?-$1:$1; a[NR]=v} END{print NR/2000; for(i=0;i<40;i++){m=0; for(j=int(i*NR/40)+1;j<=int((i+1)*NR/40);j++) if(a[j]>m) m=a[j]; print m}}'; rm -f -- \"$1\"", "sh", root.voiceFile]
    stdout: StdioCollector {
      onStreamFinished: {
        var l = text.trim().split("\n").map(Number), len = l.shift(), then = root.onVoice
        root.onVoice = null
        if (!(len >= 0.5) || l.length !== 40) { root.working = ""; return root.say(Look.t("problem.voice")) }
        var top = Math.max.apply(null, l.concat([1600]))
        root.upload(root.voiceFile + ".m4a", "audio/mp4", function (id) { then({ kind: "voice", fileId: id, len: Math.round(len * 10) / 10, wave: l.map(function (n) { return Math.round(n / top * 100) }) }) })
      }
    }
  }
}
