import QtQuick

// Nothing to copy here, so this is the wallpaper.
Item {
    property var captureSource
    property bool live: false
    property bool paintCursor: false
    property size constraintSize
    readonly property bool hasContent: true
    readonly property size sourceSize: Qt.size(1920, 1080)
    implicitWidth: constraintSize.width > 0 ? constraintSize.width : 320
    implicitHeight: constraintSize.height > 0 ? constraintSize.height : 180
    function captureFrame() {}
    Image { anchors.fill: parent; source: config.picture ? Qt.resolvedUrl("../../" + config.picture) : ""; fillMode: Image.PreserveAspectCrop; sourceSize.width: 640 }
}
