import QtQuick

Image {
  property real v: 0
  property color c: Look.accent
  property color back: Look.line
  property real thick: 9
  sourceSize: Qt.size(width * 2, height * 2)
  readonly property real len: 2 * Math.PI * (50 - thick / 2)
  function rgb(q) { return 'rgb(' + Math.round(q.r * 255) + ',' + Math.round(q.g * 255) + ',' + Math.round(q.b * 255) + ')" stroke-opacity="' + q.a }
  source: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" fill="none" stroke-width="' + thick + '"><circle cx="50" cy="50" r="' + (50 - thick / 2) + '" stroke="' + rgb(back) + '"/>' + (v > 0.004 ? '<path stroke="' + rgb(c) + '" stroke-linecap="round" d="' + arc() + '"/>' : '') + '</svg>')
  function arc() {
    var r = 50 - thick / 2, a = Math.min(0.9999, v) * 2 * Math.PI
    return "M50 " + (50 - r) + "A" + r + " " + r + " 0 " + (a > Math.PI ? 1 : 0) + " 1 " + (50 + r * Math.sin(a)) + " " + (50 - r * Math.cos(a))
  }
}
