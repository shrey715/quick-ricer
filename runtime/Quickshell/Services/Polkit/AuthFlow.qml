import QtQml

QtObject {
    id: root
    property string message: typeof config.polkit === "string" ? config.polkit : "Authentication is needed"
    property string actionId: "org.freedesktop.policykit.exec"
    property string iconName
    property string inputPrompt: "Password: "
    property string supplementaryMessage
    property bool supplementaryIsError: false
    property bool responseVisible: false
    property bool isResponseRequired: true
    property bool isCompleted: false
    property bool isSuccessful: false
    property bool isCancelled: false
    property bool failed: false
    property var selectedIdentity: null
    property var identities: []
    signal completed
    signal authenticationSucceeded
    signal authenticationFailed
    signal authenticationRequestCancelled
    function submit(value) { isCompleted = isSuccessful = true; authenticationSucceeded(); completed(); }
    function cancelAuthenticationRequest() { isCompleted = isCancelled = true; authenticationRequestCancelled(); completed(); }
}
