pragma Singleton
import QtQml
import Bridge

// The windows in config.windows: { app, title, workspace, active }
QtObject {
    id: root
    property Component maker: Component { Toplevel {} }
    readonly property ObjectModel toplevels: ObjectModel { values: [] }
    readonly property var activeToplevel: toplevels.values.find(t => t.activated) ?? null
    Component.onCompleted: toplevels.values = (config.windows ?? []).map(w => maker.createObject(root, { appId: w.app ?? "", title: w.title ?? "", activated: w.active ?? false }))
}
