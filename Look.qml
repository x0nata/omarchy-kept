pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import "Icons.js" as Icons

// Colours from the current theme, sizes from Kept's own settings, and its words.
Singleton {
  id: root

  readonly property color bg: Commons.Color.background
  readonly property color fg: Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property color deck: Qt.tint(bg, Qt.rgba(0, 0, 0, dark ? 0.12 : 0.06))
  readonly property bool dark: light(bg) < 0.5
  readonly property color sub: mix(fg, card, 0.66)
  readonly property color hush: Qt.alpha(fg, 0.07)
  readonly property color hover: Qt.alpha(fg, 0.11)
  readonly property color line: Qt.alpha(fg, 0.12)
  readonly property color accentInk: on(accent)

  // the theme's own red, green, yellow, blue, magenta and cyan
  readonly property var theme: {
    var out = {}, m, re = /^\s*(color[1-6])\s*=\s*"(#[0-9a-fA-F]{6})"/gm
    while ((m = re.exec(themeFile.text))) out[m[1]] = m[2]
    return out
  }
  readonly property color red: theme.color1 || "#e5484d"
  readonly property color green: theme.color2 || "#2f9e6b"
  readonly property color yellow: theme.color3 || "#d98a1f"
  readonly property color blue: theme.color4 || "#3b6fe0"
  readonly property color purple: theme.color5 || "#7c5cff"
  readonly property color teal: theme.color6 || "#0fa3a3"
  readonly property var pageColor: ({ today: blue, upcoming: purple, sections: green, people: red, vision: teal, progress: yellow })
  // the card on top: every page tints it its own way
  readonly property color tint: Store.phase === "link" || Nav.page === "new" || Nav.page === "task" || Nav.tools.indexOf(Nav.page) >= 0 ? accent : pageColor[Nav.card]
  readonly property color card: mix(tint, bg, dark ? 0.17 : 0.14)

  readonly property real size: Store.set.size
  readonly property real radius: Store.set.radius
  readonly property string font: figtree.status === FontLoader.Ready ? figtree.name : Style.font.family

  readonly property string hand: caveat.status === FontLoader.Ready ? caveat.name : font
  readonly property string serif: fraunces.status === FontLoader.Ready ? fraunces.name : font

  function px(n) { return Math.round(n * size) }
  function r(n) { return Math.round(n * radius / 22) }
  function light(c) { return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b }
  function on(c) { return light(c) > 0.58 ? "#14151c" : "#ffffff" }
  // `p` of a over b
  function mix(a, b, p) { a = Qt.color(a); b = Qt.color(b); return Qt.rgba(a.r * p + b.r * (1 - p), a.g * p + b.g * (1 - p), a.b * p + b.b * (1 - p), 1) }
  // a colour somebody picked, readable on the card
  function ink(c) { c = Qt.color(c); return mix(c, fg, dark ? (light(c) < 0.45 ? 0.62 : 0.85) : (light(c) > 0.55 ? 0.62 : 0.9)) }
  function pri(p) { return [sub, red, yellow, blue][p] || sub }
  function icon(kind, name, c, width) { return Icons.url(kind, name, String(c), width) }
  function t(key) { return words.t(key) }
  function tn(key, n) { return words.tn(key, n).arg(Commons.I18n.formatNumber(n)) }
  function n(v) { return Commons.I18n.formatNumber(v) }
  function day(ymd, format) { var p = ymd.split("-"); return new Date(+p[0], +p[1] - 1, +p[2]).toLocaleDateString(Qt.locale(Commons.I18n.formatLocale), format) }

  // a small label under whatever the pointer rests on
  property Item tipItem: null
  property string tipText: ""

  Commons.Translations { id: words; directory: Qt.resolvedUrl("i18n") }
  Commons.WatchedFile { id: themeFile; path: Commons.Color.currentThemePath + "/colors.toml" }
  FontLoader { id: caveat; source: Qt.resolvedUrl("fonts/Caveat.ttf") }
  FontLoader { id: fraunces; source: Qt.resolvedUrl("fonts/Fraunces.ttf") }
  FontLoader { id: figtree; source: Qt.resolvedUrl("fonts/Figtree.ttf") }
}
