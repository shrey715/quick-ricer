import QtQml
import Bridge

// Knows the few system files that meters read. Any other path fails to load.
QtObject {
    id: root
    property string path
    property bool blockLoading: false
    property bool blockAllReads: false
    property bool preload: true
    property bool watchChanges: false
    property bool blockWrites: false
    property bool atomicWrites: true
    property var adapter: null
    property bool printErrors: true
    signal loaded
    signal loadFailed(int error)
    signal saved
    signal saveFailed(int error)
    signal fileChanged
    property bool isLoaded: false
    // Pretend files come from config.files, by path
    function look() { const file = String(path).replace("file://", ""); return config.files?.[file] ?? Machine.read(file) ?? own(file); }
    // The project's own files, from config.own. Nothing is read from the disk.
    function own(file) { const at = file.lastIndexOf("/qs/"); return at < 0 ? null : config.own?.[file.slice(at + 4)] ?? null; }
    function text() { return look() ?? ""; }
    function reload() { Qt.callLater(announce); }
    function waitForJob() { return true; }
    function setText(value) { Bridge.command(["write", path]); }
    function announce() { if (!path) return; isLoaded = look() !== null; isLoaded ? loaded() : loadFailed(2); }
    onPathChanged: if (blockLoading) announce(); else reload()
}
