import QtQml

// Nothing asks for a password here, unless config.polkit has a message.
QtObject {
    id: root
    property string path
    readonly property bool isRegistered: true
    readonly property bool isActive: flow !== null
    property AuthFlow flow: config.polkit ? asked : null
    property AuthFlow asked: AuthFlow { onCompleted: root.flow = null }
    signal authenticationRequestStarted
}
