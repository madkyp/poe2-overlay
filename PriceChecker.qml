import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "js/ItemParser.js" as ItemParser
import "js/TradeApi.js" as TradeApi
import "js/StatIds.js" as StatIds
import "js/State.js" as State
import "js/MapMods.js" as MapMods
import "js/Theme.js" as Theme
import "js/PoeNinja2.js" as PoeNinja2

PanelWindow {
    id: root

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.margins.top: 10
    WlrLayershell.margins.right: 10

    anchors.top: true
    anchors.right: true

    color: "transparent"
    implicitWidth:  showing ? 330 : 1
    implicitHeight: showing ? panel.implicitHeight + 20 : 1

    property bool   showing:       false
    property var    currentItem:   null
    property var    priceResult:   null
    property bool   loading:       false
    property string errorMsg:      ""
    property bool   statsReady:    false
    property string lastClipboard: ""
    property var    mapWarning:    null  // { summary, alerts: [...] }
    property int    waitSecs:      0     // espera por límite de trade
    property double ratesAt:       0     // cuándo se bajaron las tasas

    // ── Tasas de cambio (poe.ninja) para pasar todo a exalted/divine ─
    // Se bajan solas si la ventana de economía aún no lo ha hecho, y se
    // refrescan cada 30 min o al cambiar de liga.
    function ensureRates(force) {
        var fresh = Date.now() - root.ratesAt < 30 * 60 * 1000
        if (!force && fresh && State.getRateById("divine")) return
        root.ratesAt = Date.now()
        PoeNinja2.fetchAll(State.getLeague(), "Currency", function(err, entries) {
            if (!err && entries && entries.length > 0) State.setEntries(entries, "")
            else { root.ratesAt = 0; console.log("[PriceCheck] tasas no disponibles:", err) }
        })
    }

    // v en exalted → "12 ex" o "1.35 div"
    function fmtEx(v) { return State.formatEx(v) }

    // Precio resumen de los anuncios: { min, median, count } en exalted
    function summarize(listings) {
        var vals = []
        for (var i = 0; i < listings.length; i++) {
            var v = State.toExalted(listings[i].amount, listings[i].currency)
            if (v !== null && v > 0) vals.push(v)
        }
        if (vals.length === 0) return null
        vals.sort(function(a, b) { return a - b })
        var m = Math.floor(vals.length / 2)
        var median = vals.length % 2 ? vals[m] : (vals[m - 1] + vals[m]) / 2
        return { min: vals[0], median: median, count: vals.length }
    }

    // ── Historial (se guarda en .price-history.json) ─────────────
    FileView {
        id: historyFile
        path: Quickshell.shellDir + "/.price-history.json"
        printErrors: false
        onLoaded: {
            try { State.setHistory(JSON.parse(text())) }
            catch (e) { console.log("[PriceCheck] historial ilegible:", e) }
        }
    }

    function recordHistory(value, detail) {
        var it = root.currentItem || {}
        State.addHistory({
            ts: Date.now(),
            name: ItemParser.getDisplayName(it) || it.name || "?",
            rarity: it.rarity || "",
            value: value,
            detail: detail || "",
            tradeUrl: root.priceResult ? (root.priceResult.tradeUrl || "") : "",
            league: State.getLeague()
        })
    }

    // Cuenta atrás visible mientras trade nos hace esperar
    Timer {
        interval: 1000; repeat: true
        running: root.waitSecs > 0
        onTriggered: if (root.waitSecs > 0) root.waitSecs--
    }

    // ── Stash Pricer: watch clipboard every 1.5s ─────────────────
    Timer {
        id: clipWatcher
        interval: 1500; running: true; repeat: true
        onTriggered: { if (!clipReadProc.running) clipReadProc.running = true }
    }

    Process {
        id: clipReadProc
        command: ["bash", "-c", "wl-paste --no-newline 2>/dev/null || xclip -selection clipboard -o 2>/dev/null"]
        stdout: StdioCollector { id: clipReadOut }
        onRunningChanged: {
            if (!running) {
                var text = clipReadOut.text
                if (text === root.lastClipboard) return
                root.lastClipboard = text
                var trimmed = text.trim()
                if (!trimmed || !ItemParser.isPoeItem(trimmed)) return
                var item = ItemParser.parse(trimmed)
                if (!item) return
                root.currentItem = item
                root.startSearch(item)
            }
        }
    }

    Component.onCompleted: {
        TradeApi.setTimerHost(root)
        TradeApi.setWaitListener(function(secs) { root.waitSecs = secs })
        State.addLeagueListener(function() { root.ensureRates(true) })
        State.addHistoryListener(function(arr, changed) {
            if (changed) historyFile.setText(JSON.stringify(arr))
        })
        root.ensureRates(false)
        StatIds.fetchStats(function(err, _) {
            root.statsReady = (err === null || err === undefined || err === "")
        })
    }

    // ── Ctrl+D global shortcut ────────────────────────────────────
    // Hyprland config needs: bind = CTRL, D, global, poe2-foundry:pricecheck
    // Requires: xdotool (sudo pacman -S xdotool)
    GlobalShortcut {
        appid: "poe2-foundry"
        name: "pricecheck"
        description: "PoE2 item price check"
        triggerDescription: "Ctrl+D"

        onPressed: {
            // Solo con el juego abierto (lo detecta shell.qml).
            if (!State.isGameRunning()) return
            if (!pasteProc.running) pasteProc.running = true
        }
    }

    // ── Inject Ctrl+C into the focused window (PoE2/XWayland), wait for
    //   clipboard sync, then read. xdotool sends to the active X11 window.
    Process {
        id: pasteProc
        command: ["bash", "-c",
            "xdotool key --clearmodifiers ctrl+c; sleep 0.3; " +
            "xclip -selection clipboard -o 2>/dev/null || wl-paste --no-newline 2>/dev/null"]
        stdout: StdioCollector { id: pasteOut }

        onRunningChanged: {
            if (!running) {
                Qt.callLater(function() {
                    var text = pasteOut.text.trim()

                    if (!text || !ItemParser.isPoeItem(text)) {
                        root.currentItem = null
                        root.priceResult = null
                        root.loading = false
                        root.errorMsg = "No hay ningún objeto de PoE2 en el portapapeles"
                        root.showing = true
                        root.armClose()
                        return
                    }

                    var item = ItemParser.parse(text)
                    if (!item) {
                        root.currentItem = null
                        root.priceResult = null
                        root.loading = false
                        root.errorMsg = "No se pudo leer el objeto"
                        root.showing = true
                        root.armClose()
                        return
                    }

                    root.currentItem = item
                    root.startSearch(item)
                })
            }
        }
    }

    // ── Cierre automático ────────────────────────────────────────
    // Cuenta atrás de 8 s desde que llega el resultado (no mientras busca).
    // Con el ratón encima se pausa y al salir sigue donde iba; la barrita
    // de abajo muestra el tiempo que queda.
    property int  autoCloseMs: 8000
    property real countdown:   0      // 1 → 0

    NumberAnimation {
        id: closeAnim
        target: root; property: "countdown"
        from: 1; to: 0
        duration: root.autoCloseMs
        onFinished: root.showing = false
    }

    function armClose() {
        closeAnim.stop()
        closeAnim.paused = false
        closeAnim.start()
        if (panelHover.hovered) closeAnim.paused = true
    }

    onLoadingChanged: if (!loading && showing) armClose()
    onShowingChanged: if (!showing) { closeAnim.stop(); countdown = 0 }

    // ── Price lookup ──────────────────────────────────────────────
    function startSearch(item) {
        root.loading = true
        root.priceResult = null
        root.errorMsg = ""
        root.mapWarning = null
        root.waitSecs = 0
        root.showing = true
        root.ensureRates(false)
        closeAnim.stop()
        root.countdown = 0

        var league = State.getLeague()

        // Waystone: skip trade lookup, run dangerous-mod analysis instead
        if (MapMods.isWaystone(item)) {
            root.loading = false
            root.mapWarning = MapMods.analyzeMods(item.mods || [])
            return
        }

        if (item.rarity === "Currency" || item.itemClass === "Stackable Currency" ||
            item.itemClass === "Moneda apilable") {
            var lookupName = ItemParser.toEnglishName(item.name)
            var found = State.getRate(lookupName)
            root.loading = false
            if (found) {
                var exVal = State.toExalted(1, found.id)
                root.priceResult = {
                    type: "currency",
                    name: item.name,
                    chaosValue: found.chaosValue,
                    exValue: exVal,
                    stack: item.stackSize || 0,
                    icon: found.icon || ""
                }
                if (exVal !== null) root.recordHistory(exVal, "poe.ninja")
            } else {
                root.errorMsg = "'" + item.name + "' no está en caché\n(abre antes la ventana de economía con Ctrl+P)"
            }
            return
        }

        // Ensure stat ID cache is loaded, then map mods and search
        var _item   = item
        var _league = league
        StatIds.fetchStats(function(err2, cache) {
            if (err2 || !cache || cache.length === 0) {
                console.log("[PriceCheck] ✗ StatIds.fetchStats failed:", err2,
                            "| cache size:", cache ? cache.length : 0)
                root.loading = false
                root.errorMsg = "No se pudo cargar el diccionario de stats del API: " +
                                (err2 || "respuesta vacía") + ". Reintenta en unos segundos."
                return
            }
            console.log("[PriceCheck] ✓ stats cache loaded:", cache.length, "entries")
            var statFilters = []
            if (_item.rarity !== "Unique") {
                var mods = _item.mods || []
                // Map mods to stat IDs, deduplicating by ID (keep highest min value).
                // This removes implicit/explicit duplicates (e.g. staff implicit
                // "60% increased Spell Damage" vs explicit "147%") so we don't
                // waste a filter slot or send conflicting values.
                var statMap = {}
                var unmapped = []
                console.log("[PriceCheck] item:", _item.name, "/", _item.baseType,
                            "| rarity:", _item.rarity, "| mods:", mods.length)
                for (var mi = 0; mi < mods.length; mi++) {
                    var mapped = StatIds.mapMod(mods[mi])
                    if (!mapped) {
                        console.log("[PriceCheck]   ✗ unmapped:", JSON.stringify(mods[mi]))
                        unmapped.push(mods[mi])
                        continue
                    }
                    console.log("[PriceCheck]   ✓", mods[mi], "→", mapped.id,
                                "min=" + (mapped.min !== undefined ? mapped.min : "-"))
                    var existing = statMap[mapped.id]
                    if (!existing || (mapped.min !== undefined && mapped.min > (existing.min || 0))) {
                        statMap[mapped.id] = { id: mapped.id, min: mapped.min, origText: mods[mi] }
                    }
                }
                _item._unmapped = unmapped
                // Sort by weight descending so fallback drops least-important mods first
                var weightedPairs = []
                for (var sid2 in statMap) {
                    var m = statMap[sid2]
                    var sf = { id: m.id }
                    if (m.min !== undefined) sf.value = { min: m.min }
                    weightedPairs.push({ sf: sf, w: TradeApi.getModWeight(m.origText || "") })
                }
                weightedPairs.sort(function(a, b) { return b.w - a.w })
                for (var wi = 0; wi < weightedPairs.length; wi++)
                    statFilters.push(weightedPairs[wi].sf)
            }

            TradeApi.searchItem(_item, statFilters, _league, "", function(err, data) {
                root.loading = false
                root.waitSecs = 0
                if (err) { root.errorMsg = err; return }
                var sid = data.searchId || ""
                var lg  = data.league  || _league
                root.priceResult = {
                    type: _item.rarity === "Unique" ? "unique" : "rare",
                    name: ItemParser.getDisplayName(_item),
                    listings: data.listings || [],
                    total: data.total || 0,
                    modsUsed: data.modsUsed || 0,
                    modsTotal: (_item.mods || []).length,
                    unmapped: _item._unmapped || [],
                    confidence: TradeApi.getConfidence(data.modsUsed || 0, data.total || 0),
                    tradeUrl: sid ? "https://www.pathofexile.com/trade2/search/poe2/" + encodeURIComponent(lg) + "/" + sid : "",
                    summary: root.summarize(data.listings || [])
                }
                var sm = root.priceResult.summary
                root.recordHistory(sm ? sm.median : null,
                                   sm ? ("mín " + root.fmtEx(sm.min) + " · " + (data.total || 0) + " anuncios")
                                      : ((data.total || 0) === 0 ? "sin anuncios" : "sin tasas"))
            })
        })
    }

    function rarityColor(rarity) {
        switch (rarity) {
            case "Rare":     return "#ffff77"
            case "Unique":   return "#af6025"
            case "Magic":    return "#8888ff"
            case "Currency": return Theme.text2
            default:         return Theme.text
        }
    }

    // ── Result panel ──────────────────────────────────────────────
    Rectangle {
        id: panel
        anchors { fill: parent; margins: 10 }
        visible: root.showing
        color: Theme.bg2
        border.color: Theme.accentDim
        border.width: 1
        radius: 8
        implicitHeight: col.implicitHeight + 20

        HoverHandler {
            id: panelHover
            onHoveredChanged: if (closeAnim.running) closeAnim.paused = hovered
        }

        // Barra de cuenta atrás del cierre automático
        Rectangle {
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 8; bottomMargin: 3 }
            height: 2; radius: 1
            width: (parent.width - 16) * root.countdown
            color: panelHover.hovered ? Theme.text4 : Theme.accentDim
            visible: root.countdown > 0
        }

        ColumnLayout {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
            spacing: 6

            // Header
            RowLayout {
                Layout.fillWidth: true

                Text { font.family: Theme.sans;
                    Layout.fillWidth: true
                    text: {
                        if (!root.currentItem) return "Precio"
                        var it = root.currentItem
                        if (it.rarity === "Rare") return it.name + "  ·  " + it.baseType
                        return it.name
                    }
                    color: root.currentItem ? root.rarityColor(root.currentItem.rarity) : Theme.text2
                    font.pixelSize: 13
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text { font.family: Theme.sans;
                    visible: !!root.currentItem
                    text: root.currentItem ? root.currentItem.rarity : ""
                    color: Theme.text4
                    font.pixelSize: 10
                }

                // Green dot = mod stat IDs loaded, red = still loading
                Rectangle {
                    width: 6; height: 6; radius: 6
                    color: root.statsReady ? Theme.pos : Theme.negLine
                }

                Text { font.family: Theme.sans;
                    text: "  ✕"
                    color: Theme.text3
                    font.pixelSize: 12
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showing = false }
                }
            }

            // Loading
            Text { font.family: Theme.sans;
                visible: root.loading
                text: root.waitSecs > 0
                      ? "La web de trade pide esperar: reintento en " + root.waitSecs + " s…"
                      : "Buscando precio…"
                color: Theme.text3
                font.pixelSize: 11
            }

            // Error
            Text { font.family: Theme.sans;
                visible: !root.loading && root.errorMsg !== ""
                text: root.errorMsg
                color: Theme.neg
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            // ── Waystone danger analysis ─────────────────────────
            ColumnLayout {
                visible: !root.loading && !!root.mapWarning
                Layout.fillWidth: true
                spacing: 4

                Rectangle {
                    Layout.fillWidth: true
                    height: 22; radius: 6
                    color: {
                        if (!root.mapWarning) return Theme.line
                        var s = root.mapWarning.summary
                        if (s === "deadly") return Theme.negBg
                        if (s === "danger") return "#3a2a0f"
                        if (s === "warn")   return Theme.bg2
                        return Theme.posBg
                    }
                    border.color: {
                        if (!root.mapWarning) return Theme.line2
                        var s = root.mapWarning.summary
                        if (s === "deadly") return Theme.negLine
                        if (s === "danger") return "#7a5020"
                        if (s === "warn")   return "#7a7a20"
                        return Theme.posLine
                    }
                    border.width: 1
                    Text { font.family: Theme.sans;
                        anchors.centerIn: parent
                        text: {
                            if (!root.mapWarning) return ""
                            var s = root.mapWarning.summary
                            if (s === "deadly") return "☠  WAYSTONE LETAL"
                            if (s === "danger") return "⚠  WAYSTONE PELIGROSO"
                            if (s === "warn")   return "⚠  Mods a vigilar"
                            return "✓  Waystone seguro"
                        }
                        color: {
                            if (!root.mapWarning) return Theme.text
                            var s = root.mapWarning.summary
                            if (s === "deadly") return Theme.neg
                            if (s === "danger") return "#ffaa50"
                            if (s === "warn")   return "#dddd60"
                            return Theme.accent
                        }
                        font.pixelSize: 11; font.bold: true
                    }
                }

                Repeater {
                    model: root.mapWarning ? root.mapWarning.alerts : []
                    RowLayout {
                        spacing: 6
                        Layout.fillWidth: true

                        Rectangle {
                            width: 4
                            Layout.preferredHeight: alertBody.implicitHeight + 4
                            radius: 2
                            color: modelData.sev === "deadly" ? Theme.neg :
                                   modelData.sev === "danger" ? "#d28030" : "#c0c060"
                        }

                        ColumnLayout {
                            id: alertBody
                            Layout.fillWidth: true
                            spacing: 1

                            Text { font.family: Theme.sans;
                                text: modelData.label
                                color: modelData.sev === "deadly" ? Theme.neg :
                                       modelData.sev === "danger" ? "#ffb060" : "#dddd80"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            Text { font.family: Theme.sans;
                                text: modelData.why
                                color: Theme.text2
                                font.pixelSize: 9
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                Text { font.family: Theme.sans;
                    visible: root.mapWarning && root.mapWarning.alerts.length === 0
                    text: "Ningún mod peligroso detectado."
                    color: Theme.text3
                    font.pixelSize: 10
                    Layout.fillWidth: true
                }
            }

            // Currency result
            RowLayout {
                visible: !root.loading && !!root.priceResult && root.priceResult.type === "currency"
                spacing: 8

                Image {
                    visible: !!root.priceResult && root.priceResult.icon !== ""
                    source: root.priceResult ? root.priceResult.icon : ""
                    width: 32; height: 32
                    sourceSize.width: 32; sourceSize.height: 32
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                ColumnLayout {
                    spacing: 2
                    Text { font.family: Theme.serif;
                        text: {
                            var pr = root.priceResult
                            if (!pr) return ""
                            if (pr.exValue === null || pr.exValue === undefined)
                                return root.fmtChaos(pr.chaosValue) + "  chaos"
                            return root.fmtEx(pr.exValue)
                        }
                        color: Theme.accent
                        font.pixelSize: 18
                        font.bold: true
                    }
                    Text { font.family: Theme.sans;
                        text: {
                            var pr = root.priceResult
                            var st = pr && pr.stack > 1 && pr.exValue
                                     ? "x" + pr.stack + " = " + root.fmtEx(pr.exValue * pr.stack) + "  ·  " : ""
                            return st + "precio de poe.ninja  ·  " + State.getLeague()
                        }
                        color: Theme.line2
                        font.pixelSize: 9
                    }
                }
            }

            // Trade listings
            ColumnLayout {
                visible: !root.loading && !!root.priceResult && root.priceResult.type !== "currency"
                spacing: 3
                Layout.fillWidth: true

                // Precio resumen
                RowLayout {
                    visible: !!root.priceResult && !!root.priceResult.summary
                    spacing: 8
                    Text { font.family: Theme.serif
                        text: root.priceResult && root.priceResult.summary
                              ? "≈ " + root.fmtEx(root.priceResult.summary.median) : ""
                        color: Theme.accent
                        font.pixelSize: 20
                        font.bold: true
                    }
                    Text { font.family: Theme.sans
                        Layout.alignment: Qt.AlignBottom
                        bottomPadding: 3
                        text: root.priceResult && root.priceResult.summary
                              ? "mediana · mín " + root.fmtEx(root.priceResult.summary.min) : ""
                        color: Theme.text3
                        font.pixelSize: 10
                    }
                }

                RowLayout {
                    spacing: 6
                    Text { font.family: Theme.sans;
                        visible: !!root.priceResult && root.priceResult.type !== "unique"
                        text: {
                            if (!root.priceResult) return ""
                            var c = root.priceResult.confidence
                            if (c === "high")    return "[ confianza alta ]"
                            if (c === "medium")  return "[ confianza media ]"
                            if (c === "low")     return "[ confianza baja ]"
                            return "[ pocos datos ]"
                        }
                        color: {
                            if (!root.priceResult) return Theme.text4
                            var c = root.priceResult.confidence
                            if (c === "high")   return Theme.pos
                            if (c === "medium") return "#7a7a3a"
                            return Theme.negLine
                        }
                        font.pixelSize: 10
                    }
                    Text { font.family: Theme.sans;
                        visible: !!root.priceResult
                        text: root.priceResult ? root.priceResult.total + " anuncios" : ""
                        color: Theme.line2
                        font.pixelSize: 10
                    }
                    Text { font.family: Theme.sans;
                        visible: !!root.priceResult && root.priceResult.type !== "unique"
                                 && root.priceResult.modsTotal !== undefined
                        text: root.priceResult
                              ? (root.priceResult.modsUsed + "/" + root.priceResult.modsTotal + " mods")
                              : ""
                        color: root.priceResult && root.priceResult.modsUsed < root.priceResult.modsTotal
                               ? "#a06030" : Theme.line2
                        font.pixelSize: 10
                    }
                }

                // Show which mods couldn't be mapped to a trade stat id, so
                // the user can see what's getting dropped from the search.
                ColumnLayout {
                    visible: !!root.priceResult && root.priceResult.unmapped
                             && root.priceResult.unmapped.length > 0
                    Layout.fillWidth: true
                    spacing: 1
                    Text { font.family: Theme.sans;
                        text: "✗ no mapeados (no se buscan):"
                        color: "#a06030"; font.pixelSize: 9; font.italic: true
                    }
                    Repeater {
                        model: root.priceResult ? (root.priceResult.unmapped || []) : []
                        Text { font.family: Theme.sans;
                            text: "  • " + modelData
                            color: Theme.accentDim; font.pixelSize: 9
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }

                Text { font.family: Theme.sans;
                    visible: !!root.priceResult && root.priceResult.listings.length === 0
                    text: "Nadie lo vende ahora mismo"
                    color: Theme.text4
                    font.pixelSize: 11
                }

                Repeater {
                    model: root.priceResult ? root.priceResult.listings : []
                    RowLayout {
                        spacing: 10
                        Text { font.family: Theme.sans;
                            text: modelData.price
                            color: Theme.accent
                            font.pixelSize: 12
                            font.bold: true
                            Layout.minimumWidth: 90
                        }
                        Text { font.family: Theme.sans;
                            visible: text !== ""
                            text: {
                                if (modelData.currency === "exalted") return ""
                                var v = State.toExalted(modelData.amount, modelData.currency)
                                return v === null ? "" : "≈ " + root.fmtEx(v)
                            }
                            color: Theme.text3
                            font.pixelSize: 10
                        }
                        Text { font.family: Theme.sans;
                            text: modelData.account
                            color: Theme.text4
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                // Trade link
                Text { font.family: Theme.sans;
                    visible: !!root.priceResult && root.priceResult.tradeUrl !== ""
                    text: "→ ver en la web de trade"
                    color: Theme.info
                    font.pixelSize: 10
                    topPadding: 4
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { Qt.openUrlExternally(root.priceResult.tradeUrl); root.showing = false }
                    }
                }
            }
        }
    }

    function fmtChaos(v) {
        if (!v) return "0"
        if (v >= 1000) return (v / 1000).toFixed(1) + "k"
        if (v >= 100)  return v.toFixed(0)
        if (v >= 10)   return v.toFixed(1)
        if (v >= 1)    return v.toFixed(2)
        return v.toFixed(3)
    }
}
