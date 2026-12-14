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

// ── Builds window open/close ─────────────────────────────────
var _buildsOpen = false
var _buildsListeners = []

function setBuildsOpen(v) {
    _buildsOpen = (v === true)
    for (var i = 0; i < _buildsListeners.length; i++) _buildsListeners[i](_buildsOpen)
}
function isBuildsOpen() { return _buildsOpen }
function addBuildsOpenListener(fn) { _buildsListeners.push(fn) }

// ── Standalone passive tree viewer open/close ────────────────
var _passiveStandaloneOpen = false
var _passiveStandaloneListeners = []

function setPassiveStandaloneOpen(v) {
    _passiveStandaloneOpen = (v === true)
    for (var i = 0; i < _passiveStandaloneListeners.length; i++) _passiveStandaloneListeners[i](_passiveStandaloneOpen)
}
function isPassiveStandaloneOpen() { return _passiveStandaloneOpen }
function addPassiveStandaloneListener(fn) { _passiveStandaloneListeners.push(fn) }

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
var _currencyVisible = true
var _sessionVisible  = true
var _cvListeners = []
var _svListeners = []

function setCurrencyVisible(v) { _currencyVisible = (v === true); for (var i=0;i<_cvListeners.length;i++) _cvListeners[i](_currencyVisible) }
function isCurrencyVisible()   { return _currencyVisible }
function addCurrencyVisibleListener(fn) { _cvListeners.push(fn) }

function setSessionVisible(v)  { _sessionVisible  = (v === true); for (var i=0;i<_svListeners.length;i++) _svListeners[i](_sessionVisible) }
function isSessionVisible()    { return _sessionVisible }
function addSessionVisibleListener(fn) { _svListeners.push(fn) }

// Stopwatch widget visibility
var _stopwatchVisible = true
var _swListeners      = []
function setStopwatchVisible(v) {
    _stopwatchVisible = (v === true)
    for (var i = 0; i < _swListeners.length; i++) _swListeners[i](_stopwatchVisible)
}
function isStopwatchVisible() { return _stopwatchVisible }
function addStopwatchVisibleListener(fn) { _swListeners.push(fn) }

// Act-Tracker widget visibility
var _actTrackerVisible = true
var _atListeners       = []
function setActTrackerVisible(v) {
    _actTrackerVisible = (v === true)
    for (var i = 0; i < _atListeners.length; i++) _atListeners[i](_actTrackerVisible)
}
function isActTrackerVisible() { return _actTrackerVisible }
function addActTrackerVisibleListener(fn) { _atListeners.push(fn) }

// Quest reward checklist visibility (off by default — large panel)
var _rewardChecklistVisible = false
var _rcListeners            = []
function setRewardChecklistVisible(v) {
    _rewardChecklistVisible = (v === true)
    for (var i = 0; i < _rcListeners.length; i++) _rcListeners[i](_rewardChecklistVisible)
}
function isRewardChecklistVisible() { return _rewardChecklistVisible }
function addRewardChecklistVisibleListener(fn) { _rcListeners.push(fn) }

// ── Current campaign zone bus (fed by ActTracker, used by RewardChecklist)
var _currentZone   = ""
var _zoneListeners = []
function setCurrentZone(z) {
    z = z || ""
    if (z === _currentZone) return
    var prev = _currentZone
    _currentZone = z
    for (var i = 0; i < _zoneListeners.length; i++) _zoneListeners[i](z, prev)
}
function getCurrentZone() { return _currentZone }
function addZoneListener(fn) { _zoneListeners.push(fn) }

// Lookup by name (for CurrencyTracker)
function getRate(name) {
    for (var i = 0; i < _entries.length; i++) {
        if (_entries[i].name === name) return _entries[i]
    }
    return null
}
