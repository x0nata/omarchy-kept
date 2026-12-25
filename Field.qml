import QtQuick

// A place to type. `lines` > 1 lets it grow; `bare` has no box around it.
Rectangle {
  id: root
  property alias text: edit.text
  property alias input: edit
  property string hint: ""
  property real size: 15
  property int bold: 400
  property bool bare: false
  property bool multi: false // Enter makes a new line
  property real least: 40
  property int max: 2000
  signal edited(string text)
  signal sent()
  implicitHeight: Math.max(Look.px(least), edit.contentHeight + (bare ? Look.px(6) : Look.px(20)))
  radius: Look.r(12)
  color: bare ? "transparent" : Look.hush
  border.width: !bare && edit.activeFocus ? 1.5 : 0
  border.color: Look.accent
  function focusIt() { edit.forceActiveFocus(); edit.cursorPosition = edit.length }

  T { anchors.fill: edit; visible: edit.length === 0 && edit.preeditText === ""; text: root.hint; size: root.size; bold: root.bold; color: Look.sub; opacity: 0.8; verticalAlignment: edit.verticalAlignment }
  TextEdit {
    id: edit
    property bool live: true
    anchors { fill: parent; leftMargin: root.bare ? 0 : Look.px(13); rightMargin: anchors.leftMargin; topMargin: root.bare ? Look.px(3) : Look.px(10); bottomMargin: anchors.topMargin }
    textFormat: TextEdit.PlainText
    wrapMode: TextEdit.Wrap
    selectByMouse: true
    activeFocusOnTab: true
    color: Look.fg
    selectionColor: Qt.alpha(Look.accent, 0.45)
    selectedTextColor: Look.fg
    font.family: Look.font
    font.pixelSize: Look.px(root.size)
    font.variableAxes: ({ wght: root.bold })
    verticalAlignment: root.multi ? TextEdit.AlignTop : TextEdit.AlignVCenter
    Accessible.name: root.hint
    onTextChanged: {
      if (length > root.max) { text = text.slice(0, root.max); cursorPosition = length; return }
      if (activeFocus) root.edited(text)
    }
    Keys.onPressed: function (e) {
      if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) { e.accepted = true; var n = nextItemInFocusChain(e.key === Qt.Key_Tab); if (n) n.forceActiveFocus(); return }
      if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !(e.modifiers & Qt.ShiftModifier) && (!root.multi || e.modifiers & Qt.ControlModifier)) { e.accepted = true; root.sent() }
    }
  }
  MouseArea { anchors.fill: parent; z: -1; cursorShape: Qt.IBeamCursor; onClicked: root.focusIt() }
}
