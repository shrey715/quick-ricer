import QtQml

QtObject {
    property string name
    property string description
    property int x: 0
    property int y: 0
    property int width
    property int height
    property real scale: 1
    property bool focused: true
    property var activeWorkspace: null
    property var lastIpcObject: ({})
}
