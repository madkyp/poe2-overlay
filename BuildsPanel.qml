import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "js/State.js" as State
import "js/Theme.js" as Theme

// Panel de builds importadas; vive dentro de EconomyWindow (pestaña Builds).
Item {
    id: root

    property bool   isOpen:      false
    property int    offsetX:     400
    property int    offsetY:     80
    property real   windowW:     820
    property real   windowH:     560
    property string _homeDir:    ""
    property var    builds:      []          // saved imported builds
    property int    selected:    -1
    property int    variantSel:  0           // active variant tab
    property bool   importing:   false
    property string importErr:   ""
    property string _pendingUrl: ""

    onSelectedChanged: variantSel = 0

    // Builds list grouped by character class, alphabetised, headers in
    // the same array so a single Repeater renders both.
    readonly property var _groupedBuilds: {
        var groups = {}
        for (var i = 0; i < builds.length; i++) {
            var b = builds[i]
            var cls = b.charClass || "Otros"
            if (!groups[cls]) groups[cls] = { icon: b.classIcon || "", items: [] }
            groups[cls].items.push({ build: b, origIndex: i })
        }
        var classNames = Object.keys(groups).sort()
        var out = []
        for (var c = 0; c < classNames.length; c++) {
            var g = groups[classNames[c]]
            out.push({ kind: "header", className: classNames[c], icon: g.icon, count: g.items.length })
            for (var k = 0; k < g.items.length; k++) {
                var it = g.items[k]
                out.push({ kind: "item", build: it.build, origIndex: it.origIndex })
            }
        }
        return out
    }

    Component.onCompleted: {
    }

    // ── Load saved builds + position on startup ──────────────────
    Process {
        id: bHomeProc
        command: ["sh", "-c", "printf '%s' \"$HOME\""]
        stdout: StdioCollector { id: bHomeOut }
        Component.onCompleted: running = true
        onRunningChanged: {
            if (!running) {
                root._homeDir = bHomeOut.text.trim()
                bLoadProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir + "/.config/quickshell/poe2/.saved-builds\" 2>/dev/null"]
                bLoadProc.running = true
                posLoadBuildsProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir + "/.config/quickshell/poe2/.saved-pos-builds\" 2>/dev/null"]
                posLoadBuildsProc.running = true
                sizeLoadBuildsProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir + "/.config/quickshell/poe2/.saved-size-builds\" 2>/dev/null"]
                sizeLoadBuildsProc.running = true
            }
        }
    }

    Process { id: sizeSaveBuildsProc }
    Process {
        id: sizeLoadBuildsProc
        stdout: StdioCollector { id: sizeLoadBuildsOut }
        onRunningChanged: {
            if (!running) {
                var txt = sizeLoadBuildsOut.text.trim()
                if (txt && txt.indexOf("x") !== -1) {
                    var parts = txt.split("x")
                    var w = parseInt(parts[0], 10); var h = parseInt(parts[1], 10)
                    if (!isNaN(w) && w >= 600 && w <= 1800) root.windowW = w
                    if (!isNaN(h) && h >= 400 && h <= 1400) root.windowH = h
                }
            }
        }
    }

    function _saveSize() {
        if (_homeDir === "" || sizeSaveBuildsProc.running) return
        sizeSaveBuildsProc.command = ["sh", "-c",
            "printf '%sx%s' " + Math.round(windowW) + " " + Math.round(windowH) +
            " > \"" + _homeDir + "/.config/quickshell/poe2/.saved-size-builds\""]
        sizeSaveBuildsProc.running = true
    }

    // ── Save/load encoding helpers ─────────────────────────────
    // Old saved-builds files were written with the JS strings containing
    // mojibake (UTF-8 bytes interpreted as Latin-1 by Quickshell's
    // StdioCollector at import time). We can recover the original Unicode
    // by reversing that misinterpretation: take each char's Latin-1 byte
    // value and decode the byte sequence as UTF-8.
    property int _mojibakeFixCount: 0
    function _fixMojibakeString(s) {
        if (!s) return s
        var hasHigh = false
        for (var i = 0; i < s.length; i++) {
            var c = s.charCodeAt(i)
            if (c >= 0x80 && c < 0x100) { hasHigh = true; break }
            if (c >= 0x100) return s  // proper Unicode already, leave alone
        }
        if (!hasHigh) return s
        try {
            var fixed = decodeURIComponent(escape(s))
            if (fixed !== s) _mojibakeFixCount++
            return fixed
        } catch (e) { return s }
    }
    function _fixMojibakeDeep(obj) {
        if (obj === null || obj === undefined) return obj
        if (typeof obj === "string") return _fixMojibakeString(obj)
        if (Array.isArray(obj)) {
            for (var i = 0; i < obj.length; i++) obj[i] = _fixMojibakeDeep(obj[i])
            return obj
        }
        if (typeof obj === "object") {
            for (var k in obj) obj[k] = _fixMojibakeDeep(obj[k])
            return obj
        }
        return obj
    }
    // ASCII-only JSON so the saved file isn't subject to encoding
    // misinterpretation when read back.
    function _jsonAscii(obj) {
        return JSON.stringify(obj).replace(/[\u0080-\uFFFF]/g, function(c) {
            return "\\u" + ("0000" + c.charCodeAt(0).toString(16)).slice(-4)
        })
    }

    Process {
        id: bLoadProc
        stdout: StdioCollector { id: bLoadOut }
        onRunningChanged: {
            if (!running) {
                var txt = bLoadOut.text.trim()
                if (txt) {
                    try {
                        root._mojibakeFixCount = 0
                        var parsed = JSON.parse(txt)
                        root.builds = root._fixMojibakeDeep(parsed)
                        // If any mojibake was fixed in memory, rewrite the
                        // file in ASCII-only form so the issue doesn't come
                        // back next startup.
                        if (root._mojibakeFixCount > 0) Qt.callLater(root._saveBuilds)
                    } catch (e) { root.builds = [] }
                }
            }
        }
    }

    Process {
        id: bSaveProc
        onRunningChanged: {
            if (!running && root._saveQueued) {
                root._saveQueued = false
                Qt.callLater(root._saveBuilds)
            }
        }
    }
    Process { id: posSaveBuildsProc }
    Process { id: pobCopyProc }

    property bool _saveQueued: false

    // Passive tree data (loaded lazily from .cache/tree.json the first time
    // any build's passive_summary becomes visible).
    property var    _treeData:        null
    property bool   _treeLoading:     false
    property string _treeError:       ""
    // GGG sprite atlases (cached at .cache/assets/)
    property var    _frameAtlasData:  null
    property string _frameAtlasUrl:   ""
    property var    _bgAtlasData:     null
    property string _bgAtlasUrl:      ""
    property var    _skillsAtlasData: null
    property string _skillsAtlasUrl:  ""
    property string _assetsBase:      ""

    function _ensureTree() {
        if (_treeData || _treeLoading || _homeDir === "") return
        _treeLoading = true
        treeFetchProc.command = ["sh",
            _homeDir + "/.config/quickshell/poe2/scripts/ensure-cache.sh", "tree"]
        treeFetchProc.running = true
    }

    Process {
        id: treeFetchProc
        stdout: StdioCollector { id: treeFetchOut }
        onRunningChanged: {
            if (!running) {
                root._treeLoading = false
                var text = treeFetchOut.text
                if (text.length < 1000) {
                    root._treeError = "No se pudo cargar tree.json"
                    return
                }
                try { root._treeData = JSON.parse(text) }
                catch (e) { root._treeError = "tree.json inválido: " + e.message }
                // Sprite atlases — assign URLs only AFTER the JSON parses
                // so the Image components that depend on both don't render
                // an empty clip rect on first paint.
                root._assetsBase = "file://" + root._homeDir + "/.config/quickshell/poe2/.cache/assets/"
                frameJsonProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir +
                    "/.config/quickshell/poe2/.cache/assets/frame.json\" 2>/dev/null"]
                frameJsonProc.running = true
                bgJsonProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir +
                    "/.config/quickshell/poe2/.cache/assets/group-background.json\" 2>/dev/null"]
                bgJsonProc.running = true
                skillsJsonProc.command = ["sh", "-c",
                    "cat \"" + root._homeDir +
                    "/.config/quickshell/poe2/.cache/assets/skills.json\" 2>/dev/null"]
                skillsJsonProc.running = true
            }
        }
    }
    Process {
        id: frameJsonProc
        stdout: StdioCollector { id: frameJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root._frameAtlasData = JSON.parse(frameJsonOut.text)
                    root._frameAtlasUrl = root._assetsBase + "frame.webp"
                } catch (e) { /* atlas missing — falls back to no frame */ }
            }
        }
    }
    Process {
        id: bgJsonProc
        stdout: StdioCollector { id: bgJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root._bgAtlasData = JSON.parse(bgJsonOut.text)
                    root._bgAtlasUrl  = root._assetsBase + "group-background.webp"
                } catch (e) { /* optional asset */ }
            }
        }
    }
    Process {
        id: skillsJsonProc
        stdout: StdioCollector { id: skillsJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root._skillsAtlasData = JSON.parse(skillsJsonOut.text)
                    root._skillsAtlasUrl  = root._assetsBase + "skills.webp"
                } catch (e) { /* optional asset */ }
            }
        }
    }

    Process {
        id: posLoadBuildsProc
        stdout: StdioCollector { id: posLoadBuildsOut }
        onRunningChanged: {
            if (!running) {
                var txt = posLoadBuildsOut.text.trim()
                if (txt && txt.indexOf(",") !== -1) {
                    var parts = txt.split(",")
                    var x = parseInt(parts[0], 10); var y = parseInt(parts[1], 10)
                    if (!isNaN(x) && x >= 0) root.offsetX = x
                    if (!isNaN(y) && y >= 0) root.offsetY = y
                }
            }
        }
    }

    // ── Python script does fetch + extract + flatten ─────────────
    // Stage 1: run the script, output goes to /tmp/poe2-mob-build.json.
    // Stage 2: read /tmp/poe2-mob-build.json (or .err) back into QML.
    Process {
        id: fetchProc
        stdout: StdioCollector { id: fetchOut }
        onRunningChanged: {
            if (!running) {
                console.log("[Builds] fetchProc done, stdout:", fetchOut.text.trim())
                var m = fetchOut.text.match(/EXIT=(\d+)/)
                var scriptExit = m ? parseInt(m[1], 10) : -1
                if (scriptExit !== 0) {
                    readErrProc.command = ["sh", "-c", "cat /tmp/poe2-mob-build.err 2>/dev/null"]
                    readErrProc._scriptExit = scriptExit
                    readErrProc.running = true
                } else {
                    readOutProc.command = ["sh", "-c", "cat /tmp/poe2-mob-build.json"]
                    readOutProc.running = true
                }
            }
        }
    }

    Process {
        id: readErrProc
        property int _scriptExit: -1
        stdout: StdioCollector { id: readErrOut }
        onRunningChanged: {
            if (!running) {
                root.importing = false
                root.importErr = readErrOut.text.trim() || ("Script falló (exit=" + readErrProc._scriptExit + ")")
                console.log("[Builds] script error:", root.importErr)
            }
        }
    }

    Process {
        id: readOutProc
        stdout: StdioCollector { id: readOutOut }
        onRunningChanged: {
            if (!running) {
                console.log("[Builds] script JSON size:", readOutOut.text.length)
                try {
                    var guide = JSON.parse(readOutOut.text)
                    var arr = [guide]
                    for (var j = 0; j < root.builds.length; j++)
                        if (root.builds[j].id !== guide.id) arr.push(root.builds[j])
                    root.builds = arr
                    root.selected = 0
                    root._saveBuilds()
                    urlInput.text = ""
                } catch (e) {
                    root.importErr = "JSON inválido: " + e.message + " (recibidos " + readOutOut.text.length + " bytes)"
                    console.log("[Builds] JSON parse error:", root.importErr)
                }
                root.importing = false
            }
        }
    }

    function _b64encode(str) { return Qt.btoa(unescape(encodeURIComponent(str))) }

    function _saveBuilds() {
        if (root._homeDir === "") return
        if (bSaveProc.running) { root._saveQueued = true; return }
        var dst = root._homeDir + "/.config/quickshell/poe2/.saved-builds"
        var tmp = "/tmp/poe2-saved-builds.b64"
        // ASCII-escaped JSON so reads via StdioCollector can't mojibake it
        var b64 = _b64encode(_jsonAscii(root.builds))
        // Write base64 to a temp file with printf, then decode to atomic temp,
        // then rename. Splitting the pipeline avoids any ARG_MAX edge cases
        // and gives us a non-corrupt file even if the process is interrupted.
        bSaveProc.command = ["sh", "-c",
            "printf '%s' '" + b64 + "' > \"" + tmp + "\" && " +
            "base64 -d < \"" + tmp + "\" > \"" + dst + ".tmp\" && " +
            "mv \"" + dst + ".tmp\" \"" + dst + "\" && " +
            "rm -f \"" + tmp + "\""]
        bSaveProc.running = true
    }

    // Comillas seguras para sh -c
    function _shq(x) { return "'" + String(x).replace(/'/g, "'\\''") + "'" }

    // Acepta: URL de Mobalytics, enlace pobb.in, código PoB o ruta a una
    // página .html de Mobalytics guardada con Ctrl+S.
    function _import(input) {
        root.importErr = ""
        var url = (input || "").trim()
        if (url.indexOf("file://") === 0) url = decodeURIComponent(url.substring(7))
        if (url.indexOf("~/") === 0) url = root._homeDir + url.substring(1)
        var isMob  = url.indexOf("mobalytics.gg") !== -1 && url.indexOf("/builds/") !== -1
        var isFile = url.indexOf("/") === 0
        var isHtml = isFile && /\.html?$/i.test(url)
        var isPob  = url.indexOf("pobb.in/") !== -1 || (isFile && !isHtml) ||
                     (url.length > 100 && /^[A-Za-z0-9+\/_=\-\s]+$/.test(url))
        if (!isMob && !isHtml && !isPob) {
            root.importErr = "Pega una URL de Mobalytics, un enlace pobb.in o un código de Path of Building"
            return
        }
        if (fetchProc.running) return
        if (root._homeDir === "") { root.importErr = "$HOME no resuelto aún"; return }
        root._pendingUrl = url
        root.importing = true
        var script = root._homeDir + "/.config/quickshell/poe2/scripts/" +
                     (isPob ? "pob-extract.py" : "mob-extract.py")
        var outFile = "/tmp/poe2-mob-build.json"
        var errFile = "/tmp/poe2-mob-build.err"
        console.log("[Builds] _import:", isPob ? "PoB" : "Mobalytics", url.substring(0, 80))
        fetchProc.command = ["sh", "-c",
            "/usr/bin/python3 " + _shq(script) + " " + _shq(url) + " > " + outFile +
            " 2> " + errFile + "; echo EXIT=$?"]
        fetchProc.running = true
    }

    function _savePos() {
        if (_homeDir === "" || posSaveBuildsProc.running) return
        posSaveBuildsProc.command = ["sh", "-c",
            "printf '%d,%d' " + Math.round(offsetX) + " " + Math.round(offsetY) +
            " > \"" + _homeDir + "/.config/quickshell/poe2/.saved-pos-builds\""]
        posSaveBuildsProc.running = true
    }

    function _deleteSelected() { _deleteAt(selected) }

    function _deleteAt(idx) {
        if (idx < 0 || idx >= builds.length) return
        var arr = []
        for (var i = 0; i < builds.length; i++) if (i !== idx) arr.push(builds[i])
        builds = arr
        // Keep selection sensible after deletion
        if (arr.length === 0) selected = -1
        else if (selected === idx) selected = Math.min(idx, arr.length - 1)
        else if (selected > idx)   selected = selected - 1
        _saveBuilds()
    }

    // ── UI ───────────────────────────────────────────────────────
    Rectangle {
        id: panel
        visible: root.isOpen
        anchors.fill: parent
        color: "transparent"

        ColumnLayout {
            anchors { fill: parent; margins: 12 }
            spacing: 8

            // Header (drag handle)
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text { font.family: Theme.sans;
                    text: "Builds importadas"
                    color: Theme.accent; font.pixelSize: 14; font.bold: true
                    Layout.fillWidth: true
                }
            }

            // URL input row
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true; height: 28; radius: 6
                    color: Theme.bg0; border.color: Theme.line2; border.width: 1
                    TextInput { font.family: Theme.sans;
                        id: urlInput
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        color: Theme.text; font.pixelSize: 11
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        onAccepted: if (text.length > 5) root._import(text)
                    }
                    Text { font.family: Theme.sans;
                        visible: urlInput.text === ""
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        text: "URL de Mobalytics, enlace pobb.in o código de Path of Building"
                        color: Theme.text4; font.pixelSize: 11
                    }
                }

                Rectangle {
                    width: 90; height: 28; radius: 6
                    color: root.importing ? Theme.line2 : Theme.posBg
                    border.color: Theme.posLine; border.width: 1
                    Text { font.family: Theme.sans;
                        anchors.centerIn: parent
                        text: root.importing ? "..." : "Importar"
                        color: Theme.pos; font.pixelSize: 11; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.importing
                        onClicked: if (urlInput.text.length > 10) root._import(urlInput.text)
                    }
                }
            }

            Text { font.family: Theme.sans;
                visible: root.importErr !== ""
                text: "⚠ " + root.importErr
                color: Theme.neg; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap
            }

            // Body — list + detail
            RowLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                spacing: 8

                // List
                Rectangle {
                    Layout.preferredWidth: 230
                    Layout.fillHeight: true
                    color: Theme.bg0; border.color: Theme.line; border.width: 1; radius: 6

                    ScrollView {
                        id: listScroll
                        anchors.fill: parent; anchors.margins: 4
                        clip: true
                        contentWidth: availableWidth
                        contentHeight: listCol.implicitHeight
                        ScrollBar.vertical.policy: ScrollBar.AsNeeded
                        ColumnLayout {
                            id: listCol
                            width: listScroll.availableWidth
                            spacing: 2

                            Text { font.family: Theme.sans;
                                visible: root.builds.length === 0
                                text: "  Pega arriba una URL de Mobalytics, un enlace pobb.in o un código de Path of Building."
                                color: Theme.text4; font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                                Layout.margins: 6
                            }

                            // Build the grouped model client-side: array of
                            // { kind: "header", className, icon } and
                            // { kind: "item", build, origIndex } entries.
                            Repeater {
                                model: root._groupedBuilds
                                Loader {
                                    Layout.fillWidth: true
                                    sourceComponent: modelData.kind === "header" ? headerRow : itemRow
                                    property var rowData: modelData
                                }
                            }

                            Component {
                                id: headerRow
                                Rectangle {
                                    width: parent ? parent.width : 0
                                    height: 26
                                    color: Theme.bg2
                                    radius: 6
                                    RowLayout {
                                        anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
                                        spacing: 6
                                        Image {
                                            visible: rowData && rowData.icon !== ""
                                            source: rowData ? rowData.icon : ""
                                            sourceSize.width: 18; sourceSize.height: 18
                                            width: 18; height: 18
                                            fillMode: Image.PreserveAspectFit
                                        }
                                        Text { font.family: Theme.sans;
                                            text: rowData ? rowData.className : ""
                                            color: Theme.accent; font.pixelSize: 11; font.bold: true
                                            Layout.fillWidth: true
                                        }
                                        Text { font.family: Theme.sans;
                                            text: rowData ? "(" + rowData.count + ")" : ""
                                            color: Theme.text4; font.pixelSize: 9
                                        }
                                    }
                                }
                            }

                            Component {
                                id: itemRow
                                Rectangle {
                                    width: parent ? parent.width : 0
                                    height: 42
                                    radius: 6
                                    color: rowData && rowData.origIndex === root.selected ? Theme.line : (rowMouse.containsMouse ? Theme.bg2 : "transparent")
                                    border.color: rowData && rowData.origIndex === root.selected ? Theme.text3 : "transparent"
                                    border.width: 1

                                    MouseArea {
                                        id: rowMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: if (rowData) root.selected = rowData.origIndex
                                    }

                                    RowLayout {
                                        anchors { fill: parent; margins: 6 }
                                        spacing: 4

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Text { font.family: Theme.sans;
                                                text: rowData && rowData.build ? rowData.build.name : ""
                                                color: Theme.text2; font.pixelSize: 10; font.bold: true
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                            Text { font.family: Theme.sans;
                                                text: {
                                                    if (!rowData || !rowData.build) return ""
                                                    var b = rowData.build
                                                    var asc = b.ascendancy ? "  ·  " + b.ascendancy : ""
                                                    return "by " + b.author + asc
                                                }
                                                color: Theme.text4; font.pixelSize: 9
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }

                                        Rectangle {
                                            visible: rowMouse.containsMouse || trashMouse.containsMouse
                                            Layout.alignment: Qt.AlignVCenter
                                            width: 22; height: 22; radius: 6
                                            color: trashMouse.containsMouse ? Theme.negBg : "transparent"
                                            border.color: trashMouse.containsMouse ? Theme.negLine : "transparent"
                                            border.width: 1
                                            Text { font.family: Theme.sans;
                                                anchors.centerIn: parent
                                                text: "🗑"
                                                color: Theme.neg; font.pixelSize: 11
                                            }
                                            MouseArea {
                                                id: trashMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: if (rowData) root._deleteAt(rowData.origIndex)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Detail
                Rectangle {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    color: Theme.bg0; border.color: Theme.line; border.width: 1; radius: 6

                    ScrollView {
                        id: detailScroll
                        anchors.fill: parent; anchors.margins: 10
                        clip: true
                        contentWidth: availableWidth
                        contentHeight: detail.implicitHeight
                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                        ColumnLayout {
                            id: detail
                            width: detailScroll.availableWidth
                            spacing: 10

                            property var current: (root.selected >= 0 && root.selected < root.builds.length)
                                                  ? root.builds[root.selected] : null
                            property var activeVariant: {
                                if (!current || !current.variants) return null
                                var vs = current.variants
                                if (root.variantSel < 0 || root.variantSel >= vs.length) return null
                                return vs[root.variantSel]
                            }

                            // Empty state
                            Text { font.family: Theme.sans;
                                visible: !detail.current
                                text: "Selecciona una build de la lista o importa una nueva."
                                color: Theme.text4; font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            // Header
                            ColumnLayout {
                                visible: !!detail.current
                                Layout.fillWidth: true; spacing: 3

                                Text { font.family: Theme.serif;
                                    text: detail.current ? detail.current.name : ""
                                    color: Theme.accent; font.pixelSize: 13; font.bold: true
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                                RowLayout {
                                    spacing: 6
                                    Text { font.family: Theme.sans;
                                        text: detail.current ? "by " + detail.current.author : ""
                                        color: Theme.text3; font.pixelSize: 10
                                    }
                                    Item { Layout.fillWidth: true }
                                    Text { font.family: Theme.sans;
                                        text: "→ Mobalytics"
                                        color: Theme.info; font.pixelSize: 10
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: if (detail.current) Qt.openUrlExternally(detail.current.url)
                                        }
                                    }
                                    Text { font.family: Theme.sans;
                                        text: root.importing ? "⏳" : "🔄"
                                        color: Theme.pos; font.pixelSize: 11
                                        MouseArea {
                                            id: refreshMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            enabled: !root.importing
                                            onClicked: if (detail.current && detail.current.url) root._import(detail.current.url)
                                        }
                                    }
                                    Text { font.family: Theme.sans;
                                        text: "🗑"
                                        color: Theme.neg; font.pixelSize: 11
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: root._deleteSelected()
                                        }
                                    }
                                }
                                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.line }
                            }

                            // Section delegate — reused for both top-level and variant sections
                            Component {
                                id: sectionDelegate
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 4

                                    Text { font.family: Theme.sans;
                                        visible: !!modelData.title
                                        text: modelData.title || ""
                                        color: Theme.info; font.pixelSize: 12; font.bold: true
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Text { font.family: Theme.sans;
                                        visible: modelData.kind === "text"
                                        text: modelData.body || ""
                                        color: Theme.text2; font.pixelSize: 11
                                        wrapMode: Text.WordWrap
                                        textFormat: Text.PlainText
                                        Layout.fillWidth: true
                                    }

                                    RowLayout {
                                        visible: modelData.kind === "strengths"
                                        Layout.fillWidth: true; spacing: 10

                                        ColumnLayout {
                                            Layout.fillWidth: true; Layout.alignment: Qt.AlignTop
                                            Text { font.family: Theme.sans; text: "Strengths"; color: Theme.pos; font.pixelSize: 10; font.bold: true }
                                            Repeater {
                                                model: modelData.strengths || []
                                                Text { font.family: Theme.sans;
                                                    text: "✓ " + modelData
                                                    color: Theme.pos; font.pixelSize: 10
                                                    wrapMode: Text.WordWrap
                                                    Layout.fillWidth: true
                                                }
                                            }
                                        }
                                        ColumnLayout {
                                            Layout.fillWidth: true; Layout.alignment: Qt.AlignTop
                                            Text { font.family: Theme.sans; text: "Weaknesses"; color: Theme.neg; font.pixelSize: 10; font.bold: true }
                                            Repeater {
                                                model: modelData.weaknesses || []
                                                Text { font.family: Theme.sans;
                                                    text: "✗ " + modelData
                                                    color: Theme.neg; font.pixelSize: 10
                                                    wrapMode: Text.WordWrap
                                                    Layout.fillWidth: true
                                                }
                                            }
                                        }
                                    }

                                    // ── Equipo: tarjetas con imagen ─────────────
                                    GridLayout {
                                        id: gearGrid
                                        visible: modelData.kind === "equipment_real"
                                        Layout.fillWidth: true
                                        columns: width > 640 ? 2 : 1
                                        columnSpacing: 8; rowSpacing: 8

                                        Repeater {
                                            model: modelData.items || []
                                            Rectangle {
                                                id: gearCard
                                                property var it: modelData
                                                property bool expanded: false
                                                readonly property string rar: (it.rarity || (it.isUnique ? "unique" : "")).toLowerCase()
                                                readonly property color rarColor:
                                                    rar === "unique" ? "#c87a3a" :
                                                    rar === "rare"   ? "#e6d873" :
                                                    rar === "magic"  ? "#8d8dff" : Theme.text
                                                readonly property string ownName: (it.name || "").split(" — ")[0]
                                                readonly property string baseName: {
                                                    var p = (it.name || "").split(" — ")
                                                    return p.length > 1 ? p[1] : (it.base || "")
                                                }
                                                readonly property int maxMods: 4
                                                Layout.fillWidth: true
                                                Layout.alignment: Qt.AlignTop
                                                implicitHeight: Math.max(gearIcon.height, gearText.implicitHeight) + 16
                                                radius: 8
                                                color: gearMa.containsMouse ? Theme.bg3 : Theme.bg2
                                                border.width: 1
                                                border.color: Qt.rgba(rarColor.r, rarColor.g, rarColor.b, 0.35)

                                                MouseArea {
                                                    id: gearMa
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: (gearCard.it.mods || []).length > gearCard.maxMods
                                                                 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                    onClicked: gearCard.expanded = !gearCard.expanded
                                                }

                                                // Hueco de la imagen (fondo oscuro, borde de rareza)
                                                Rectangle {
                                                    id: gearIcon
                                                    anchors { left: parent.left; top: parent.top; margins: 8 }
                                                    width: 60; height: 60; radius: 6
                                                    color: Theme.bg0
                                                    border.width: 1
                                                    border.color: Qt.rgba(gearCard.rarColor.r, gearCard.rarColor.g, gearCard.rarColor.b, 0.5)
                                                    Image {
                                                        id: gearImg
                                                        anchors { fill: parent; margins: 4 }
                                                        source: gearCard.it.iconUrl || ""
                                                        fillMode: Image.PreserveAspectFit
                                                        asynchronous: true; smooth: true; mipmap: true
                                                    }
                                                    Text {
                                                        anchors.centerIn: parent
                                                        visible: gearImg.status !== Image.Ready
                                                        text: (gearCard.it.slot || "?").charAt(0)
                                                        color: Theme.text4
                                                        font.family: Theme.serif; font.pixelSize: 22
                                                    }
                                                }

                                                ColumnLayout {
                                                    id: gearText
                                                    anchors { left: gearIcon.right; right: parent.right; top: parent.top
                                                              leftMargin: 10; rightMargin: 10; topMargin: 8 }
                                                    spacing: 1
                                                    Text { font.family: Theme.sans
                                                        text: (gearCard.it.slot || "").toUpperCase()
                                                        color: Theme.text4; font.pixelSize: 8; font.letterSpacing: 1
                                                    }
                                                    Text { font.family: Theme.serif
                                                        Layout.fillWidth: true
                                                        text: gearCard.ownName
                                                        color: gearCard.rarColor
                                                        font.pixelSize: 13; font.bold: true
                                                        wrapMode: Text.WordWrap
                                                    }
                                                    Text { font.family: Theme.sans
                                                        visible: gearCard.baseName !== ""
                                                        Layout.fillWidth: true
                                                        text: gearCard.baseName
                                                        color: Theme.text3; font.pixelSize: 10
                                                        wrapMode: Text.WordWrap
                                                    }
                                                    Rectangle {
                                                        visible: (gearCard.it.mods || []).length > 0
                                                        Layout.fillWidth: true; Layout.topMargin: 3; Layout.bottomMargin: 2
                                                        height: 1; color: Theme.line
                                                    }
                                                    Repeater {
                                                        model: {
                                                            var m = gearCard.it.mods || []
                                                            return gearCard.expanded ? m : m.slice(0, gearCard.maxMods)
                                                        }
                                                        Text { font.family: Theme.sans
                                                            Layout.fillWidth: true
                                                            text: modelData
                                                            color: modelData.indexOf("Grants Skill") === 0 || modelData.indexOf("Bonded") === 0
                                                                   ? Theme.text3 : "#9fb4ff"
                                                            font.pixelSize: 10
                                                            wrapMode: Text.WordWrap
                                                        }
                                                    }
                                                    Text { font.family: Theme.sans
                                                        visible: (gearCard.it.mods || []).length > gearCard.maxMods
                                                        text: gearCard.expanded ? "▲ menos"
                                                              : "▼ " + ((gearCard.it.mods || []).length - gearCard.maxMods) + " mods más"
                                                        color: Theme.accentDim; font.pixelSize: 9
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // ── Gemas: tarjeta por grupo con soportes ───
                                    GridLayout {
                                        visible: modelData.kind === "skills_real"
                                        Layout.fillWidth: true
                                        columns: width > 640 ? 2 : 1
                                        columnSpacing: 8; rowSpacing: 8

                                        Repeater {
                                            model: modelData.groups || []
                                            Rectangle {
                                                id: gemCard
                                                property var g: modelData
                                                Layout.fillWidth: true
                                                Layout.alignment: Qt.AlignTop
                                                implicitHeight: gemCol.implicitHeight + 16
                                                radius: 8
                                                color: Theme.bg2
                                                border.width: 1; border.color: Theme.line

                                                ColumnLayout {
                                                    id: gemCol
                                                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
                                                    spacing: 6

                                                    RowLayout {
                                                        spacing: 10
                                                        Rectangle {
                                                            width: 44; height: 44; radius: 22
                                                            color: Theme.bg0
                                                            border.width: 1; border.color: Theme.accentLine
                                                            Image {
                                                                id: gemImg
                                                                anchors { fill: parent; margins: 3 }
                                                                source: gemCard.g.mainIcon || ""
                                                                fillMode: Image.PreserveAspectFit
                                                                asynchronous: true; smooth: true; mipmap: true
                                                            }
                                                            Text {
                                                                anchors.centerIn: parent
                                                                visible: gemImg.status !== Image.Ready
                                                                text: (gemCard.g.main || "?").charAt(0)
                                                                color: Theme.accentDim
                                                                font.family: Theme.serif; font.pixelSize: 18
                                                            }
                                                        }
                                                        ColumnLayout {
                                                            Layout.fillWidth: true; spacing: 0
                                                            Text { font.family: Theme.serif
                                                                Layout.fillWidth: true
                                                                text: gemCard.g.main || ""
                                                                color: Theme.accent; font.pixelSize: 13; font.bold: true
                                                                elide: Text.ElideRight
                                                            }
                                                            Text { font.family: Theme.sans
                                                                visible: !!gemCard.g.level
                                                                text: "Nivel " + gemCard.g.level
                                                                      + ((gemCard.g.supports || []).length
                                                                         ? "  ·  " + gemCard.g.supports.length + " soporte"
                                                                           + (gemCard.g.supports.length > 1 ? "s" : "") : "")
                                                                color: Theme.text4; font.pixelSize: 9
                                                            }
                                                        }
                                                    }

                                                    Flow {
                                                        visible: (gemCard.g.supports || []).length > 0
                                                        Layout.fillWidth: true
                                                        spacing: 4
                                                        Repeater {
                                                            model: gemCard.g.supports || []
                                                            Rectangle {
                                                                property string ic: (gemCard.g.supportIcons || [])[index] || ""
                                                                height: 24; radius: 12
                                                                width: supRow.implicitWidth + 14
                                                                color: Theme.bg1
                                                                border.width: 1; border.color: Theme.line2
                                                                Row {
                                                                    id: supRow
                                                                    anchors.centerIn: parent
                                                                    spacing: 5
                                                                    Image {
                                                                        visible: parent.parent.ic !== "" && status === Image.Ready
                                                                        source: parent.parent.ic
                                                                        width: 18; height: 18
                                                                        anchors.verticalCenter: parent.verticalCenter
                                                                        fillMode: Image.PreserveAspectFit
                                                                        asynchronous: true; smooth: true; mipmap: true
                                                                    }
                                                                    Text { font.family: Theme.sans
                                                                        anchors.verticalCenter: parent.verticalCenter
                                                                        text: modelData
                                                                        color: Theme.text2; font.pixelSize: 10
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // Passive tree summary
                                    ColumnLayout {
                                        visible: modelData.kind === "passive_summary"
                                        Layout.fillWidth: true; spacing: 4

                                        // Kick off lazy load of tree data the first time we show
                                        Component.onCompleted: root._ensureTree()

                                        // The interactive tree render
                                        PassiveTreeView {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 460
                                            treeData:         root._treeData
                                            frameAtlasUrl:    root._frameAtlasUrl
                                            frameAtlasData:   root._frameAtlasData
                                            bgAtlasUrl:       root._bgAtlasUrl
                                            bgAtlasData:      root._bgAtlasData
                                            skillsAtlasUrl:   root._skillsAtlasUrl
                                            skillsAtlasData:  root._skillsAtlasData
                                            charClass:        detail.current ? (detail.current.charClass  || "") : ""
                                            ascendancyName:   detail.current ? (detail.current.ascendancy || "") : ""
                                            allocatedNodeIds: modelData.allocatedIds  || []
                                            ascendancyIds:    modelData.ascendancyIds || []
                                        }

                                        Text { font.family: Theme.sans;
                                            visible: root._treeLoading
                                            text: "Cargando árbol de pasivas…"
                                            color: Theme.text3; font.pixelSize: 10
                                            Layout.fillWidth: true
                                        }
                                        Text { font.family: Theme.sans;
                                            visible: root._treeError !== ""
                                            text: "⚠ " + root._treeError
                                            color: Theme.neg; font.pixelSize: 10
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8
                                            Text { font.family: Theme.sans;
                                                text: "▣ " + (modelData.mainCount || 0) + " nodos principales" +
                                                      (modelData.ascendancyCount ? "  ·  " + modelData.ascendancyCount + " ascendancy" : "") +
                                                      (modelData.jewels && modelData.jewels.length ? "  ·  " + modelData.jewels.length + " jewels" : "")
                                                color: Theme.text2; font.pixelSize: 11
                                                Layout.fillWidth: true
                                            }
                                            Rectangle {
                                                width: treeLinkText.implicitWidth + 14; height: 22; radius: 6
                                                color: Theme.bg3; border.color: Theme.text4; border.width: 1
                                                Text { font.family: Theme.sans;
                                                    id: treeLinkText
                                                    anchors.centerIn: parent
                                                    text: "🌳 Ver árbol en Mobalytics"
                                                    color: Theme.info; font.pixelSize: 10; font.bold: true
                                                }
                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: if (detail.current) Qt.openUrlExternally(detail.current.url)
                                                }
                                            }
                                        }

                                        Flow {
                                            visible: modelData.jewels && modelData.jewels.length > 0
                                            Layout.fillWidth: true
                                            spacing: 6
                                            Repeater {
                                                model: modelData.jewels || []
                                                Rectangle {
                                                    width: jewelRow.implicitWidth + 14
                                                    height: 28
                                                    radius: 6
                                                    color: Theme.bg2
                                                    border.color: modelData.isUnique ? "#af6025" : Theme.line2
                                                    border.width: 1
                                                    RowLayout {
                                                        id: jewelRow
                                                        anchors.centerIn: parent
                                                        spacing: 4
                                                        Image {
                                                            visible: modelData.iconUrl !== ""
                                                            source: modelData.iconUrl
                                                            sourceSize.width: 20; sourceSize.height: 20
                                                            width: 20; height: 20
                                                            fillMode: Image.PreserveAspectFit
                                                        }
                                                        Text { font.family: Theme.sans;
                                                            text: modelData.name
                                                            color: modelData.isUnique ? "#af6025" : Theme.text2
                                                            font.pixelSize: 9
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.bg2; Layout.topMargin: 4 }
                                }
                            }

                            // Top-level sections (overview, strengths/weaknesses)
                            Repeater {
                                model: detail.current ? (detail.current.sections || []) : []
                                delegate: sectionDelegate
                            }

                            // ── Variant tabs ────────────────────────────
                            Flow {
                                visible: !!detail.current && (detail.current.variants || []).length > 0
                                Layout.fillWidth: true
                                Layout.topMargin: 8
                                spacing: 4

                                Repeater {
                                    model: detail.current ? (detail.current.variants || []) : []

                                    Rectangle {
                                        property bool active: index === root.variantSel
                                        height: 26
                                        width: tabLabel.implicitWidth + 18
                                        radius: 6
                                        color: active ? Theme.line2 : Theme.bg2
                                        border.color: active ? Theme.info : Theme.line2
                                        border.width: 1

                                        Text { font.family: Theme.sans;
                                            id: tabLabel
                                            anchors.centerIn: parent
                                            text: modelData.title || ("Variant " + index)
                                            color: parent.active ? Theme.info : Theme.text2
                                            font.pixelSize: 10
                                            font.bold: parent.active
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.variantSel = index
                                        }

                                        // Active-tab underline
                                        Rectangle {
                                            visible: parent.active
                                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                            height: 2
                                            color: Theme.accent
                                        }
                                    }
                                }
                            }

                            // Variant description
                            Text { font.family: Theme.sans;
                                visible: !!detail.activeVariant && !!detail.activeVariant.description
                                text: detail.activeVariant ? detail.activeVariant.description : ""
                                color: Theme.text2; font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                textFormat: Text.PlainText
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                            }

                            // Selected variant's sections
                            Repeater {
                                model: detail.activeVariant ? (detail.activeVariant.sections || []) : []
                                delegate: sectionDelegate
                            }

                            // PoB code — fixed-height scrollable box + Copy button
                            ColumnLayout {
                                visible: !!detail.current && !!detail.current.pobCode
                                Layout.fillWidth: true
                                Layout.topMargin: 8
                                spacing: 3

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { font.family: Theme.sans;
                                        text: "Path of Building code"
                                        color: Theme.info; font.pixelSize: 12; font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        width: 80; height: 22; radius: 6
                                        color: Theme.posBg; border.color: Theme.posLine; border.width: 1
                                        Text { font.family: Theme.sans;
                                            anchors.centerIn: parent
                                            text: "📋 Copiar"
                                            color: Theme.pos; font.pixelSize: 10; font.bold: true
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (detail.current && detail.current.pobCode) {
                                                    pobCopyProc.command = ["sh", "-c",
                                                        "printf '%s' '" +
                                                        Qt.btoa(unescape(encodeURIComponent(detail.current.pobCode))) +
                                                        "' | base64 -d | wl-copy"]
                                                    pobCopyProc.running = true
                                                }
                                            }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 80
                                    color: Theme.bg0; border.color: Theme.text4; border.width: 1; radius: 6
                                    clip: true

                                    ScrollView {
                                        anchors.fill: parent
                                        anchors.margins: 4
                                        clip: true
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        TextEdit {
                                            id: pobText
                                            width: parent.width
                                            text: detail.current ? (detail.current.pobCode || "") : ""
                                            color: Theme.text2; font.pixelSize: 9; font.family: Theme.mono
                                            wrapMode: TextEdit.WrapAnywhere
                                            readOnly: true
                                            selectByMouse: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
