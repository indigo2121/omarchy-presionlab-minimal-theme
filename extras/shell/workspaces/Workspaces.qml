import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

// PRESIONLAB Minimal: cada workspace es una barra fina. La activa es larga y
// del color de acento; las ocupadas en gris medio y las vacías en gris oscuro.
BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  function workspaceIds() {
    var ids = [1, 2, 3]
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id > 0 && id <= 10 && ids.indexOf(id) === -1) ids.push(id)
    }

    ids.sort(function(left, right) { return left - right })
    return ids
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  readonly property int markLong: 18
  readonly property int markShort: 6
  readonly property int markThickness: 3

  implicitWidth: grid.implicitWidth + (root.vertical ? 0 : Style.spaceReal(4))
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.leftMargin: root.vertical ? 0 : Style.spaceReal(2)
    anchors.rightMargin: root.vertical ? 0 : Style.spaceReal(2)
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: 0
    rowSpacing: 0

    Repeater {
      model: root.workspaceIds()

      Item {
        id: slot
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

        Layout.preferredWidth: root.vertical ? root.barSize : (focused ? root.markLong : root.markShort) + 12
        Layout.preferredHeight: root.vertical ? (focused ? root.markLong : root.markShort) + 12 : root.barSize

        Behavior on Layout.preferredWidth { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

        Rectangle {
          anchors.centerIn: parent
          width: root.vertical ? root.markThickness : (slot.focused ? root.markLong : root.markShort)
          height: root.vertical ? (slot.focused ? root.markLong : root.markShort) : root.markThickness
          color: slot.focused ? Color.accent : (slot.occupied || hover.containsMouse ? "#a3a3a3" : "#4d4d4d")

          Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
          Behavior on color { ColorAnimation { duration: 140 } }
        }

        MouseArea {
          id: hover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.focusWorkspace(slot.modelData)
        }
      }
    }
  }
}
