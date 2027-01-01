pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Yasb.Themes

Window {
    id: menu
    required property Item bar
    required property point position
    required property rect area
    readonly property Theme theme: bar.theme as Theme
    flags: Qt.Popup | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
    // At the click, opening away from the bar's edge, and inside the screen
    x: Math.max(area.x, Math.min(bar.edge === "right" ? position.x - width : position.x, area.x + area.width - width))
    y: Math.max(area.y, Math.min(bar.edge === "bottom" ? position.y - height : position.y, area.y + area.height - height))
    width: Math.ceil(Math.max(200, actions.implicitWidth + 8))
    height: actions.implicitHeight + 8
    color: "transparent"
    visible: true
    // Settings and yasbc can change it too
    Component.onCompleted: Blood.send("autostart")
    onVisibleChanged: if (!visible) destroy()

    // Draws its own colours: the style's are meant for a window of the style's own
    component Action: AbstractButton {
        id: action
        width: actions.width
        implicitWidth: contentItem.implicitWidth + 24
        implicitHeight: 32
        leftPadding: 12
        rightPadding: 12
        hoverEnabled: true
        font: menu.theme.menu.font
        contentItem: Text {
            text: action.text
            textFormat: Text.PlainText
            font: action.font
            color: menu.theme.colors.text
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 4
            color: action.down ? menu.theme.colors.pressed : action.hovered || action.visualFocus ? menu.theme.colors.hover : "transparent"
        }
    }

    Rectangle {
        objectName: "surface"
        anchors.fill: parent
        radius: menu.theme.menu.radius
        color: menu.theme.menu.background
        border.color: menu.theme.menu.border
    }
    Column {
        id: actions
        objectName: "actions"
        x: 4
        y: 4
        width: parent.width - 8
        Action {
            text: qsTr("Reload Bar")
            onClicked: { Blood.send("reload"); menu.close() }
        }
        Action {
            text: qsTr("Reorder Widgets")
            onClicked: { menu.bar.Window.window.arranging = true; menu.close() }
        }
        Action {
            text: qsTr("Settings")
            onClicked: { menu.bar.Window.window.openSettings(); menu.close() }
        }
        Action {
            text: Blood.state.autostart ? qsTr("Don't Start with Windows") : qsTr("Start with Windows")
            onClicked: { Blood.send(Blood.state.autostart ? "autostart off" : "autostart on"); menu.close() }
        }
        Action {
            text: qsTr("Exit")
            onClicked: { Blood.send("stop"); menu.close() }
        }
    }
}
