.pragma library

// ── Economy panel open/close ─────────────────────────────────
var _economyOpen = false
var _openListeners = []

function setEconomyOpen(v) {
    _economyOpen = (v === true)
    for (var i = 0; i < _openListeners.length; i++) _openListeners[i](_economyOpen)
}
function isEconomyOpen() { return _economyOpen }
function addEconomyListener(fn) { _openListeners.push(fn) }

// ── Path of Exile 2 abierto (lo detecta shell.qml) ──────────
var _gameRunning = false
function setGameRunning(v) { _gameRunning = (v === true) }
function isGameRunning()   { return _gameRunning }

// ¿Es el juego la ventana activa? Las ventanas del overlay solo acaparan el
// teclado (Exclusive) encima del juego; con otro programa delante usan OnDemand.
var _gameFocused = false
var _gameFocusedListeners = []
function setGameFocused(v) {
    _gameFocused = (v === true)
    for (var i = 0; i < _gameFocusedListeners.length; i++) _gameFocusedListeners[i](_gameFocused)
}
function isGameFocused() { return _gameFocused }
function addGameFocusedListener(fn) { _gameFocusedListeners.push(fn) }

// ── Pestaña de la ventana de economía ───────────────────────
// Builds ("__builds__") y árbol ("__tree__") viven dentro de esa ventana.
var _tabListeners = []
function openEconomyTab(tab) {
    for (var i = 0; i < _tabListeners.length; i++) _tabListeners[i](tab)
    setEconomyOpen(true)
}
function addEconomyTabListener(fn) { _tabListeners.push(fn) }

// ── Currency rate cache ──────────────────────────────────────
// entries: Array of { id, name, icon, chaosValue }
var _entries = []
var _fetching = false
var _fetchErr = ""
var _rateListeners = []

function setEntries(entries, err) {
    _entries = entries || []
    _fetchErr = err || ""
    for (var i = 0; i < _rateListeners.length; i++) _rateListeners[i](_entries, _fetchErr)
}
function setFetching(v) { _fetching = v }
function getEntries() { return _entries }
function isFetching() { return _fetching }
function getError() { return _fetchErr }
function addRateListener(fn) { _rateListeners.push(fn) }

// ── Current league ───────────────────────────────────────────
var _league = "Conquerors of Wraeclast"
var _leagueListeners = []

function setLeague(name) {
    _league = name
    for (var i = 0; i < _leagueListeners.length; i++) _leagueListeners[i](_league)
}
function getLeague() { return _league }
function addLeagueListener(fn) { _leagueListeners.push(fn) }

// ── Widget visibility ────────────────────────────────────────
// Stopwatch widget visibility
var _stopwatchVisible = true
var _swListeners      = []
function setStopwatchVisible(v) {
    _stopwatchVisible = (v === true)
    for (var i = 0; i < _swListeners.length; i++) _swListeners[i](_stopwatchVisible)
}
function isStopwatchVisible() { return _stopwatchVisible }
function addStopwatchVisibleListener(fn) { _swListeners.push(fn) }

// Lookup by poe.ninja / trade id ("exalted", "divine", ...)
function getRateById(id) {
    for (var i = 0; i < _entries.length; i++) {
        if (_entries[i].id === id) return _entries[i]
    }
    return null
}

// Convierte una cantidad de cualquier moneda a exalted (null si no hay tasa)
function toExalted(amount, currencyId) {
    if (currencyId === "exalted") return amount
    var ex = getRateById("exalted"), c = getRateById(currencyId)
    if (!ex || !c || !(ex.chaosValue > 0)) return null
    return amount * c.chaosValue / ex.chaosValue
}
// Exalted que vale 1 divine (0 si no hay tasa)
function divineInExalted() { return toExalted(1, "divine") || 0 }

// v en exalted → "12 ex" o "1.35 div"
function formatEx(v) {
    if (v === null || v === undefined || isNaN(v)) return "?"
    var div = divineInExalted()
    if (div > 0 && v >= div) {
        var d = v / div
        return (d >= 10 ? d.toFixed(1) : d.toFixed(2)).replace(/\.?0+$/, "") + " div"
    }
    if (v >= 100) return v.toFixed(0) + " ex"
    if (v >= 10)  return v.toFixed(1).replace(/\.0$/, "") + " ex"
    return v.toFixed(2).replace(/\.?0+$/, "") + " ex"
}

// ── Historial de precios (Ctrl+D) ────────────────────────────
// entries: { ts, name, rarity, value, detail, tradeUrl, league }
var _history = []
var _historyListeners = []
var HISTORY_MAX = 30
function getHistory() { return _history }
function _emitHistory(changed) {
    for (var i = 0; i < _historyListeners.length; i++) _historyListeners[i](_history, changed)
}
function setHistory(arr) { _history = (arr || []).slice(0, HISTORY_MAX); _emitHistory(false) }
function addHistory(e)   { _history = [e].concat(_history).slice(0, HISTORY_MAX); _emitHistory(true) }
function clearHistory()  { _history = []; _emitHistory(true) }
function addHistoryListener(fn) { _historyListeners.push(fn) }

// Lookup by name (PriceChecker)
function getRate(name) {
    for (var i = 0; i < _entries.length; i++) {
        if (_entries[i].name === name) return _entries[i]
    }
    return null
}
