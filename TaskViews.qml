import QtQuick

// The other five ways to look at the same tasks.
Item {
  id: root
  property string view: ""
  property var tasks: []
  Loader { anchors.fill: parent; sourceComponent: ({ bubbles: bubbles, heat: heat, day: day, focus: focus, matrix: matrix })[root.view] || null }
  Component { id: bubbles; Bubbles { tasks: root.tasks } }
  Component { id: heat; Heat { tasks: root.tasks } }
  Component { id: day; Day { tasks: root.tasks } }
  Component { id: focus; Focus { tasks: root.tasks } }
  Component { id: matrix; Matrix { tasks: root.tasks } }
}
