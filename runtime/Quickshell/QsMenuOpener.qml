import QtQml
import Bridge

QtObject {
    id: root
    property var menu: null
    readonly property ObjectModel children: ObjectModel { values: root.menu ? [root.first, root.line, root.last] : [] }
    property QsMenuEntry first: QsMenuEntry { text: "Open" }
    property QsMenuEntry line: QsMenuEntry { isSeparator: true }
    property QsMenuEntry last: QsMenuEntry { text: "Quit" }
}
