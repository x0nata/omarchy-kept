.pragma library
// Everything Kept knows about tasks and dates, without any drawing. The rules are
// the app's (src/lib in the Kept project), so both always agree. tests/kept.test.mjs checks it.

var KINDS = ["sections", "people", "tasks", "goals", "boards", "items", "images", "prefs", "links", "shares", "msgs"]
var PALETTE = ["#e0567a", "#e5484d", "#f06a2a", "#d98a1f", "#c99a2e", "#2f9e6b", "#0fa3a3", "#3b6fe0", "#7c5cff", "#8a6cd8", "#6b6f78"]
var REPEATS = ["none", "daily", "weekdays", "weekly", "monthly", "yearly"]
var REMINDS = [null, 0, 10, 60, 1440]
var VIEWS = ["list", "bubbles", "heat", "day", "focus", "matrix"]

function pad(n) { return (n < 10 ? "0" : "") + n }
function ymd(d) { return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()) }
function parse(s) { var p = s.split("-"); return new Date(+p[0], +p[1] - 1, +p[2]) }
function addDays(s, n) { var d = parse(s); d.setDate(d.getDate() + n); return ymd(d) }
function daysBetween(a, b) { return Math.round((parse(b) - parse(a)) / 86400000) }
function isDay(s) { return typeof s === "string" && /^\d{4}-\d\d-\d\d$/.test(s) && !isNaN(parse(s)) }
function isTime(s) { return typeof s === "string" && /^([01]\d|2[0-3]):[0-5]\d$/.test(s) }
function weekStart(day, first) { return addDays(day, -((parse(day).getDay() + (first === "Sun" ? 0 : 6)) % 7)) }
function clock(hm, h12) {
  if (!hm) return ""
  if (!h12) return hm
  var h = +hm.slice(0, 2), m = hm.slice(3)
  return (h % 12 || 12) + (m === "00" ? "" : ":" + m) + (h < 12 ? " AM" : " PM")
}
function minutes(hm) { return +hm.slice(0, 2) * 60 + +hm.slice(3) }
// the six weeks a month page shows
function monthDays(year, month, first) {
  var start = weekStart(ymd(new Date(year, month, 1)), first), out = []
  for (var i = 0; i < 42; i++) out.push(addDays(start, i))
  return out
}

function uid() {
  var s = ""
  for (var i = 0; i < 32; i++) s += (i === 12 ? 4 : i === 16 ? 8 + Math.floor(Math.random() * 4) : Math.floor(Math.random() * 16)).toString(16)
  return s.replace(/^(.{8})(.{4})(.{4})(.{4})(.{12})$/, "$1-$2-$3-$4-$5")
}
function same(a, b) { return JSON.stringify(a === undefined ? null : a) === JSON.stringify(b === undefined ? null : b) }

