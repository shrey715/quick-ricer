import QtQml

QtObject {
    property string address
    property string title
    property bool activated: false
    property bool urgent: false
    property var wayland: null
    property var workspace: null
    property var monitor: null
    property var lastIpcObject: ({})
}
