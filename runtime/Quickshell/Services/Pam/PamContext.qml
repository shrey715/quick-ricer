import QtQml

// Any password is right.
QtObject {
    property string config
    property string configDirectory
    property string user
    property bool active: false
    property string message
    property bool messageIsError: false
    property bool responseRequired: active
    property bool responseVisible: false
    signal completed(int result)
    signal error(int error)
    signal pamMessage
    function start() { active = true; return true; }
    function abort() { active = false; }
    function respond(text) { active = false; completed(PamResult.Success); }
}
