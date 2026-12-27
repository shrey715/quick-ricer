import QtQml
import Bridge

QtObject {
    property string text
    property string icon
    property bool isSeparator: false
    property bool enabled: true
    property bool hasChildren: false
    property int buttonType: 0
    property int checkState: Qt.Unchecked
    property var menu: null
    signal triggered
    onTriggered: Bridge.command(["menu", text])
}
