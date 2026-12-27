import QtQml
import Bridge

QtObject {
    property var hub
    property string name: "1"
    property bool urgent: false
    readonly property bool focused: hub ? hub.focusedName === name : false
    readonly property bool active: focused
    property ObjectModel toplevels: ObjectModel { values: [] }
    property bool hasFullscreen: false
    property var monitor: hub?.focusedMonitor ?? null
    property var lastIpcObject: ({})
    function activate() { hub.focusedName = name; }
}