/* ---------- tasks ---------- */
function newTask(p) {
  var t = { id: uid(), title: "", note: "", sectionId: "", priority: 0, due: null, time: null, remind: null, repeat: "none", personId: null, owner: "me", steps: [], done: false, doneAt: null, goalId: null, moved: 0, notified: false, createdAt: Date.now() }
  for (var k in p) t[k] = p[k]
  return t
}
function rank(p) { return p === 0 ? 4 : p }
function sort(a, b) {
  if (a.done !== b.done) return a.done ? 1 : -1
  var ad = a.due || "9999", bd = b.due || "9999"
  if (ad !== bd) return ad < bd ? -1 : 1
  var at = a.time || "99", bt = b.time || "99"
  if (at !== bt) return at < bt ? -1 : 1
  if (a.priority !== b.priority) return rank(a.priority) - rank(b.priority)
  return a.createdAt - b.createdAt
}
function isLate(t, today, now) { return !t.done && !!t.due && (t.due < today || (t.due === today && !!t.time && !!now && t.time < now)) }
function nextRepeat(due, r, today) {
  var s = due
  do {
    var d = new Date(s + "T00:00:00Z")
    if (r === "daily") d.setUTCDate(d.getUTCDate() + 1)
    else if (r === "weekdays") do d.setUTCDate(d.getUTCDate() + 1); while (d.getUTCDay() === 0 || d.getUTCDay() === 6)
    else if (r === "weekly") d.setUTCDate(d.getUTCDate() + 7)
    else if (r === "monthly") d.setUTCMonth(d.getUTCMonth() + 1)
    else if (r === "yearly") d.setUTCFullYear(d.getUTCFullYear() + 1)
    else return s
    s = d.toISOString().slice(0, 10)
  } while (s < today)
  return s
}
// a finished task, and the next one of its series if it repeats
function finish(t, today, now) {
  var out = [assign(t, { done: true, doneAt: now })]
  if (t.repeat !== "none" && t.due && !t.done)
    out.push(assign(t, { id: uid(), due: nextRepeat(t.due, t.repeat, today), done: false, doneAt: null, notified: false, moved: 0, steps: t.steps.map(function (s) { return assign(s, { done: false }) }), createdAt: now }))
  return out
}
function move(t, due) { return assign(t, { due: due, time: due ? t.time : null, notified: false, moved: (t.moved || 0) + (t.due && due && due > t.due ? 1 : 0) }) }
function assign(a, b) { var o = {}; for (var k in a) o[k] = a[k]; for (k in b) o[k] = b[k]; return o }

/* ---------- views ---------- */
var PRI_W = { 1: 3, 2: 2, 3: 1.35, 0: 1 }
function dueWeight(t, today) {
  if (!t.due) return 0.8
  if (t.due < today) return 3.2
  if (t.due === today) return 2.5
  if (t.due === addDays(today, 1)) return 1.7
  if (t.due <= addDays(today, 7)) return 1.2
  return 0.8
}
function heat(tasks, sections, today) {
  return sections.map(function (s) {
    var ts = tasks.filter(function (t) { return !t.done && t.sectionId === s.id }).sort(function (a, b) { return PRI_W[b.priority] - PRI_W[a.priority] || sort(a, b) })
    return { s: s, ts: ts, w: ts.reduce(function (n, t) { return n + PRI_W[t.priority] * 1.2 }, 0) }
  }).filter(function (g) { return g.ts.length }).sort(function (a, b) { return b.w - a.w })
}
function shade(t, today) { var w = dueWeight(t, today); return w >= 3.2 ? 0.88 : w >= 2.5 ? 0.66 : w >= 1.7 ? 0.44 : w >= 1.2 ? 0.28 : 0.15 }
// do now, plan it, quick ones, maybe later
function matrix(tasks, today) {
  var soon = addDays(today, 2), out = [[], [], [], []]
  tasks.filter(function (t) { return !t.done }).sort(sort).forEach(function (t) {
    var big = t.priority === 1 || t.priority === 2, near = !!t.due && t.due <= soon
    out[big ? (near ? 0 : 1) : near ? 2 : 3].push(t)
  })
  return out
}
function groups(tasks, by, today) {
  if (by === "priority") return [1, 2, 3, 0].map(function (p) { return { k: "p" + p, l: tasks.filter(function (t) { return t.priority === p }) } }).filter(function (g) { return g.l.length })
  if (by === "none") return tasks.length ? [{ k: "all", l: tasks }] : []
  var week = addDays(today, 7)
  var g = { late: [], today: [], week: [], later: [], someday: [] }
  tasks.forEach(function (t) { g[!t.due ? "someday" : t.due < today ? "late" : t.due === today ? "today" : t.due <= week ? "week" : "later"].push(t) })
  return Object.keys(g).map(function (k) { return { k: k, l: g[k] } }).filter(function (x) { return x.l.length })
}
function stats(tasks, today, first) {
  var ws = weekStart(today, first), per = {}, i, d
  tasks.forEach(function (t) { if (t.done && t.doneAt) { var k = ymd(new Date(t.doneAt)); per[k] = (per[k] || 0) + 1 } })
  var days = [], week = 0, last = 0
  for (i = 0; i < 7; i++) { d = addDays(ws, i); days.push({ d: d, n: per[d] || 0 }); week += per[d] || 0; last += per[addDays(ws, i - 7)] || 0 }
  var streak = 0
  for (d = per[today] ? today : addDays(today, -1); per[d]; d = addDays(d, -1)) streak++
  var pr = tasks.filter(function (t) { return t.personId && t.owner === "me" && t.due && (t.done || t.due < today) })
  var kept = pr.filter(function (t) { return t.done && t.doneAt && ymd(new Date(t.doneAt)) <= t.due }).length
  return { days: days, week: week, last: last, streak: streak, promises: pr.length, kept: kept, ws: ws }
}
function goalOf(g, tasks) {
  var l = tasks.filter(function (t) { return t.goalId === g.id })
  if (l.length) { var d = l.filter(function (t) { return t.done }).length; return { v: d / l.length, a: d, b: l.length, linked: true } }
  if (g.target) return { v: Math.max(0, Math.min(1, g.current / g.target)), a: g.current, b: g.target, linked: false }
  return { v: 0, a: 0, b: 0, linked: false }
}
// when a task's reminder goes off, as a time in ms
function remindAt(t) {
  if (t.done || !t.due || typeof t.remind !== "number") return 0
  var d = parse(t.due), h = (t.time || "09:00").split(":")
  return new Date(d.getFullYear(), d.getMonth(), d.getDate(), +h[0], +h[1]).getTime() - t.remind * 60000
}
function search(q, tasks) {
  var words = q.toLowerCase().split(/\s+/).filter(Boolean)
  if (!words.length) return []
  return tasks.filter(function (t) {
    var s = (t.title + " " + t.note + " " + t.steps.map(function (x) { return x.title }).join(" ")).toLowerCase()
    return words.every(function (w) { return s.indexOf(w) >= 0 })
  }).sort(sort).slice(0, 60)
}

