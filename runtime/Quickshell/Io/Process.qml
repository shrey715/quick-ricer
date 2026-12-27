import QtQml
import Bridge

// Never runs anything. config.commands can hold pretend answers: { match, output, stays }
QtObject {
    id: root
    property var command: []
    property bool running: false
    property var environment: ({})
    property bool clearEnvironment: false
    property string workingDirectory
    property bool stdinEnabled: false
    readonly property int processId: running ? 4242 : 0
    property QtObject stdout
    property QtObject stderr
    signal started
    signal exited(int exitCode, int exitStatus)
    onRunningChanged: if (running) begin()
    Component.onCompleted: if (running && !begun) begin()
    property bool begun: false
    function begin() {
        begun = true;
        Bridge.command(command);
        const words = Array.from(command ?? []).join(" "), answer = (config.commands ?? []).find(a => words.includes(a.match));
        Qt.callLater(() => {
            started();
            if (answer) {
                const text = typeof answer.output === "string" ? answer.output : JSON.stringify(answer.output ?? "");
                if (stdout?.streamFinished) { stdout.text = text; if (!answer.stays) stdout.streamFinished(); }
                else if (stdout?.read) for (const part of text.replace(/\n$/, "").split(stdout.splitMarker)) stdout.read(part);
                if (answer.stays) return;
            }
            running = false;
            exited(answer ? 0 : 1, 0);
        });
    }
    function startDetached() { Bridge.command(command); }
    function exec(list) { command = list?.command ?? list; running = true; }
    function write(text) {}
    function signal_(number) {}
}
