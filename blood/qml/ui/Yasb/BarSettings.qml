pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Themes

// Choices made here are kept apart from config.yaml and the widgets' own files, and win over them.
Window {
    id: settings
    required property Theme theme
    // What the clock shows while nothing is chosen here
    required property string usual
    readonly property string format: ClockStore.format || usual
    // Words in quotes are shown as they are
    readonly property string letters: format.replace(/'[^']*'/g, "")
    readonly property bool twelve: /ap/i.test(letters)
    readonly property bool seconds: letters.includes("s")
    readonly property int tall: Math.ceil(body.implicitHeight) + 40
    readonly property bool dated: /[dMy]/.test(letters)

    function choose(twelve, seconds, dated) {
        ClockStore.setFormat((dated ? "ddd d MMM  " : "") + (twelve ? "h:mm" : "HH:mm") + (seconds ? ":ss" : "") + (twelve ? " AP" : ""))
    }

    title: "BloodSB Settings"
    flags: Qt.Dialog | Qt.WindowCloseButtonHint
    color: theme.colors.background
    width: 380
    height: tall
    minimumWidth: width
    maximumWidth: width
    minimumHeight: tall
    maximumHeight: tall
    palette.active.accent: theme.colors.accent
    palette.inactive.accent: theme.colors.accent
    palette.active.text: theme.colors.text
    palette.active.windowText: theme.colors.text
    palette.active.buttonText: theme.colors.text
    palette.inactive.text: theme.colors.text
    palette.inactive.windowText: theme.colors.text
    palette.inactive.buttonText: theme.colors.text

    Timer {
        id: clock
        property date now: new Date()
        interval: 1000
        repeat: true
        running: settings.visible
        triggeredOnStart: true
        onTriggered: now = new Date()
    }

    ColumnLayout {
        id: body
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 8

        Label {
            text: qsTr("Clock")
            font.pixelSize: 18
            font.weight: 600
            color: settings.theme.colors.text
        }
        Label {
            objectName: "preview"
            Layout.fillWidth: true
            text: clock.now.toLocaleString(Qt.locale(), settings.format)
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 28
            color: settings.theme.colors.text
        }
        RowLayout {
            spacing: 16
            RadioButton {
                objectName: "twelve"
                text: qsTr("12-hour")
                checked: settings.twelve
                onClicked: settings.choose(true, settings.seconds, settings.dated)
            }
            RadioButton {
                objectName: "twentyFour"
                text: qsTr("24-hour")
                checked: !settings.twelve
                onClicked: settings.choose(false, settings.seconds, settings.dated)
            }
        }
        CheckBox {
            text: qsTr("Show seconds")
            checked: settings.seconds
            onClicked: settings.choose(settings.twelve, !settings.seconds, settings.dated)
        }
        CheckBox {
            text: qsTr("Show the date")
            checked: settings.dated
            onClicked: settings.choose(settings.twelve, settings.seconds, !settings.dated)
        }
        Label {
            Layout.topMargin: 8
            text: qsTr("Or write your own, such as ddd HH:mm")
            color: settings.theme.colors.textSecondary
        }
        TextField {
            objectName: "custom"
            Layout.fillWidth: true
            maximumLength: 60
            text: settings.format
            Accessible.name: qsTr("Time format")
            onTextEdited: if (text.trim()) ClockStore.setFormat(text)
        }
        RowLayout {
            Layout.topMargin: 8
            Button {
                text: qsTr("Undo My Changes")
                enabled: ClockStore.format !== ""
                onClicked: ClockStore.setFormat("")
            }
            Item { Layout.fillWidth: true }
            Button {
                text: qsTr("Done")
                onClicked: settings.close()
            }
        }
    }
    Shortcut {
        sequence: "Escape"
        onActivated: settings.close()
    }
}
