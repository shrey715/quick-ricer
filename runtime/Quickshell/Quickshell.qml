pragma Singleton
import QtQml
import Bridge

QtObject {
    readonly property var screens: [({ name: "DP-1", width: Bridge.screenWidth, height: Bridge.screenHeight, x: 0, y: 0 })]
    readonly property string shellDir: ""
    property string clipboardText
    function execDetached(command) { Bridge.command(command); }
    function env(name) { return config.env?.[name] ?? ({ XDG_RUNTIME_DIR: "/run/user/1000", HOME: "/home/user", USER: "user", XDG_CURRENT_DESKTOP: "Hyprland" })[name] ?? ""; }
    // From a folder of SVGs named after the icons, when config.icons has one.
    function iconPath(name, check) { return config.icons && name && (!config.iconNames || config.iconNames.includes(name)) ? `file://${config.icons}/${name}.svg` : ""; }
    function hasThemeIcon(name) { return iconPath(name) !== ""; }
    function statePath(path) { return "/home/user/.local/state/quickshell/" + path; }
    function cachePath(path) { return "/home/user/.cache/quickshell/" + path; }
    function dataPath(path) { return "/home/user/.local/share/quickshell/" + path; }
    function shellPath(path) { return config.root ? config.root + "qs/" + path : Qt.resolvedUrl("../qs/" + path); }
    function configPath(path) { return shellPath(path); }
    function reload(hard) { Bridge.send("reload", true); }
}
