"""Talks to the server the way an agent does: over stdio, as a separate process."""

import base64
import json
import shutil
import sys

import pytest
from PySide6.QtGui import QImage
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

pytestmark = pytest.mark.anyio

COUNTER = """import QtQuick
import Quickshell

Rectangle {
    id: root
    property color ground: "#1b2024"
    property color ink: "#eeeeee"
    property color accent: "#e3a857"
    property int count: 0
    implicitWidth: 160
    implicitHeight: 48
    color: ground
    Text { anchors.centerIn: parent; text: "Count " + root.count; color: root.ink; font.pixelSize: 16 }
    TapHandler { onTapped: { root.count++; Quickshell.execDetached(["notify-send", "hi"]); Qt.openUrlExternally("https://example.com"); } }
}
"""


@pytest.fixture
def anyio_backend():
    return "asyncio"


async def call(name, arguments=None, *flags):
    server = StdioServerParameters(command=sys.executable, args=["-m", "quick_ricer_mcp.server", *flags])
    async with stdio_client(server) as (read, write), ClientSession(read, write) as session:
        await session.initialize()
        return await session.call_tool(name, arguments or {})


def text(result):
    return "\n".join(c.text for c in result.content if c.type == "text")


def pictures(result):
    return [c for c in result.content if c.type == "image"]


async def test_preview_clicks_and_blocks_commands():
    result = await call("preview", {"files": {"Counter.qml": COUNTER}, "steps": [{"action": "click", "text": "Count"}, {"action": "click", "x": 20, "y": 20}]})
    assert not result.is_error, text(result)
    answer = json.loads(text(result))
    assert answer["size"] == [160, 48]
    assert answer["visible_text"] == ["Count 2"]
    assert answer["blocked_commands"] == ["notify-send hi", "open https://example.com"] * 2
    assert "problems" not in answer
    assert len(pictures(result)) == 3
    assert len({p.data for p in pictures(result)}) == 3


async def test_preview_reports_the_line():
    result = await call("preview", {"files": {"Bad.qml": "import QtQuick\n\nItem {\n    widht: 3\n}\n"}})
    answer = json.loads(text(result))
    assert not answer["loaded"]
    assert answer["problems"][0]["line"] == 4


async def test_warning_from_the_loading_thread():
    """Qt reports this one from another thread, which used to hang the preview until it was stopped."""
    result = await call("preview", {"files": {"Bad.qml": "import QtQuick\n\nItem {\n    property real left: 3\n}\n"}})
    answer = json.loads(text(result))
    assert not answer["loaded"]
    assert answer["problems"][0]["line"] == 4


async def test_shell_with_folders():
    files = {
        "shell.qml": 'import Quickshell\nimport QtQuick\nimport qs.widgets\nShellRoot { PanelWindow { anchors { top: true; left: true; right: true } implicitHeight: 40; color: Theme.back; Counter { anchors.centerIn: parent } } }',
        "widgets/Counter.qml": COUNTER,
        "widgets/Theme.qml": 'pragma Singleton\nimport Quickshell\nimport QtQuick\nSingleton { readonly property color back: "#203040" }',
    }
    result = await call("preview", {"files": files})
    answer = json.loads(text(result))
    assert answer["loaded"] and "problems" not in answer, answer
    assert answer["size"] == [1280, 720]


async def test_check_finds_missing_hardware():
    fragile = COUNTER.replace("import Quickshell\n", "import Quickshell\nimport Quickshell.Services.Mpris\n").replace('"Count " + root.count', "Mpris.players.values[0].trackTitle")
    good = json.loads(text(await call("check", {"files": {"Counter.qml": COUNTER}})))
    assert good["passed"] and not good["advice"], good
    bad = json.loads(text(await call("check", {"files": {"Counter.qml": fragile}})))
    assert not bad["passed"]
    assert all(p.startswith("nothing connected") for p in bad["problems"]), bad


async def test_endless_loop_is_stopped(monkeypatch):
    from quick_ricer_mcp import server

    with pytest.raises(server.ToolError, match="endless loop"):
        server.run({"files": {"A.qml": "import QtQuick\nItem { Component.onCompleted: { while (true) {} } }"}, "entry": "A.qml"}, seconds=5)


async def test_every_library_widget_can_be_read_and_checked():
    from quick_ricer_mcp import server

    for widget in server.manifests():
        code = (server.LIBRARY / widget["id"] / widget["entry"]).read_text()
        answer = server.check({widget["entry"]: code})
        assert answer["passed"], (widget["id"], answer["problems"])


