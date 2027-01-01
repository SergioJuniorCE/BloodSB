import QtQuick

// Makes a popup when it is first asked for, and frees it a while after it closes. A popup that was never opened takes
// no memory, and the script engine doesn't look through it each time it collects garbage.
Loader {
    id: loader

    // Milliseconds a closed popup is kept, in case it is opened again
    property int keep: 30000

    function make() {
        active = true
    }

    objectName: "popupLoader"
    active: false

    Timer {
        interval: loader.keep
        running: loader.item !== null && !loader.item.visible
        onTriggered: loader.active = false
    }
}
