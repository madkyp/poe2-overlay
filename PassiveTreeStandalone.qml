import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import "js/State.js" as State
import "js/SpriteAtlas.js" as SpriteAtlas
import "js/Theme.js" as Theme

// Standalone fullscreen-ish viewer for the PoE2 passive tree.
// Uses real passive icons from Mobalytics' public CDN (which mirrors
// PoE2 game assets under the same path scheme PoB uses):
//   Art/2DArt/SkillIcons/passives/<x>.dds  →  cdn.mobalytics.gg/.../<x>.webp
//
// V1: renders all nodes; connections drawn with Canvas; pan/zoom only.
// No build-specific allocation highlighting yet — that's the next step
// once the visuals are validated.

PanelWindow {
    id: root
    // Mientras está abierta la ventana se queda con el teclado (si no, el juego
    // se lo come junto con el ratón); Esc la cierra y devuelve el control al juego.
    Shortcut { sequence: "Escape"; enabled: root.isOpen; onActivated: State.setPassiveStandaloneOpen(false) }


    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.margins.left: isOpen ? offsetX : 0
    WlrLayershell.margins.top:  isOpen ? offsetY : 0

    anchors.top:  true
    anchors.left: true

    color: "transparent"
    implicitWidth:  isOpen ? windowW : 1
    implicitHeight: isOpen ? windowH : 1

    property bool   isOpen:     false
    property int    offsetX:    200
    property int    offsetY:    50
    property real   windowW:    1100
    property real   windowH:    800
    property var    treeData:           null
    // GGG sprite atlases
    property string frameAtlasUrl:      ""
    property var    frameAtlasData:     null
    property string bgAtlasUrl:         ""
    property var    bgAtlasData:        null
    property string skillsAtlasUrl:     ""
    property var    skillsAtlasData:    null

    // View transform (much smaller initial scale than PassiveTreeView since
    // the panel is bigger and we want to see most of the tree)
    property real   scale:    0.05
    property real   panX:     0
    property real   panY:     0
    property real   minScale: 0.015
    property real   maxScale: 0.4

    // Hover state
    property string _hoverId:    ""
    property real   _hoverScreenX: 0
    property real   _hoverScreenY: 0

    // Class/ascendancy selection
    property string selectedClass:      "Monk"
    property string selectedAscendancy: "Invoker"

    function _ascendanciesFor(cls) {
        if (!treeData || !treeData.classes) return []
        for (var k in treeData.classes) {
            if (treeData.classes[k].name === cls)
                return (treeData.classes[k].ascendancies || []).map(function(a) { return a.name })
        }
        return []
    }
    function _classNames() {
        if (!treeData || !treeData.classes) return []
        var out = []
        // Only playable classes: the export also lists Marauder/Templar with
        // no ascendancies (not in the game yet as of 1.0).
        for (var k in treeData.classes) {
            var c = treeData.classes[k]
            if ((c.ascendancies || []).length > 0) out.push(c.name)
        }
        return out.sort()
    }
    function _portraitUrl(cls, asc) {
        if (!cls || !asc) return ""
        var c = cls.toLowerCase().replace(/\s+/g, "-")
        var a = asc.toLowerCase().replace(/\s+/g, "-")
        return "https://cdn.mobalytics.gg/assets/poe-2/images/game/classes/header/" + c + "-" + a + ".jpg"
    }

    Component.onCompleted: {
        State.addPassiveStandaloneListener(function(v) {
            root.isOpen = v
            if (v && !root.treeData) root._loadTree()
        })
    }

    function _updateHover(mx, my) {
        var positions = nodesView ? nodesView.positionsById : null
        if (!positions) { _hoverId = ""; return }
        // Generous hit radius (in tree coords); scales inversely with zoom
        var hitR = 80 / Math.max(0.02, scale)
        var tx = (mx - panX) / scale
        var ty = (my - panY) / scale
        var bestId = "", bestDist = 1e9
        for (var nid in positions) {
            var p = positions[nid]
            var dx = p.x - tx, dy = p.y - ty
            var d  = dx * dx + dy * dy
            if (d < hitR * hitR && d < bestDist) { bestDist = d; bestId = nid }
        }
        _hoverId = bestId
        if (bestId) {
            _hoverScreenX = positions[bestId].x * scale + panX
            _hoverScreenY = positions[bestId].y * scale + panY
        }
    }

    function _iconUrl(icon) {
        // GGG paths end in .png, older PoB-derived ones in .dds — Mobalytics
        // CDN serves them all as .webp from the same base path.
        if (!icon || icon.length < 5) return ""
        return "https://cdn.mobalytics.gg/assets/poe-2/images/game/" +
               icon.replace(/\.(dds|png|avif|jpg|jpeg)$/i, ".webp")
    }

    function _centreTree() {
        if (!treeData) return
        panX = windowW / 2
        panY = windowH / 2
    }

    // Load tree.json from cache
    Process {
        id: loadProc
        stdout: StdioCollector { id: loadOut }
        property bool _ran: false
        onRunningChanged: {
            if (!running && _ran) {
                try {
                    root.treeData = JSON.parse(loadOut.text)
                    root._centreTree()
                    canvas.requestPaint()
                } catch (e) {
                    console.log("[PassiveTreeStandalone] parse error:", e.message)
                }
            }
        }
    }

    function _loadTree() {
        homeResolver.running = true
    }

    Process {
        id: homeResolver
        command: ["sh", "-c", "printf '%s' \"$HOME\""]
        stdout: StdioCollector { id: homeOut }
        onRunningChanged: {
            if (!running) {
                var home = homeOut.text.trim()
                loadProc._ran = true
                loadProc.command = ["sh",
                    home + "/.config/quickshell/poe2/scripts/ensure-cache.sh", "tree"]
                loadProc.running = true
                root._assetsBase = "file://" + home + "/.config/quickshell/poe2/.cache/assets/"
                frameAtlasJsonProc.command = ["sh", "-c",
                    "cat \"" + home + "/.config/quickshell/poe2/.cache/assets/frame.json\" 2>/dev/null"]
                frameAtlasJsonProc.running = true
                bgAtlasJsonProc.command = ["sh", "-c",
                    "cat \"" + home + "/.config/quickshell/poe2/.cache/assets/group-background.json\" 2>/dev/null"]
                bgAtlasJsonProc.running = true
                skillsAtlasJsonProc.command = ["sh", "-c",
                    "cat \"" + home + "/.config/quickshell/poe2/.cache/assets/skills.json\" 2>/dev/null"]
                skillsAtlasJsonProc.running = true
            }
        }
    }
    property string _assetsBase: ""
    Process {
        id: frameAtlasJsonProc
        stdout: StdioCollector { id: frameAtlasJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root.frameAtlasData = JSON.parse(frameAtlasJsonOut.text)
                    root.frameAtlasUrl = root._assetsBase + "frame.webp"
                    console.log("[Tree] frame atlas loaded:",
                                Object.keys(root.frameAtlasData.frames || {}).length,
                                "frames; url:", root.frameAtlasUrl)
                } catch (e) {
                    console.log("[Tree] frame atlas FAILED:", e.message,
                                "bytes:", frameAtlasJsonOut.text.length)
                }
            }
        }
    }
    Process {
        id: bgAtlasJsonProc
        stdout: StdioCollector { id: bgAtlasJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root.bgAtlasData = JSON.parse(bgAtlasJsonOut.text)
                    root.bgAtlasUrl   = root._assetsBase + "group-background.webp"
                } catch (e) { /* optional */ }
            }
        }
    }
    Process {
        id: skillsAtlasJsonProc
        stdout: StdioCollector { id: skillsAtlasJsonOut }
        onRunningChanged: {
            if (!running) {
                try {
                    root.skillsAtlasData = JSON.parse(skillsAtlasJsonOut.text)
                    root.skillsAtlasUrl  = root._assetsBase + "skills.webp"
                    console.log("[Tree] skills atlas loaded:",
                                Object.keys(root.skillsAtlasData.frames || {}).length,
                                "icons; url:", root.skillsAtlasUrl)
                } catch (e) {
                    console.log("[Tree] skills atlas FAILED:", e.message,
                                "bytes:", skillsAtlasJsonOut.text.length)
                }
            }
        }
    }

    Rectangle {
        id: panel
        visible: root.isOpen
        anchors.fill: parent
        color: Theme.bg0
        border.color: Theme.accentDim
        border.width: 1
        radius: 10

        // ── Header bar ────────────────────────────────────────
        Rectangle {
            id: header
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 36
            color: Theme.bg2
            radius: 10

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 10

                Text { font.family: Theme.serif;
                    text: "⠿  Árbol de pasivas"
                    color: Theme.accent; font.pixelSize: 13; font.bold: true
                    Layout.fillWidth: true
                    MouseArea {
                        anchors.fill: parent
                        property real mx: 0; property real my: 0
                        property int  ox: 0; property int  oy: 0
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        onPressed:         { mx = mouseX; my = mouseY; ox = root.offsetX; oy = root.offsetY }
                        onPositionChanged: { if (pressed) { root.offsetX = Math.max(0, ox + (mouseX - mx)); root.offsetY = Math.max(0, oy + (mouseY - my)) } }
                    }
                }

                Text { font.family: Theme.sans;
                    text: "Zoom: " + Math.round(root.scale * 1000) / 10 + "%"
                    color: Theme.text4; font.pixelSize: 10
                }

                ComboBox {
                    id: classCombo
                    Layout.preferredWidth: 140
                    Layout.preferredHeight: 26
                    model: root._classNames()
                    currentIndex: {
                        var names = model || []
                        var i = names.indexOf(root.selectedClass)
                        return i >= 0 ? i : 0
                    }
                    onActivated: {
                        root.selectedClass = currentText
                        var ascs = root._ascendanciesFor(currentText)
                        ascCombo.model = ascs
                        ascCombo.currentIndex = 0
                        root.selectedAscendancy = ascs.length > 0 ? ascs[0] : ""
                        nodesView.recompute()
                    }

                    background: Rectangle {
                        color: Theme.bg2; border.color: Theme.line2; border.width: 1; radius: 6
                    }
                    contentItem: Text { font.family: Theme.sans;
                        leftPadding: 8; rightPadding: classCombo.indicator.width + 4
                        text: classCombo.displayText
                        color: Theme.accent
                        font.pixelSize: 11; font.bold: true
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    popup: Popup {
                        y: classCombo.height + 2
                        width: classCombo.width
                        implicitHeight: contentItem.implicitHeight
                        padding: 1
                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: classCombo.popup.visible ? classCombo.delegateModel : null
                            currentIndex: classCombo.highlightedIndex
                        }
                        background: Rectangle { color: Theme.bg0; border.color: Theme.line2; border.width: 1; radius: 6 }
                    }
                    delegate: ItemDelegate {
                        width: classCombo.width
                        height: 24
                        contentItem: Text { font.family: Theme.sans;
                            text: modelData
                            color: classCombo.highlightedIndex === index ? Theme.accentHi : Theme.text2
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: 8
                        }
                        background: Rectangle {
                            color: classCombo.highlightedIndex === index ? Theme.line : "transparent"
                        }
                    }
                }

                ComboBox {
                    id: ascCombo
                    Layout.preferredWidth: 180
                    Layout.preferredHeight: 26
                    model: root._ascendanciesFor(root.selectedClass)
                    currentIndex: {
                        var ascs = model || []
                        var i = ascs.indexOf(root.selectedAscendancy)
                        return i >= 0 ? i : 0
                    }
                    onActivated: {
                        root.selectedAscendancy = currentText
                        nodesView.recompute()
                    }

                    background: Rectangle {
                        color: Theme.bg2; border.color: Theme.line2; border.width: 1; radius: 6
                    }
                    contentItem: Text { font.family: Theme.sans;
                        leftPadding: 8; rightPadding: ascCombo.indicator.width + 4
                        text: ascCombo.displayText
                        color: Theme.info
                        font.pixelSize: 11; font.bold: true
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    popup: Popup {
                        y: ascCombo.height + 2
                        width: ascCombo.width
                        implicitHeight: contentItem.implicitHeight
                        padding: 1
                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: ascCombo.popup.visible ? ascCombo.delegateModel : null
                            currentIndex: ascCombo.highlightedIndex
                        }
                        background: Rectangle { color: Theme.bg0; border.color: Theme.line2; border.width: 1; radius: 6 }
                    }
                    delegate: ItemDelegate {
                        width: ascCombo.width
                        height: 24
                        contentItem: Text { font.family: Theme.sans;
                            text: modelData
                            color: ascCombo.highlightedIndex === index ? Theme.info : Theme.text2
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: 8
                        }
                        background: Rectangle {
                            color: ascCombo.highlightedIndex === index ? Theme.line : "transparent"
                        }
                    }
                }

                Rectangle {
                    width: 28; height: 22; radius: 6
                    color: Theme.bg2; border.color: Theme.line2; border.width: 1
                    Text { font.family: Theme.sans; anchors.centerIn: parent; text: "Fit"; color: Theme.info; font.pixelSize: 9 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.scale = 0.05; root._centreTree(); canvas.requestPaint() } }
                }

                Text { font.family: Theme.sans;
                    text: "✕"
                    color: Theme.accentDim; font.pixelSize: 14
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: State.setPassiveStandaloneOpen(false)
                    }
                }
            }
        }

        // ── Tree viewport ─────────────────────────────────────
        Item {
            id: viewport
            anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom }
            clip: true

            // Connections layer (dim grey, on Canvas for batching)
            Canvas {
                id: canvas
                anchors.fill: parent
                renderStrategy: Canvas.Cooperative
                renderTarget:   Canvas.Image
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (!root.treeData || !root.treeData.nodes) return
                    var positions = nodesView.positionsById
                    if (!positions) return
                    var s = root.scale, ox = root.panX, oy = root.panY
                    var nodes = root.treeData.nodes
                    var drawn = {}
                    // Brighter steely-blue lines so the tree structure pops
                    ctx.lineWidth   = Math.max(0.5, 6 * s)
                    ctx.strokeStyle = Theme.text3
                    ctx.beginPath()
                    for (var nid in nodes) {
                        var n  = nodes[nid]
                        var pa = positions[nid]
                        if (!pa || (n.ascendancyName && n.ascendancyName !== "")) continue
                        var conns = n.connections || []
                        for (var c = 0; c < conns.length; c++) {
                            var oid = String(conns[c].id)
                            var pb  = positions[oid]
                            if (!pb) continue
                            var nOther = nodes[oid]
                            if (nOther && nOther.ascendancyName) continue
                            var key = parseInt(nid) < parseInt(oid) ? nid+"_"+oid : oid+"_"+nid
                            if (drawn[key]) continue
                            drawn[key] = true
                            if (n.hideConnection || (nOther && nOther.hideConnection)) continue
                            SpriteAtlas.edge(ctx, pa, pb, s, ox, oy)
                        }
                    }
                    ctx.stroke()
                }
            }

            // Icons layer (Repeater of Images)
            Item {
                id: nodesView
                anchors.fill: parent

                // Pre-compute node positions: { id: {x, y, icon, kind} }
                property var positionsById: _computePositions()
                function recompute() {
                    positionsById = _computePositions()
                    posList = _buildPosList(false)
                    ascPosList = _buildPosList(true)
                    canvas.requestPaint()
                    ascCanvas.requestPaint()
                }
                function _computePositions() {
                    if (!root.treeData) return {}
                    // Prefer node.x/y from the official GGG export; fall back
                    // to PoB-style orbit math when constants are present.
                    var radii    = (root.treeData.constants && root.treeData.constants.orbitRadii)         || []
                    var perOrb   = (root.treeData.constants && root.treeData.constants.skillsPerOrbit)     || []
                    var angTable = (root.treeData.constants && root.treeData.constants.orbitAnglesByOrbit) || []
                    function angleFor(orbit, idx) {
                        var per = angTable[orbit]
                        if (per && per[idx] !== undefined) return per[idx] - Math.PI / 2
                        var slots = perOrb[orbit] || 1
                        return (idx / slots) * 2 * Math.PI - Math.PI / 2
                    }
                    var groups = root.treeData.groups
                    var nodes  = root.treeData.nodes
                    var selectedAsc = root.selectedAscendancy

                    var out = {}
                    var ascNatural = []
                    for (var nid in nodes) {
                        var n = nodes[nid]
                        var ascName = n.ascendancyName || ""
                        if (ascName !== "" && ascName !== selectedAsc) continue
                        if (n.group === undefined || n.group === null) continue
                        // Skip the synthetic "root" pseudo-node and anything
                        // else with no usable position. Without this, edges
                        // from null-position sources drew "fan" artifacts.
                        if (n.name === null || n.name === "") {
                            if (n.x === null || n.x === undefined ||
                                n.y === null || n.y === undefined) continue
                        }
                        // Skip nodes with no icon (stat-only +5 attribute
                        // stubs) — they render as empty frames otherwise.
                        if (!n.icon) continue
                        var rx, ry
                        if (n.x !== undefined && n.x !== null &&
                            n.y !== undefined && n.y !== null) {
                            rx = n.x; ry = n.y
                        } else {
                            var g = groups[String(n.group)]; if (!g) continue
                            var orbit = n.orbit || 0, idx = n.orbitIndex || 0
                            var r = radii[orbit] || 0
                            var a = angleFor(orbit, idx)
                            rx = g.x + r * Math.cos(a)
                            ry = g.y + r * Math.sin(a)
                        }
                        var kind = n.isKeystone ? "keystone" :
                                   n.isNotable  ? "notable"  :
                                   n.isJewelSocket ? "jewel" :
                                   n.isMastery ? "mastery" : "normal"
                        var gc = groups[String(n.group)]
                        var gx = gc ? gc.x : undefined, gy = gc ? gc.y : undefined
                        if (ascName === "") {
                            out[nid] = { x: rx, y: ry,
                                         icon: root._iconUrl(n.icon),
                                         iconPath: n.icon || "",
                                         kind: kind, asc: "",
                                         grp: n.group, orb: n.orbit || 0, gx: gx, gy: gy }
                        } else {
                            ascNatural.push({ nid: nid, rx: rx, ry: ry,
                                              icon: root._iconUrl(n.icon),
                                              iconPath: n.icon || "",
                                              kind: kind, asc: ascName,
                                              grp: n.group, orb: n.orbit || 0, gx: gx, gy: gy })
                        }
                    }

                    // ─── Pass 2: fit ascendancy cluster inside portrait
                    // Computes the natural bounding box of the selected
                    // ascendancy and scales it uniformly to a fixed target
                    // diameter (≈ 65% of the portrait), preserving the
                    // cluster's natural shape regardless of which class is
                    // selected (Invoker's tall layout, Pathfinder's square,
                    // etc. all end up similar visual size).
                    if (ascNatural.length > 0) {
                        var minX =  1e9, minY =  1e9, maxX = -1e9, maxY = -1e9
                        for (var i = 0; i < ascNatural.length; i++) {
                            var p = ascNatural[i]
                            if (p.rx < minX) minX = p.rx
                            if (p.rx > maxX) maxX = p.rx
                            if (p.ry < minY) minY = p.ry
                            if (p.ry > maxY) maxY = p.ry
                        }
                        var cx = (minX + maxX) / 2
                        var cy = (minY + maxY) / 2
                        var spanX = Math.max(1, maxX - minX)
                        var spanY = Math.max(1, maxY - minY)
                        // Cluster centred inside the 3000-unit portrait
                        // (~75% diameter) so the ascendancy nodes breathe.
                        var targetSide = 2200
                        var ascZoom = targetSide / Math.max(spanX, spanY)
                        var ascOffsetX = 0
                        var ascOffsetY = 0
                        for (var j = 0; j < ascNatural.length; j++) {
                            var ap = ascNatural[j]
                            out[ap.nid] = {
                                x:    (ap.rx - cx) * ascZoom + ascOffsetX,
                                y:    (ap.ry - cy) * ascZoom + ascOffsetY,
                                icon: ap.icon,
                                iconPath: ap.iconPath,
                                kind: ap.kind,
                                asc:  ap.asc,
                                grp:  ap.grp, orb: ap.orb,
                                gx:   ap.gx === undefined ? undefined : (ap.gx - cx) * ascZoom + ascOffsetX,
                                gy:   ap.gy === undefined ? undefined : (ap.gy - cy) * ascZoom + ascOffsetY
                            }
                        }
                    }
                    return out
                }

                // When tree data loads, recompute everything
                Connections {
                    target: root
                    function onTreeDataChanged() { nodesView.recompute() }
                }

                // Two separate lists: main tree (renders BEHIND the portrait)
                // and ascendancy (renders ON TOP of the portrait). This
                // matches Mobalytics' layered presentation.
                property var posList:    _buildPosList(false)
                property var ascPosList: _buildPosList(true)
                function _buildPosList(wantAsc) {
                    var arr = []
                    if (!positionsById) return arr
                    for (var k in positionsById) {
                        var p = positionsById[k]
                        var isAsc = !!(p.asc && p.asc !== "")
                        if (isAsc !== wantAsc) continue
                        arr.push({ id: k, x: p.x, y: p.y, icon: p.icon,
                                    iconPath: p.iconPath || "",
                                    kind: p.kind, asc: p.asc || "" })
                    }
                    return arr
                }

                Repeater {
                    model: nodesView.posList
                    Item {
                        property real baseSize: modelData.kind === "keystone" ? 200
                                              : modelData.kind === "notable"  ? 160
                                              : modelData.kind === "jewel"    ? 130
                                              : modelData.kind === "mastery"  ? 110
                                              : 80
                        property real renderSize: Math.max(6, baseSize * root.scale)
                        width:  renderSize
                        height: renderSize
                        x: modelData.x * root.scale + root.panX - width / 2
                        y: modelData.y * root.scale + root.panY - height / 2
                        visible: renderSize > 3
                                 && (x + width)  > -10 && x < viewport.width  + 10
                                 && (y + height) > -10 && y < viewport.height + 10

                        Image {
                            anchors.fill: parent
                            anchors.margins: parent.renderSize * 0.16
                            property var atlasRect: {
                                if (!root.skillsAtlasData || !modelData.iconPath) return null
                                return SpriteAtlas.iconRect(root.skillsAtlasData,
                                                            modelData.kind, modelData.iconPath, true)
                            }
                            source: atlasRect ? root.skillsAtlasUrl : modelData.icon
                            sourceClipRect: atlasRect
                                            ? Qt.rect(atlasRect.x, atlasRect.y, atlasRect.w, atlasRect.h)
                                            : undefined
                            asynchronous: true
                            cache: true
                            fillMode: Image.PreserveAspectFit
                        }
                        Image {
                            anchors.fill: parent
                            property var atlasRect: {
                                if (!root.frameAtlasData) return null
                                return SpriteAtlas.rect(root.frameAtlasData,
                                                        modelData.kind, "unallocated")
                            }
                            visible: !!atlasRect && !!root.frameAtlasUrl
                            source: visible ? root.frameAtlasUrl : ""
                            sourceClipRect: atlasRect
                                            ? Qt.rect(atlasRect.x, atlasRect.y, atlasRect.w, atlasRect.h)
                                            : undefined
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            cache: true
                        }
                    }
                }
            }

            // Main-circle backdrop at world origin
            Image {
                property var atlasRect: {
                    if (!root.bgAtlasData || !root.bgAtlasData.frames) return null
                    var f = root.bgAtlasData.frames["startNode:MainCircle"]
                    return f && f.frame ? f.frame : null
                }
                visible: !!atlasRect && !!root.bgAtlasUrl
                source: visible ? root.bgAtlasUrl : ""
                sourceClipRect: atlasRect
                                ? Qt.rect(atlasRect.x, atlasRect.y, atlasRect.w, atlasRect.h)
                                : undefined
                property real worldSize: 3000
                width:  worldSize * root.scale
                height: worldSize * root.scale
                x: root.panX - width  / 2
                y: root.panY - height / 2
                smooth: true
                cache: true
                opacity: 0.5
                z: 0
            }

            // ── Class portrait at tree origin ─────────────────
            // Sits ON TOP of the main passive tree (z=1, above nodes
            // layer at z=0) so the dense class-start nodes underneath
            // get visually hidden behind the artwork — matching how
            // Mobalytics frames the centre of the tree.
            Item {
                id: portrait
                visible: !!root.selectedClass && !!root.selectedAscendancy && portraitImg.status === Image.Ready
                x: root.panX - width  / 2
                y: root.panY - height / 2
                // Portrait scales linearly with the world (4800 tree-units
                // wide) so it stays locked to the same area as the
                // ascendancy cluster on top — no clamping, since clamping
                // would desynchronise the two when the user zooms.
                // Smaller portrait that hugs the class-start ring without
                // hiding the outer passive nodes
                width:  3000 * root.scale
                height: width
                z: 1

                Image {
                    id: portraitImg
                    anchors.fill: parent
                    source: root._portraitUrl(root.selectedClass, root.selectedAscendancy)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: portraitMask
                        maskThresholdMin: 0.5
                    }
                }
                Item {
                    id: portraitMask
                    anchors.fill: portrait
                    visible: false
                    layer.enabled: true
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "white"
                    }
                }
                Rectangle {
                    // Gold ring border
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.color: Theme.accentDim
                    border.width: Math.max(1, 3 * root.scale * 20)
                }
            }

            // ── Ascendancy connections (above portrait) ───────
            // Mirror the structure of the main connections canvas, but
            // only draw edges where both endpoints are ascendancy nodes.
            // Placed at z:2 so the lines sit on top of the portrait.
            Canvas {
                id: ascCanvas
                anchors.fill: parent
                renderStrategy: Canvas.Cooperative
                renderTarget:   Canvas.Image
                z: 2
                Connections {
                    target: nodesView
                    function onAscPosListChanged() { ascCanvas.requestPaint() }
                }
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (!root.treeData) return
                    var positions = nodesView.positionsById
                    if (!positions) return
                    var s = root.scale, ox = root.panX, oy = root.panY
                    var nodes = root.treeData.nodes
                    var drawn = {}
                    ctx.lineWidth   = Math.max(0.7, 7 * s)
                    ctx.strokeStyle = Theme.text2
                    ctx.beginPath()
                    for (var nid in nodes) {
                        var n = nodes[nid]
                        if (!n.ascendancyName || n.ascendancyName === "") continue
                        if (n.ascendancyName !== root.selectedAscendancy) continue
                        var pa = positions[nid]; if (!pa) continue
                        var conns = n.connections || []
                        for (var c = 0; c < conns.length; c++) {
                            var oid = String(conns[c].id)
                            var pb  = positions[oid]; if (!pb) continue
                            var nOther = nodes[oid]
                            if (!nOther || nOther.ascendancyName !== root.selectedAscendancy) continue
                            var key = parseInt(nid) < parseInt(oid) ? nid+"_"+oid : oid+"_"+nid
                            if (drawn[key]) continue
                            drawn[key] = true
                            if (n.hideConnection || (nOther && nOther.hideConnection)) continue
                            SpriteAtlas.edge(ctx, pa, pb, s, ox, oy)
                        }
                    }
                    ctx.stroke()
                }
            }

            // ── Ascendancy nodes (on top of portrait) ─────────
            // Larger frames around each node give the Mobalytics-style
            // polished look (rather than just floating icons). Notables
            // get a gold ring, keystones an outer halo, normals a thin
            // steel ring.
            Item {
                id: ascLayer
                anchors.fill: parent
                z: 3
                Repeater {
                    model: nodesView.ascPosList
                    Item {
                        // Ascendancy nodes sit ~150 units apart once the
                        // cluster is fitted into the portrait (Invoker,
                        // Amazon…): bigger icons overlapped each other.
                        property real baseSize: modelData.kind === "keystone" ? 150
                                              : modelData.kind === "notable"  ? 125
                                              : modelData.kind === "jewel"    ? 110
                                              : 85
                        property real renderSize: Math.max(12, baseSize * root.scale)
                        width:  renderSize
                        height: renderSize
                        x: modelData.x * root.scale + root.panX - width / 2
                        y: modelData.y * root.scale + root.panY - height / 2
                        visible: renderSize > 5
                                 && (x + width)  > -10 && x < ascLayer.width  + 10
                                 && (y + height) > -10 && y < ascLayer.height + 10

                        // Icon, drawn underneath the frame sprite
                        Image {
                            anchors.fill: parent
                            anchors.margins: parent.renderSize * 0.18
                            property var atlasRect: {
                                if (!root.skillsAtlasData || !modelData.iconPath) return null
                                return SpriteAtlas.iconRect(root.skillsAtlasData,
                                                            modelData.kind, modelData.iconPath, true)
                            }
                            source: atlasRect ? root.skillsAtlasUrl : modelData.icon
                            sourceClipRect: atlasRect
                                            ? Qt.rect(atlasRect.x, atlasRect.y, atlasRect.w, atlasRect.h)
                                            : Qt.rect(0, 0, 0, 0)
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: true
                            smooth: true
                        }
                        // Real GGG ascendancy frame
                        Image {
                            anchors.fill: parent
                            property var atlasRect: {
                                if (!root.frameAtlasData) return null
                                var kind = (modelData.kind === "notable" || modelData.kind === "keystone")
                                           ? "ascendancyNotable" : "ascendancyNormal"
                                return SpriteAtlas.rect(root.frameAtlasData, kind, "unallocated")
                            }
                            visible: !!atlasRect && !!root.frameAtlasUrl
                            source: visible ? root.frameAtlasUrl : ""
                            sourceClipRect: atlasRect
                                            ? Qt.rect(atlasRect.x, atlasRect.y, atlasRect.w, atlasRect.h)
                                            : undefined
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            cache: true
                        }
                    }
                }
            }

            // ── Pan + zoom + hover ────────────────────────────
            MouseArea {
                id: viewMouse
                anchors.fill: parent
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                acceptedButtons: Qt.LeftButton
                hoverEnabled: true
                property real lastX: 0
                property real lastY: 0
                onPressed:         { lastX = mouseX; lastY = mouseY }
                onPositionChanged: {
                    if (pressed) {
                        root.panX += (mouseX - lastX)
                        root.panY += (mouseY - lastY)
                        lastX = mouseX; lastY = mouseY
                        canvas.requestPaint()
                        ascCanvas.requestPaint()
                        root._hoverId = ""
                    } else {
                        root._updateHover(mouseX, mouseY)
                    }
                }
                onExited: root._hoverId = ""
                onWheel: function(wheel) {
                    var factor = wheel.angleDelta.y > 0 ? 1.15 : 1 / 1.15
                    var newScale = Math.max(root.minScale, Math.min(root.maxScale, root.scale * factor))
                    var tx = (wheel.x - root.panX) / root.scale
                    var ty = (wheel.y - root.panY) / root.scale
                    root.scale = newScale
                    root.panX = wheel.x - tx * newScale
                    root.panY = wheel.y - ty * newScale
                    canvas.requestPaint()
                    ascCanvas.requestPaint()
                    root._updateHover(wheel.x, wheel.y)
                }
            }

            // ── Hover tooltip ──────────────────────────────────
            Rectangle {
                id: tip
                visible: root._hoverId !== "" && !!root.treeData
                readonly property var n: visible && root.treeData && root.treeData.nodes
                                         ? root.treeData.nodes[root._hoverId] : null
                z: 10
                color: Theme.bg0
                border.color: Theme.text3; border.width: 1; radius: 6
                property real targetX: root._hoverScreenX + 14
                property real targetY: root._hoverScreenY - implicitHeight - 8
                x: Math.max(4, Math.min(viewport.width  - implicitWidth  - 4, targetX))
                y: Math.max(4, Math.min(viewport.height - implicitHeight - 4, targetY < 4 ? root._hoverScreenY + 14 : targetY))
                implicitWidth:  tipCol.implicitWidth  + 16
                implicitHeight: tipCol.implicitHeight + 12

                RowLayout {
                    id: tipCol
                    x: 8; y: 6
                    spacing: 8

                    Image {
                        visible: tip.n && tip.n.icon
                        source: tip.n ? root._iconUrl(tip.n.icon) : ""
                        sourceSize.width: 48; sourceSize.height: 48
                        width: 48; height: 48
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        cache: true
                        Layout.alignment: Qt.AlignTop
                    }

                    ColumnLayout {
                        spacing: 2
                        Text { font.family: Theme.sans;
                            visible: tip.n
                            text: tip.n ? (tip.n.name || "") : ""
                            color: tip.n && tip.n.isKeystone ? Theme.warn :
                                   tip.n && tip.n.isNotable  ? Theme.accent :
                                   tip.n && tip.n.isJewelSocket ? Theme.info :
                                   tip.n && tip.n.isMastery ? Theme.warn : Theme.text2
                            font.pixelSize: 12; font.bold: true
                        }
                        Repeater {
                            model: tip.n && tip.n.stats ? tip.n.stats : []
                            Text { font.family: Theme.sans;
                                text: SpriteAtlas.statText(modelData)
                                color: Theme.text2; font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                Layout.maximumWidth: 320
                            }
                        }
                        Text { font.family: Theme.sans;
                            visible: tip.n && (tip.n.isKeystone || tip.n.isNotable || tip.n.isJewelSocket || tip.n.isMastery)
                            text: tip.n && tip.n.isKeystone ? "Keystone" :
                                  tip.n && tip.n.isNotable  ? "Notable"  :
                                  tip.n && tip.n.isJewelSocket ? "Jewel Socket" :
                                  tip.n && tip.n.isMastery  ? "Mastery"  : ""
                            color: Theme.text3; font.pixelSize: 9; font.italic: true
                        }
                    }
                }
            }

            // Loading state
            Text { font.family: Theme.sans;
                visible: !root.treeData
                anchors.centerIn: parent
                text: "Cargando árbol…"
                color: Theme.text3; font.pixelSize: 12
            }
        }
    }
}