async def test_reference_covers_every_type():
    from quick_ricer_mcp import reference

    assert "Mpris" in reference.modules()["Quickshell.Services.Mpris"]
    for module, types in reference.modules().items():
        for name in types:
            assert reference.describe(module, name).startswith(name)
    assert "trackTitle: string" in reference.describe("Quickshell.Services.Mpris", "MprisPlayer")


async def test_config_tools_need_permission_and_stay_inside(tmp_path):
    assert (await call("list_config")).is_error
    (tmp_path / "shell.qml").write_text("old")
    flags = ("--config", str(tmp_path))
    done = await call("write_config", {"path": "shell.qml", "content": "new"}, *flags)
    assert not done.is_error and (tmp_path / "shell.qml").read_text() == "new"
    assert next((tmp_path / ".quick-ricer-backups").rglob("shell.qml")).read_text() == "old"
    assert (await call("write_config", {"path": "../out.qml", "content": "x"}, *flags)).is_error
    assert (await call("write_config", {"path": "run.sh", "content": "x"}, *flags)).is_error
    assert not (tmp_path.parent / "out.qml").exists()


async def test_a_project_can_bring_pretend_answers():
    files = {
        "Net.qml": 'pragma Singleton\nimport QtQuick\nimport Quickshell\nimport Quickshell.Io\nSingleton {\n    id: root\n    property string name: ""\n    property string place: ""\n    property bool late: false\n    Timer { interval: 20; running: true; onTriggered: root.late = true }\n    Process { running: true; command: ["nmcli", "device"]; stdout: StdioCollector { onStreamFinished: root.name = text.trim() } }\n    FileView { path: "/etc/place"; onLoaded: root.place = text() }\n}\n',
        "Main.qml": 'import QtQuick\nimport Quickshell\nimport Quickshell.Hyprland\nimport qs\nRectangle {\n    implicitWidth: 300; implicitHeight: 40\n    Text { text: [Net.name, Net.place, Net.late, Hyprland.activeToplevel?.title, DesktopEntries.byId("one.app")?.name].join(" ") }\n}\n',
        "preview.json": json.dumps({"commands": [{"match": "nmcli", "output": "Test network\n"}], "files": {"/etc/place": "Test place"}, "windows": [{"app": "one.app", "title": "Test window", "active": True}], "apps": [{"id": "one.app", "name": "Test app"}]}),
    }
    result = await call("preview", {"files": files, "entry": "Main.qml"})
    answer = json.loads(text(result))
    assert "problems" not in answer, answer
    assert answer["visible_text"] == ["Test network Test place true Test window Test app"]
    assert answer["blocked_commands"] == ["nmcli device"]


@pytest.mark.skipif(not shutil.which("Xvfb"), reason="shaders need Xvfb")
async def test_effects_are_drawn():
    glow = "import QtQuick\nimport QtQuick.Effects\nRectangle {\n    implicitWidth: 60; implicitHeight: 60; color: 'black'\n    Rectangle { anchors.centerIn: parent; width: 30; height: 30; color: 'white'; layer.enabled: true; layer.effect: MultiEffect { colorization: 1; colorizationColor: 'red' } }\n}\n"
    result = await call("preview", {"files": {"Glow.qml": glow}})
    middle = QImage.fromData(base64.b64decode(pictures(result)[0].data))
    seen = middle.pixelColor(middle.width() // 2, middle.height() // 2)
    assert seen.red() > 150 and seen.green() < 110


async def test_layers_and_the_projects_own_files():
    files = {
        "shell.qml": 'import QtQuick\nimport Quickshell\nimport Quickshell.Io\nimport Quickshell.Wayland\nShellRoot {\n    PanelWindow { anchors { top: true; left: true } implicitWidth: 100; implicitHeight: 100; color: "red"; Text { id: said } FileView { path: Quickshell.shellPath("words.txt"); onLoaded: said.text = text() } FileView { path: "/etc/hostname"; onLoaded: said.text = "read" } Component.onCompleted: { const ask = new XMLHttpRequest(); ask.open("GET", "file:///etc/hostname", false); try { ask.send(); } catch (e) {} if (ask.responseText) said.text = "read"; } }\n    PanelWindow { anchors { top: true; left: true } implicitWidth: 100; implicitHeight: 100; color: "blue"; WlrLayershell.layer: WlrLayer.Bottom; exclusionMode: ExclusionMode.Ignore }\n}\n',
        "words.txt": "Test words",
    }
    result = await call("preview", {"files": files})
    assert json.loads(text(result))["visible_text"] == ["Test words"]
    corner = QImage.fromData(base64.b64decode(pictures(result)[0].data)).pixelColor(90, 90)
    assert corner.red() > 200 and corner.blue() < 60
