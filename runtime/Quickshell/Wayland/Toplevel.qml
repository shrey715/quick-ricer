import QtQml
import Bridge

QtObject {
    id: root
    property string appId
    property string title
    property var parent: null
    property var screens: []
    property bool activated: false
    property bool minimized: false
    property bool maximized: false
    property bool fullscreen: false
    signal closed
    function activate() { Bridge.command(["window", "activate", title]); }
    function close() { Bridge.command(["window", "close", title]); }
    function setRectangle(window, rect) {}
}
