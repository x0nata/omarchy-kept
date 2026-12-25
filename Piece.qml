import QtQuick
import "Kept.js" as K

// One thing on the vision board. k = how many pixels a unit of the board is.
Item {
  id: root
  property var it: null
  property real k: 1
  property color ink: "#1b1d22"
  readonly property var goal: it && it.goalId ? Store.rows.goals[it.goalId] || null : null
  readonly property color c: it && /^#[0-9a-f]{6}$/i.test(it.color || "") ? it.color : ink
  function urlOf(id) { return id && Store.rows.images[id] ? Store.rows.images[id].url || "" : "" }
  Loader { width: root.width; height: root.height; sourceComponent: root.it ? ({ photo: photo, text: root.it.font === "sticker" ? tag : lettering, sticker: sticker, mood: moodC, draw: drawC, goal: goalC })[root.it.kind] || null : null }
  Component {
    id: photo
    Item {
      readonly property bool polaroid: root.it.frame === "polaroid"
      readonly property real edge: polaroid ? width * 0.05 : 0
      Rectangle { anchors.fill: parent; visible: parent.polaroid; color: "#fdfcf8"; radius: 2; border.width: 1; border.color: "#22000000" }
      Rectangle { visible: root.it.outline === "white" && !parent.polaroid && ["circle", "rounded", "rect", undefined].indexOf(root.it.shape) >= 0; anchors.fill: parent; anchors.margins: -Math.max(2, Math.min(root.width, root.height) * 0.03); color: "#ffffff"; radius: pic.shape === "circle" ? width / 2 : pic.r + 3 }
      Pic {
        id: pic
        x: parent.edge; y: parent.edge; width: parent.width - 2 * parent.edge; height: Math.max(1, parent.height - (parent.polaroid ? parent.width * 0.25 : 0))
        source: root.urlOf(root.it.imageId); keep: root.urlOf(root.it.maskId)
        shape: root.it.frame === "ring" ? "circle" : root.it.shape || "rect"; r: root.it.shape === "rounded" ? Math.min(width, height) * 0.12 : 0
        crop: root.it.crop || null; poly: root.it.shape === "lasso" ? root.it.poly : null; turn: Number(root.it.turn) || 0; flip: root.it.flip === true; look: root.it.look || ""; adj: root.it.adj || null
      }
      T { visible: parent.polaroid && text !== ""; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.width * 0.02 } text: K.text(root.it.caption, 60); font.family: Look.hand; font.pixelSize: Math.max(8, parent.width * 0.125); color: "#1b1d22"; width: Math.min(implicitWidth, parent.width - 8) }
      Rectangle { visible: root.it.frame === "tape"; anchors.horizontalCenter: parent.horizontalCenter; y: -height / 2; width: parent.width * 0.34; height: Math.max(8, parent.height * 0.12); rotation: -3; color: "#b8f3e3b0" }
    }
  }
  Component {
    id: lettering
    Text {
      readonly property int lines: root.it.text.split("\n").length
      textFormat: Text.PlainText; text: root.it.text; color: root.c
      font.family: root.it.font === "serif" ? Look.serif : root.it.font === "sans" ? Look.font : Look.hand
      font.weight: root.it.font === "sans" ? 800 : root.it.font === "serif" ? 600 : 700
      font.pixelSize: Math.max(6, root.it.h / lines / 1.02 * (root.it.font === "sans" || root.it.font === "serif" ? 0.86 : 1.05) * root.k)
      lineHeightMode: Text.FixedHeight; lineHeight: root.it.h / lines * root.k
      verticalAlignment: Text.AlignVCenter
    }
  }
  Component { id: tag; Rectangle { radius: height / 2; color: root.it.color && root.it.color !== "ink" ? root.c : "#ffffff"; T { anchors.centerIn: parent; text: root.it.text; font.family: Look.serif; font.pixelSize: Math.max(6, root.it.h / 1.9 * root.k); fontSizeMode: Text.HorizontalFit; minimumPixelSize: 6; width: parent.width * 0.86; horizontalAlignment: Text.AlignHCenter; font.letterSpacing: font.pixelSize * 0.16; color: Look.on(parent.color) } } }
  Component { id: sticker; Rectangle { readonly property bool set: Look.icon("section", root.it.icon, "#000") !== ""; radius: width / 2; color: set ? Look.mix(root.it.color || "#e8b100", "#ffffff", 0.2) : "transparent"; Image { visible: parent.set; anchors.centerIn: parent; width: parent.width * 0.62; height: width; sourceSize: Qt.size(width * 2, height * 2); source: Look.icon("section", root.it.icon, root.it.color || "#e8b100") } Text { visible: !parent.set; anchors.centerIn: parent; textFormat: Text.PlainText; text: K.text(root.it.icon, 12); font.family: "Noto Color Emoji"; font.pixelSize: Math.max(8, parent.width * 0.8) } } }
  Component { id: moodC; Item { Rectangle { anchors.fill: parent; radius: width / 2; color: root.c; border.width: 4 * root.k; border.color: "#80ffffff" } T { anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom } text: root.it.text; font.family: Look.hand; font.pixelSize: Math.max(8, 20 * root.k); color: root.ink } } }
  Component { id: drawC; Image { sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.Stretch; readonly property real pad: Number(root.it.stroke) || 4; x: -pad * root.k; y: -pad * root.k; width: root.width - 2 * x; height: root.height - 2 * y; source: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="' + -pad + ' ' + -pad + ' ' + (root.it.w + 2 * pad) + ' ' + (root.it.h + 2 * pad) + '"><path d="' + root.it.path + '" fill="none" stroke="' + root.c + '" stroke-width="' + pad + '" stroke-linecap="round" stroke-linejoin="round"/></svg>') } }
  Component {
    id: goalC
    Item { Rectangle {
      id: card
      readonly property var g: root.goal || { title: Look.t("goal.gone"), color: "#6b6f78", id: "" }
      readonly property var p: K.goalOf(g, Store.tasks)
      readonly property string how: root.it.layout || "card"
      readonly property bool ring: how === "ring"
      anchors.centerIn: parent; width: ring ? Math.min(root.width, root.height) : root.width; height: ring ? width : root.height
      radius: ring ? width / 2 : 14 * root.k; color: "#fbfaf7"
      Ring { visible: card.ring; anchors.centerIn: parent; width: Math.min(parent.width, parent.height) * 0.92; height: width; v: card.p.v; c: card.g.color; back: "#1a000000" }
      Column {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: Math.max(4, card.width * (card.ring ? 0.18 : 0.09)) }
        spacing: 3 * root.k
        T { width: parent.width; horizontalAlignment: card.ring ? Text.AlignHCenter : Text.AlignLeft; text: card.how === "number" && card.p.b ? Look.n(card.p.a) + "/" + Look.n(card.p.b) : Math.round(card.p.v * 100) + "%"; font.pixelSize: Math.max(8, (card.ring ? 24 : 26) * root.k); bold: 800; color: "#1b1d22" }
        T { width: parent.width; horizontalAlignment: card.ring ? Text.AlignHCenter : Text.AlignLeft; text: card.g.title; font.pixelSize: Math.max(7, 12.5 * root.k); bold: 600; color: "#1b1d22"; wrapMode: Text.Wrap; maximumLineCount: 2 }
        Rectangle { visible: !card.ring && card.how !== "number"; width: parent.width; height: 6 * root.k; radius: height / 2; color: "#1a000000"; Rectangle { width: parent.width * card.p.v; height: parent.height; radius: height / 2; color: card.g.color } }
      }
    } }
  }
}
