import QtQuick
import QtQuick.Effects

// A picture, cropped and cut to a shape the way the vision board does it.
Item {
  id: pic
  property url source: ""
  property string shape: "rect"
  property var crop: null // x, y, w, h as parts of the picture
  property var poly: null
  property real r: 12
  property int turn: 0
  property bool flip: false
  property string look: ""
  property var adj: null
  property url keep: "" // a second picture whose solid parts are what stays (background removed)
  readonly property bool cut: shape !== "rect" || r > 0 || String(keep) !== "" || !!crop
  readonly property var grade: ({ vivid: { s: 0.38, c: 0.1 }, warm: { t: 0.14, s: 0.08 }, cool: { t: 0.14, cool: true }, film: { s: -0.14, c: -0.1, b: 0.04, t: 0.06 }, fade: { s: -0.28, c: -0.2, b: 0.08 }, sepia: { s: -0.7, t: 0.35 }, mono: { s: -1, c: 0.1 } })[look] || {}
  Item {
    id: whole
    anchors.fill: parent; clip: !!pic.crop; visible: !fx.visible; layer.enabled: fx.visible; layer.smooth: true
    Shot { root: pic; source: pic.source }
  }
  function svg() {
    var w = Math.max(1, pic.width), h = Math.max(1, pic.height), k = Math.min(w, h), p
    if (poly && poly.length > 2) p = '<polygon points="' + poly.slice(0, 600).map(function (a) { return (Number(a[0]) || 0) * w + "," + (Number(a[1]) || 0) * h }).join(" ") + '"/>'
    else if (shape === "circle") p = '<ellipse cx="' + w / 2 + '" cy="' + h / 2 + '" rx="' + w / 2 + '" ry="' + h / 2 + '"/>'
    else if (shape === "heart") p = '<path transform="scale(' + w / 24 + ' ' + h / 22 + ')" d="M12 21C5 15.500 0.800 11.800 0.800 7A6 6 0 0 1 12 4A6 6 0 0 1 23.200 7C23.200 11.800 19 15.500 12 21Z"/>'
    else if (shape === "star") { var q = []; for (var i = 0; i < 10; i++) { var a = Math.PI * (i / 5 - 0.5), z = i % 2 ? 0.24 : 0.5; q.push((0.5 + Math.cos(a) * z) * w + "," + (0.52 + Math.sin(a) * z) * h) } p = '<polygon points="' + q.join(" ") + '"/>' }
    else if (shape === "blob") p = '<path transform="scale(' + w / 100 + ' ' + h / 100 + ')" d="M52 2C76 0 97 20 98 47C99 74 82 98 54 98C27 99 3 84 2 56C0 28 22 4 52 2Z"/>'
    else p = '<rect x="1" y="1" width="' + (w - 2) + '" height="' + (h - 2) + '" rx="' + Math.min(pic.r, k / 2) + '"/>'
    return "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + w + '" height="' + h + '" fill="#fff">' + p + '</svg>')
  }
  Item {
    id: mask
    anchors.fill: parent; visible: false; clip: true; layer.enabled: true
    Loader { anchors.fill: parent; sourceComponent: String(pic.keep) ? kept : outline }
    Component { id: kept; Item { Shot { root: pic; source: pic.keep } } }
    Component { id: outline; Image { source: pic.cut ? pic.svg() : ""; sourceSize: Qt.size(pic.width * 2, pic.height * 2) } }
  }
  MultiEffect {
    id: fx
    anchors.fill: parent
    visible: pic.cut || !!pic.look || !!pic.adj
    // the layer itself, not a source of its own: that one kept hold of the closed window and brought the shell down
    source: whole
    maskEnabled: pic.cut; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1
    saturation: (pic.grade.s || 0) + (pic.adj && pic.adj.s || 0) / 100
    contrast: (pic.grade.c || 0) + (pic.adj && pic.adj.c || 0) / 200
    brightness: (pic.grade.b || 0) + (pic.adj && pic.adj.b || 0) / 200
    colorization: pic.grade.t || 0; colorizationColor: pic.grade.cool ? "#5a8fe8" : "#e8a25a"
  }
}
