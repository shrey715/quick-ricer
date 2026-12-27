pragma Singleton
import QtQml
import Bridge
import Quickshell.Wayland

QtObject {
    id: root
    property string focusedName: String(config.workspace ?? 1)
    readonly property string wantWorkspace: String(config.workspace ?? 1)
    onWantWorkspaceChanged: focusedName = wantWorkspace
    onFocusedNameChanged: Bridge.changed("workspace", Number(focusedName))
    property list<QtObject> made
    readonly property ObjectModel workspaces: ObjectModel { values: [] }
    readonly property ObjectModel monitors: ObjectModel { values: [] }
    readonly property ObjectModel toplevels: ObjectModel { values: [] }
    readonly property HyprlandWorkspace focusedWorkspace: workspaces.values.find(w => w.focused) ?? null
    readonly property var activeToplevel: toplevels.values.find(t => t.activated) ?? null
    property HyprlandMonitor monitor: HyprlandMonitor { name: "DP-1"; width: Bridge.screenWidth; height: Bridge.screenHeight; activeWorkspace: root.focusedWorkspace }
    readonly property HyprlandMonitor focusedMonitor: monitor
    signal rawEvent(event: var)
    property Component windowMaker: Component { HyprlandToplevel {} }
    readonly property bool usingLua: false
    property Component maker: Component { HyprlandWorkspace { hub: root } }
    function dispatch(request) {
        Bridge.command(["hyprctl", "dispatch", request]);
        const m = /^workspace (\d+)$/.exec(request);
        if (m) focusedName = m[1];
    }
    function monitorFor(screen) { return monitor; }
    function refreshWorkspaces() {}
    function refreshMonitors() {}
    function refreshToplevels() {}
    Component.onCompleted: {
        workspaces.values = ((config.hasWorkspaces ?? true) ? [1, 2, 3, 4, 5].map(n => maker.createObject(root, { name: String(n) })) : []);
        monitors.values = [monitor];
        toplevels.values = (config.windows ?? []).map((w, i) => windowMaker.createObject(root, {
            address: "5" + i, title: w.title ?? "", activated: w.active ?? false, wayland: ToplevelManager.toplevels.values[i] ?? null, monitor,
            workspace: workspaces.values.find(s => s.name === String(w.workspace ?? 1)) ?? null, lastIpcObject: { class: w.app ?? "", pid: 100 + i, at: [0, 0], size: [800, 600], floating: false }
        }));
        for (const s of workspaces.values) s.toplevels.values = toplevels.values.filter(t => t.workspace === s);
    }
}