/* ---------- "call mom tomorrow at 5pm" ---------- */
var DAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
var MONTHS = ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december"]
var MON = "(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)"
var DOW = "(sun(?:day)?|mon(?:day)?|tue(?:s(?:day)?)?|wed(?:nesday)?|thu(?:rs(?:day)?)?|fri(?:day)?|sat(?:urday)?)"
function ahead(now, m, d) {
  var y = now.getFullYear(), x = new Date(y, m, d)
  if (x.getMonth() !== m) return null
  return ymd(x) < ymd(now) ? ymd(new Date(y + 1, m, d)) : ymd(x)
}
// → { title, due, time } with the date words taken out, or null when there are none
function when(text, now) {
  now = now || new Date()
  var today = ymd(now), due = null, time = null, s = text
  function take(re, f) {
    var m = re.exec(s)
    if (!m) return false
    var r = f(m)
    if (!r) return false
    s = s.slice(0, m.index) + " " + s.slice(m.index + m[0].length)
    return true
  }
  function mon(w) { for (var i = 0; i < 12; i++) if (MONTHS[i].indexOf(w.toLowerCase().slice(0, 3)) === 0) return i; return -1 }
  var B = "(?:^|\\s)(?:on\\s+|by\\s+|this\\s+)?", E = "(?=$|[\\s,.!?])"
  take(new RegExp("(?:^|\\s)in\\s+(\\d{1,3}|an?|one|two|three)\\s+(minute|min|hour|day|week|month)s?" + E, "i"), function (m) {
    var w = { a: 1, an: 1, one: 1, two: 2, three: 3 }[m[1].toLowerCase()], n = w || +m[1], u = m[2].toLowerCase(), d
    if (u === "day") due = addDays(today, n)
    else if (u === "week") due = addDays(today, 7 * n)
    else if (u === "month") { d = new Date(now); d.setMonth(d.getMonth() + n); due = ymd(d) }
    else { d = new Date(now.getTime() + n * (u === "hour" ? 3600000 : 60000)); due = ymd(d); time = pad(d.getHours()) + ":" + pad(d.getMinutes()) }
    return true
  })
  if (!due) take(new RegExp(B + "(\\d{4})-(\\d\\d)-(\\d\\d)" + E), function (m) { var d = m[1] + "-" + m[2] + "-" + m[3]; if (isDay(d) && ymd(parse(d)) === d) due = d; return due })
  if (!due) take(new RegExp(B + "(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?" + MON + E, "i"), function (m) { return (due = +m[1] ? ahead(now, mon(m[2]), +m[1]) : null) })
  if (!due) take(new RegExp(B + MON + "\\s+(\\d{1,2})(?:st|nd|rd|th)?" + E, "i"), function (m) { return (due = +m[2] ? ahead(now, mon(m[1]), +m[2]) : null) })
  if (!due) take(new RegExp(B + "(today|tonight|tomorrow|tmrw|next\\s+week|weekend)" + E, "i"), function (m) {
    var w = m[1].toLowerCase()
    due = w === "tomorrow" || w === "tmrw" ? addDays(today, 1) : w.indexOf("next") === 0 ? addDays(today, 7) : w === "weekend" ? addDays(today, (6 - now.getDay() + 7) % 7) : today
    if (w === "tonight") time = "20:00"
    return true
  })
  if (!due) take(new RegExp("(?:^|\\s)(?:on\\s+|by\\s+|this\\s+)?(next\\s+)?" + DOW + E, "i"), function (m) {
    for (var i = 0; i < 7; i++) if (DAYS[i].indexOf(m[2].toLowerCase().slice(0, 3)) === 0) break
    // short forms double as words ("sun", "sat", "wed"): they count only after "on", "next"…
    if (m[2].length < 4 && !/^\s*(on|by|this|next)\s/i.test(m[0]) && !/^\s*(mon|tue|thu|fri)$/i.test(m[0])) return false
    due = addDays(today, ((i - now.getDay() + 7) % 7 || 7) + (m[1] && (i - now.getDay() + 7) % 7 && (i || 7) > (now.getDay() || 7) ? 7 : 0))
    return true
  })
  function at(h, m, ap) {
    h = +h; m = +(m || 0)
    if (ap) { ap = ap.toLowerCase()[0]; if (h < 1 || h > 12) return false; h = (h % 12) + (ap === "p" ? 12 : 0) }
    if (h > 23 || m > 59) return false
    time = pad(h) + ":" + pad(m)
    return true
  }
  take(new RegExp("(?:^|\\s)(?:at\\s+|by\\s+)?(\\d{1,2})(?::(\\d\\d))?\\s?([ap])\\.?m\\.?" + E, "i"), function (m) { return at(m[1], m[2], m[3]) })
    || take(new RegExp("(?:^|\\s)(?:at\\s+|by\\s+)?(\\d{1,2}):(\\d\\d)" + E), function (m) { return at(m[1], m[2]) })
    || take(new RegExp("(?:^|\\s)(?:at\\s+)?(noon|midnight)" + E, "i"), function (m) { time = m[1].toLowerCase() === "noon" ? "12:00" : "00:00"; return true })
    || take(new RegExp("(?:^|\\s)at\\s+(\\d{1,2})" + E, "i"), function (m) { var h = +m[1]; return at(h > 0 && h < 8 ? h + 12 : h) })
  if (time && !due) due = time <= pad(now.getHours()) + ":" + pad(now.getMinutes()) ? addDays(today, 1) : today
  if (!due) return null
  return { title: s.replace(/\s{2,}/g, " ").replace(/\s+(at|on|by)\s*$/i, "").trim(), due: due, time: time }
}

