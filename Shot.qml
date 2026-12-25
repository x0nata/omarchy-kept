import QtQuick

// The picture itself inside a Pic: placed so that the crop fills it.
Image {
  required property var root
  readonly property var c: root.crop && root.crop.length === 4 && root.crop[2] > 0 && root.crop[3] > 0 ? root.crop : null
  readonly property bool side: root.turn % 2 === 1
  x: c ? -c[0] * width : side ? (root.width - width) / 2 : 0; y: c ? -c[1] * height : side ? (root.height - height) / 2 : 0
  width: c ? root.width / c[2] : side ? root.height : root.width; height: c ? root.height / c[3] : side ? root.width : root.height
  rotation: root.turn * 90; mirror: root.flip
  asynchronous: true; fillMode: c ? Image.Stretch : Image.PreserveAspectCrop
  sourceSize.width: 1200; smooth: true; mipmap: true; antialiasing: true
}
