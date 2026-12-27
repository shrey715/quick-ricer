pragma Singleton
import QtQml
import Bridge

QtObject {
    id: root
    property Component maker: Component { DesktopEntry {} }
    readonly property ObjectModel applications: ObjectModel { values: [] }
    function byId(id) { return applications.values.find(e => (e.id ?? "").toLowerCase() === id.replace(/\.desktop$/, "").toLowerCase() || e.name.toLowerCase() === id.replace(/\.desktop$/, "").toLowerCase()) ?? null; }
    function heuristicLookup(name) { return byId(name); }
    // config.apps: { id, name, genericName, icon, keywords }
    Component.onCompleted: applications.values = config.apps ? config.apps.map(a => Object.assign({ id: a.name, genericName: "", comment: "", icon: "", keywords: [], categories: [], actions: [], noDisplay: false, runInTerminal: false, command: [a.id ?? a.name], execute() { Bridge.command(this.command); } }, a)) : [
        ["Browser", "Web browser", ["web", "internet"]], ["Calculator", "Calculator", ["math"]], ["Calendar", "Calendar", ["events"]], ["Camera", "Camera", []],
        ["Files", "File manager", ["folder"]], ["Image viewer", "Image viewer", ["photo", "picture"]], ["Mail", "Mail client", ["email"]], ["Music", "Music player", ["audio", "songs"]],
        ["Settings", "System settings", ["preferences"]], ["Terminal", "Terminal", ["shell", "console"]], ["Text editor", "Text editor", ["notes"]], ["Video player", "Video player", ["film"]]
    ].map(([name, genericName, keywords]) => maker.createObject(root, { name, genericName, keywords, command: [name.toLowerCase().replace(/ /g, "-")] }))
}
