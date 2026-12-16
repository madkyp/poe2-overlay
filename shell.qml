import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "js/State.js" as State

// The Foundry se queda en segundo plano (arranca con la sesión de Hyprland)
// esperando a Path of Exile 2. Con el juego abierto aparecen los widgets y
// funcionan los atajos: Ctrl+P abre/cierra la economía y Ctrl+D consulta el
// precio. Al cerrar el juego todo vuelve a esconderse.
ShellRoot {
    id: shell

    // ── Detección del juego ───────────────────────────────────────
    // Steam/Proton: clase "steam_app_2694490"; título "Path of Exile 2".
    function _isGame(t) {
        if (!t) return false
        if (/^Path of Exile 2\b/.test(t.title || "")) return true
        var ipc = t.lastIpcObject || {}
        var cls = String(ipc["class"] || ipc.initialClass || "")
        return cls.indexOf("2694490") !== -1 || /pathofexile/i.test(cls)
    }
    property bool gameRunning: {
        var list = Hyprland.toplevels.values
        for (var i = 0; i < list.length; i++) if (_isGame(list[i])) return true
        return false
    }
    // Ventana activa: Hyprland.activeToplevel queda vacío hasta el primer cambio
    // de foco, así que se lee de los eventos "activewindow" y, al arrancar,
    // de `hyprctl activewindow`.
    property string activeClass: ""
    property string activeTitle: ""
    property bool gameFocused: /^Path of Exile 2\b/.test(activeTitle) ||
        activeClass.indexOf("2694490") !== -1 || /pathofexile/i.test(activeClass)
    onGameFocusedChanged: { console.log("[shell] juego en primer plano:", gameFocused); State.setGameFocused(gameFocused) }

    Process {
        id: activeProc
        command: ["hyprctl", "activewindow", "-j"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var w = JSON.parse(text)
                    shell.activeClass = String(w["class"] || "")
                    shell.activeTitle = String(w.title || "")
                } catch (e) {}
            }
        }
    }

    onGameRunningChanged: {
        State.setGameRunning(gameRunning)
        // Al cerrar el juego se cierran también las ventanas abiertas.
        if (!gameRunning) {
            State.setEconomyOpen(false)
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            if (ev.name === "openwindow" || ev.name === "closewindow")
                Hyprland.refreshToplevels()
            else if (ev.name === "activewindow") {
                // data = "clase,título" (el título puede llevar comas)
                var d = String(ev.data || "")
                var i = d.indexOf(",")
                shell.activeClass = i === -1 ? d : d.substring(0, i)
                shell.activeTitle = i === -1 ? "" : d.substring(i + 1)
            }
        }
    }
    // Por si se pierde algún evento (p. ej. si la ventana cambia de título tarde).
    Timer {
        interval: 5000; running: true; repeat: true
        onTriggered: Hyprland.refreshToplevels()
    }

    // ── Ctrl+P: abrir/cerrar la economía (solo con el juego abierto) ──
    // Hyprland: hl.bind("CTRL + P", hl.dsp.global("poe2-foundry:toggle"))
    GlobalShortcut {
        appid: "poe2-foundry"
        name: "toggle"
        description: "Abrir/cerrar la ventana de economía"
        onPressed: {
            if (!shell.gameRunning) return
            State.setEconomyOpen(!State.isEconomyOpen())
        }
    }

    // Ventanas: siempre cargadas (tienen atajos globales) pero ocultas hasta usarse.
    PriceChecker {}
    EconomyWindow {}
    QuickSearchPopup {}

    // Widgets en pantalla: solo mientras el juego está abierto.
    LazyLoader { active: shell.gameRunning; BuildNotes {} }
    LazyLoader { active: shell.gameRunning; StopwatchWidget {} }
    LazyLoader { active: shell.gameRunning; MapEventNotifier {} }
}