/* ---------- what comes over the network ---------- */
function text(x, max) { return typeof x === "string" ? x.slice(0, max) : "" }
function num(x, d) { return typeof x === "number" && isFinite(x) ? x : d }
function color(x) { return typeof x === "string" && /^#[0-9a-f]{6}$/i.test(x) ? x : "#6b6f78" }
// a row as the panel may use it, or null when it makes no sense
function clean(kind, d) {
  if (!d || typeof d !== "object") return null
  var o = assign(d, {})
  if (kind === "tasks") {
    o.title = text(d.title, 500); o.note = text(d.note, 20000); o.sectionId = text(d.sectionId, 100)
    o.priority = [1, 2, 3].indexOf(d.priority) < 0 ? 0 : d.priority
    o.due = isDay(d.due) ? d.due : null; o.time = isTime(d.time) ? d.time : null
    o.remind = typeof d.remind === "number" ? d.remind : null
    o.repeat = REPEATS.indexOf(d.repeat) < 0 ? "none" : d.repeat
    o.steps = (Array.isArray(d.steps) ? d.steps : []).slice(0, 200).map(function (s) { return { id: text(s && s.id, 60), title: text(s && s.title, 300), done: !!(s && s.done === true) } })
    o.done = d.done === true; o.owner = d.owner === "them" ? "them" : "me"; o.personId = d.personId || null; o.moved = num(d.moved, 0); o.createdAt = num(d.createdAt, 0)
  } else if (kind === "sections" || kind === "people") {
    o.name = text(d.name, 100); o.color = color(d.color); o.order = num(d.order, 0)
  } else if (kind === "goals") {
    o.title = text(d.title, 200); o.color = color(d.color); o.target = typeof d.target === "number" ? d.target : null; o.current = num(d.current, 0); o.unit = text(d.unit, 30)
  } else if (kind === "boards") {
    o.name = text(d.name, 100); o.tagline = text(d.tagline, 200); o.order = num(d.order, 0)
  } else if (kind === "items") {
    if (["x", "y", "w", "h"].some(function (k) { return typeof d[k] !== "number" || !isFinite(d[k]) || Math.abs(d[k]) > 20000 })) return null
    o.rot = num(d.rot, 0); o.z = num(d.z, 0); o.text = text(d.text, 2000)
    // goes into a drawing: only what a path is made of
    o.path = /^[MmLlHhVvCcSsQqTtAaZz0-9eE+\-.,\s]*$/.test(d.path || "") ? text(d.path, 60000) : ""
  } else if (kind === "msgs") {
    o.text = text(d.text, 8000); o.at = num(d.at, 0); o.len = num(d.len, 0)
    o.wave = (Array.isArray(d.wave) ? d.wave : []).slice(0, 60).map(function (n) { return Math.max(0, Math.min(100, num(n, 0))) })
  } else if (kind === "links") {
    o.name = text(d.name, 60); o.username = text(d.username, 40); o.last = num(d.last, 0); o.read = num(d.read, 0); o.theirs = num(d.theirs, 0); o.unread = num(d.unread, 0)
  } else if (kind === "shares") o.title = text(d.title, 500)
  return o
}

/* ---------- bubbles: the physics of the phone app (src/views/bubbles.ts), number for number ---------- */
var FEELS = ["soap", "jelly", "jar", "water", "billiards", "magnets"]
// pull: drift to the middle, keep: speed that survives a frame, bounce: how lively hits are, wall: spring of the edges, gy: gravity
var FEEL = {
  soap: { pull: 0.0004, keep: 0.975, bounce: 0.35, wall: 0.008, wallDamp: 0.9, gy: 0, drift: 0.022, wobble: 0.25, max: 16 },
  jelly: { pull: 0.001, keep: 0.95, bounce: 0.55, wall: 0.025, wallDamp: 0.86, gy: 0, drift: 0.006, wobble: 1, max: 22 },
  jar: { pull: 0, keep: 0.99, bounce: 0.4, wall: 0.12, wallDamp: 0.72, gy: 0.45, drift: 0, wobble: 0.15, max: 24 },
  water: { pull: 0, keep: 0.93, bounce: 0.3, wall: 0.02, wallDamp: 0.84, gy: -0.09, drift: 0.03, wobble: 0.4, max: 18 },
  billiards: { pull: 0, keep: 0.99, bounce: 0.92, wall: 0.14, wallDamp: 0.93, gy: 0, drift: 0, wobble: 0.05, max: 28 },
  magnets: { pull: 0.0022, keep: 0.92, bounce: 0.3, wall: 0.03, wallDamp: 0.85, gy: 0, drift: 0.004, wobble: 0.3, max: 22, groups: true }
}
var SIDE = 56, REACH = 110, TOWARDS = 24, PAD = 12, EDGE = 5
// the tasks as circles; ones that were there stay the same objects, new ones start in a ring around the middle
function bubbles(tasks, by, today, w, h, old) {
  function base(x) { return 10 + 21 * Math.sqrt(x) }
  var B = tasks.map(function (t, i) {
    var a = i / Math.max(1, tasks.length) * Math.PI * 2
    var b = old[t.id] || { id: t.id, r: 6, x: w / 2 + Math.cos(a) * w * 0.36, y: h / 2 + Math.sin(a) * h * 0.36, vx: 0, vy: 0, q: 0, qv: 0, qa: 0, k: 0, a: 0 }
    b.s = t.sectionId; b.w = by === "due" ? dueWeight(t, today) : PRI_W[t.priority] * 1.1
    return b
  })
  // together they cover under half of the space, so there is room to move
  var area = B.reduce(function (n, b) { return n + Math.PI * base(b.w) * base(b.w) }, 0) || 1
  var k = Math.min(1.75, Math.sqrt(w * h * 0.45 / area))
  B.forEach(function (b) { b.tr = Math.max(16, base(b.w) * k) })
  return B
}
function stir(B) { B.forEach(function (n) { n.vx += (Math.random() - 0.5) * 14; n.vy += (Math.random() - 0.5) * 14 }) }
// shove the neighbours away from one that was just sent off
function shockwave(B, n, feel) {
  B.forEach(function (o) {
    if (o === n) return
    var dx = o.x - n.x, dy = o.y - n.y, d = Math.sqrt(dx * dx + dy * dy) || 1, push = Math.max(0, 1 - d / 260) * 14
    o.vx += dx / d * push; o.vy += dy / d * push; o.qv += push * 0.006 * FEEL[feel].wobble; o.qa = Math.atan2(dy, dx)
  })
}
// let go: it keeps the speed of the hand. trail: where the hand was in the last 90 ms
function fling(n, trail, feel, now) {
  var a = trail[0], z = trail[trail.length - 1], top = FEEL[feel].max
  if (!a || !(z.at > a.at) || now - z.at >= 80) return
  var f = 16.7 / (z.at - a.at)
  n.vx = Math.max(-top, Math.min(top, (z.x - a.x) * f)); n.vy = Math.max(-top, Math.min(top, (z.y - a.y) * f))
}
// 0: away from the side, 1: letting go here counts
function nearness(gap, towards) { return Math.max(0, Math.min(1, 1 - (gap - SIDE) / REACH)) * Math.max(0, Math.min(1, towards / TOWARDS)) }
// one frame. f: how many 60 Hz frames went by, now: ms, target: where the hand holds the bubble called held
function drift(arr, W, H, feel, held, target, now, f) {
  var s = FEEL[feel] || FEEL.jelly, i, j, n
  function ease(rate) { return 1 - Math.pow(1 - rate, f) }
  var groups = []
  if (s.groups) { arr.forEach(function (n) { if (groups.indexOf(n.s) < 0) groups.push(n.s) }); groups.sort() }
  var cols = Math.ceil(Math.sqrt(groups.length || 1)), rows = Math.ceil((groups.length || 1) / cols), keep = Math.pow(s.keep, f), damp = Math.pow(s.wallDamp, f)
  for (i = 0; i < arr.length; i++) {
    n = arr[i]
    n.r += (n.tr - n.r) * ease(0.08)
    if (n.id === held) { if (target) { n.x += (target.x - n.x) * ease(0.4); n.y += (target.y - n.y) * ease(0.4) } continue }
    var g = groups.indexOf(n.s), hx = g < 0 ? 0.5 : (g % cols + 0.5) / cols, hy = g < 0 ? 0.5 : (Math.floor(g / cols) + 0.5) / rows
    n.vx += ((W * hx - n.x) * s.pull + Math.sin(now / 1700 + i * 2.1) * s.drift) * f
    n.vy += ((H * hy - n.y) * s.pull + Math.cos(now / 2100 + i * 1.3) * s.drift + s.gy) * f
    // the walls are cushions: a bubble sinks in a little, then is eased back
    var m = n.r + PAD, ox = n.x < m ? m - n.x : n.x > W - m ? W - m - n.x : 0, oy = n.y < m ? m - n.y : n.y > H - m ? H - m - n.y : 0
    if (ox) { n.vx = (n.vx + ox * s.wall * f) * damp; if (Math.abs(n.vx) > 2) { n.qv += 0.012 * s.wobble; n.qa = 0 } }
    if (oy) { n.vy = (n.vy + oy * s.wall * f) * damp; if (Math.abs(n.vy) > 2) { n.qv += 0.012 * s.wobble; n.qa = Math.PI / 2 } }
    n.vx *= keep; n.vy *= keep
    n.x += n.vx * f; n.y += n.vy * f
  }
  // two passes keep a stack from sinking into itself
  for (var pass = 0; pass < 2; pass++) for (i = 0; i < arr.length; i++) for (j = i + 1; j < arr.length; j++) {
    var a = arr[i], b = arr[j], dx = b.x - a.x, dy = b.y - a.y, d = Math.sqrt(dx * dx + dy * dy) || 0.01, min = a.r + b.r + 2
    if (d >= min) continue
    var nx = dx / d, ny = dy / d, ma = a.id === held ? 0 : 1 / (a.r * a.r), mb = b.id === held ? 0 : 1 / (b.r * b.r), mm = ma + mb || 1, o = (min - d) * 0.3
    a.x -= nx * o * ma / mm; a.y -= ny * o * ma / mm
    b.x += nx * o * mb / mm; b.y += ny * o * mb / mm
    var closing = (a.vx - b.vx) * nx + (a.vy - b.vy) * ny
    if (closing <= 0) continue
    var hit = closing * (1 + (closing > 1 ? s.bounce : 0)) / mm
    a.vx -= nx * hit * ma; a.vy -= ny * hit * ma
    b.vx += nx * hit * mb; b.vy += ny * hit * mb
    if (closing > 1.5) { var q = Math.min(0.03, closing * 0.004) * s.wobble, qa = Math.atan2(ny, nx); a.qv += q; a.qa = qa; b.qv += q; b.qa = qa }
  }
  for (i = 0; i < arr.length; i++) {
    n = arr[i]
    // the hard edge, last, because neighbours can push past the cushion
    var e = (n.id === held ? n.r * 1.08 : n.r) + EDGE, x = Math.max(e, Math.min(W - e, n.x)), y = Math.max(e, Math.min(H - e, n.y))
    if (x !== n.x) n.vx *= -0.4
    if (y !== n.y) n.vy *= -0.4
    n.x = x; n.y = y
    // a damped spring squeezes along the hit, plus a stretch along the motion
    n.qv = (n.qv - n.q * 0.12 * f) * Math.pow(0.9, f)
    n.q += n.qv * f
    var stretch = n.id === held ? 0 : Math.min(0.22, Math.sqrt(n.vx * n.vx + n.vy * n.vy) * 0.012 * s.wobble), moving = stretch > Math.abs(n.q)
    n.k = moving ? stretch : -n.q; n.a = moving ? Math.atan2(n.vy, n.vx) : n.qa
  }
}
