import Quickshell
import Quickshell.Hyprland
import QtQuick
import "js/State.js" as State

// The Foundry se queda en segundo plano (arranca con la sesión de Hyprland)
// esperando a Path of Exile 2. Al abrirse el juego aparecen los widgets y la
// ventana de economía; al cerrarlo todo vuelve a esconderse.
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
    onGameRunningChanged: {
        // Abre la economía al arrancar el juego y cierra todo al salir.
        State.setEconomyOpen(gameRunning)
        if (!gameRunning) {
            State.setBuildsOpen(false)
            State.setPassiveStandaloneOpen(false)
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            if (ev.name === "openwindow" || ev.name === "closewindow")
                Hyprland.refreshToplevels()
        }
    }
    // Por si se pierde algún evento (p. ej. si la ventana cambia de título tarde).
    Timer {
        interval: 5000; running: true; repeat: true
        onTriggered: Hyprland.refreshToplevels()
    }

    // ── Ctrl+P: abrir/cerrar la economía ──────────────────────────
    // Hyprland: hl.bind("CTRL + P", hl.dsp.global("poe2-foundry:toggle"))
    GlobalShortcut {
        appid: "poe2-foundry"
        name: "toggle"
        description: "Abrir/cerrar la ventana de economía"
        onPressed: State.setEconomyOpen(!State.isEconomyOpen())
    }

    // Ventanas: siempre cargadas (tienen atajos globales) pero ocultas hasta usarse.
    PriceChecker {}
    EconomyWindow {}
    BuildsWindow {}
    PassiveTreeStandalone {}
    QuickSearchPopup {}

    // Widgets en pantalla: solo mientras el juego está abierto.
    LazyLoader { active: shell.gameRunning; CurrencyTracker {} }
    LazyLoader { active: shell.gameRunning; BuildNotes {} }
    LazyLoader { active: shell.gameRunning; StopwatchWidget {} }
    LazyLoader { active: shell.gameRunning; MapEventNotifier {} }
}
