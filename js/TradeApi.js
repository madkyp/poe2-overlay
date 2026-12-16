.pragma library

var TRADE_BASE = "https://www.pathofexile.com/api/trade2/"

// El motor JS de QML no tiene setTimeout: se emula con un Timer creado
// bajo un objeto QML que registra PriceChecker (setTimerHost).
var _timerHost = null
function setTimerHost(obj) { _timerHost = obj }
function setTimeout(fn, ms) {
    if (!_timerHost) { fn(); return }
    var t = Qt.createQmlObject('import QtQuick; Timer { repeat: false }', _timerHost)
    t.interval = ms
    t.triggered.connect(function() { t.destroy(); fn() })
    t.start()
}
var USER_AGENT = "OAuth poe2-qs-overlay/1.0 (contact: mikelarnaiz0@gmail.com)"

// ── Límite de peticiones de la web de trade ──────────────────────
// GGG manda en cada respuesta X-Rate-Limit-Ip ("max:periodo:castigo,...")
// y X-Rate-Limit-Ip-State ("hits:periodo:castigo_activo,..."). Si vamos
// a llegar al tope, esperamos antes de la siguiente petición; si aun así
// llega un 429, se espera lo que diga Retry-After y se reintenta solo.
// El listener recibe los segundos de espera (0 = ya no se espera).
var _waitListener = null
var _nextAllowed  = 0
function setWaitListener(fn) { _waitListener = fn }
function _notifyWait(secs) { if (_waitListener) _waitListener(secs) }

function _noteLimits(xhr) {
    var rules = xhr.getResponseHeader("X-Rate-Limit-Ip") || ""
    var state = xhr.getResponseHeader("X-Rate-Limit-Ip-State") || ""
    if (!rules || !state) return
    var R = rules.split(","), S = state.split(",")
    for (var i = 0; i < R.length && i < S.length; i++) {
        var r = R[i].split(":"), st = S[i].split(":")
        var max = parseInt(r[0]), period = parseInt(r[1])
        var hits = parseInt(st[0]), penalty = parseInt(st[2])
        var until = 0
        if (penalty > 0) until = Date.now() + penalty * 1000
        else if (max > 0 && hits >= max - 1) until = Date.now() + period * 1000
        if (until > _nextAllowed) _nextAllowed = until
    }
}

function _throttled(fn) {
    var wait = _nextAllowed - Date.now()
    if (wait <= 0) { fn(); return }
    _notifyWait(Math.ceil(wait / 1000))
    setTimeout(function() { _notifyWait(0); fn() }, wait + 200)
}

function _retryAfter(xhr) {
    var ra = parseInt(xhr.getResponseHeader("Retry-After"))
    if (!(ra > 0)) ra = 10
    return Math.min(ra, 120)
}

// Mod weight table — higher = more impact on item price
var MOD_WEIGHTS = {
    // Weapons — offensive
    "increased Physical Damage":                    10,
    "Adds # to # Physical Damage":                   9,
    "increased Attack Speed":                         8,
    "increased Critical Hit Chance":                  7,
    "increased Critical Hit Multiplier":              7,
    "increased Elemental Damage with Attack Skills":  8,
    "increased Spell Damage":                         9,
    "increased Spell Physical Damage":                9,
    "increased Cast Speed":                           7,
    "Level of all":                                   8,
    // Defence
    "to maximum Life":                               10,
    "to maximum Energy Shield":                       9,
    "increased maximum Life":                         8,
    "increased Energy Shield":                        7,
    "increased Armour":                               5,
    "increased Evasion Rating":                       5,
    // Resistances
    "to all Elemental Resistances":                   9,
    "to Fire Resistance":                             4,
    "to Cold Resistance":                             4,
    "to Lightning Resistance":                        4,
    // Utility
    "increased Movement Speed":                       7,
    "reduced Skill Cooldown":                         7,
    "reduced Mana Cost":                              5,
    "to Mana":                                        4,
    "Mana Regeneration Rate":                         3,
    "to Strength":                                    3,
    "to Intelligence":                                3,
    "to Dexterity":                                   3
}

function getModWeight(modText) {
    var normalized = modText.replace(/[+\-]?\d+(\.\d+)?/g, "#")
    for (var key in MOD_WEIGHTS) {
        if (normalized.indexOf(key) !== -1) return MOD_WEIGHTS[key]
    }
    return 1
}

function _getModWeight(modText) {
    var normalized = modText.replace(/[+\-]?\d+(\.\d+)?/g, "#")
    for (var key in MOD_WEIGHTS) {
        if (normalized.indexOf(key) !== -1) return MOD_WEIGHTS[key]
    }
    return 1
}

function _sortModsByWeight(mods) {
    var weighted = []
    for (var i = 0; i < mods.length; i++) {
        weighted.push({ text: mods[i], weight: _getModWeight(mods[i]) })
    }
    weighted.sort(function(a, b) { return b.weight - a.weight })
    var result = []
    for (var j = 0; j < weighted.length; j++) result.push(weighted[j].text)
    return result
}

// Returns: "high" | "medium" | "low" | "no data"
function getConfidence(modsUsed, totalResults) {
    if (totalResults < 3)  return "no data"
    if (modsUsed >= 3)     return "high"
    if (modsUsed >= 2)     return "medium"
    return "low"
}

// statFilters: array of { id, value: { min } } from StatIds.mapMod()
// Main entry point
function searchItem(item, statFilters, league, poesessid, callback) {
    if (item.rarity === "Currency") {
        callback(null, { usePoeNinja: true })
        return
    }

    if (item.rarity === "Unique") {
        _searchUniqueWithFallback(item, league, poesessid, callback)
    } else {
        _searchRareWithFallback(item, statFilters || [], league, poesessid, callback)
    }
}

// Try the precise unique-name query first; on "Unknown item name" (common
// during the first hours of a patch — GGG's items dictionary lags the
// game), fall back to a base+rarity=unique search so the user at least
// gets every unique of that base type to compare against.
function _searchUniqueWithFallback(item, league, poesessid, callback) {
    _postSearch(_buildUniqueQuery(item), league, poesessid, function(err, data) {
        if (err) { callback(err, null); return }
        if (!data.error && data.id) {
            _fetchListings(data.id, (data.result || []).slice(0, 6),
                           league, poesessid, 0, callback)
            return
        }
        // Fallback path
        _postSearch(_buildUniqueFallbackQuery(item), league, poesessid, function(err2, data2) {
            if (err2) { callback(err2, null); return }
            if (data2.error || !data2.id) {
                var msg = (data2.error && data2.error.message) || "Unique no encontrado"
                callback(msg, null); return
            }
            _fetchListings(data2.id, (data2.result || []).slice(0, 6),
                           league, poesessid, 0, callback)
        })
    })
}

// Progressive fallback: try up to 6 mods, drop one at a time only when 0 results.
// 600ms delay between attempts + auto-retry on 429 to avoid rate limits.
function _searchRareWithFallback(item, statFilters, league, poesessid, callback) {
    var attempt = statFilters.length

    function tryNext() {
        var filtersToUse = statFilters.slice(0, attempt)
        var q = _buildRareQuery(item, filtersToUse)
        _postSearch(q, league, poesessid, function(err, data) {
            // Base desconocida (400): en un mágico copiado sin formato avanzado
            // la primera palabra suele ser el prefijo ("Overgrown Sapphire").
            if (err === "HTTP 400" && item.rarity === "Magic" &&
                item.baseType.indexOf(" ") !== -1) {
                item.baseType = item.baseType.substring(item.baseType.indexOf(" ") + 1)
                setTimeout(tryNext, 600)
                return
            }
            if (err) { callback(err, null); return }
            var total = (data.result || []).length
            if (total > 0 || attempt <= 0) {
                _fetchListings(data.id, (data.result || []).slice(0, 6),
                               league, poesessid, filtersToUse.length, callback)
            } else {
                attempt--
                setTimeout(tryNext, 1000)
            }
        })
    }

    tryNext()
}

var BUYOUT_FILTER = {
    trade_filters: {
        filters: {
            sale_type: { option: "priced" }
        }
    }
}

function _buildUniqueQuery(item) {
    return {
        query: {
            status: { option: "securable" },
            name: item.name,
            type: item.baseType,
            stats: [{ type: "and", filters: [] }],
            filters: BUYOUT_FILTER
        },
        sort: { price: "asc" }
    }
}

// Fallback for uniques whose name isn't in the trade2 dictionary yet.
// Drops the name and forces rarity=unique on the base, so the user gets
// every unique of that base type instead of a broken empty page.
function _buildUniqueFallbackQuery(item) {
    return {
        query: {
            status: { option: "securable" },
            type: item.baseType,
            filters: {
                type_filters: { filters: { rarity: { option: "unique" } } },
                trade_filters: { filters: { sale_type: { option: "priced" } } }
            }
        },
        sort: { price: "asc" }
    }
}

function _buildRareQuery(item, statFilters) {
    return {
        query: {
            status: { option: "securable" },
            type: item.baseType,
            stats: [{ type: "and", filters: statFilters || [] }],
            filters: BUYOUT_FILTER
        },
        sort: { price: "asc" }
    }
}

function _postSearch(query, league, poesessid, callback, _retry) {
    _throttled(function() { _postSearchNow(query, league, poesessid, callback, _retry) })
}
function _postSearchNow(query, league, poesessid, callback, _retry) {
    var retry = _retry || 0
    var xhr = new XMLHttpRequest()
    var url = TRADE_BASE + "search/" + encodeURIComponent(league)

    xhr.open("POST", url, true)
    xhr.setRequestHeader("Content-Type", "application/json")
    xhr.setRequestHeader("User-Agent", USER_AGENT)
    if (poesessid) xhr.setRequestHeader("Cookie", "POESESSID=" + poesessid)

    xhr.onreadystatechange = function() {
        if (xhr.readyState !== 4) return
        _noteLimits(xhr)
        if (xhr.status === 200) {
            try { callback(null, JSON.parse(xhr.responseText)) }
            catch (e) { callback("Parse error: " + e, null) }
        } else if (xhr.status === 429) {
            if (retry < 3) {
                var secs = _retryAfter(xhr)
                _nextAllowed = Math.max(_nextAllowed, Date.now() + secs * 1000)
                _postSearch(query, league, poesessid, callback, retry + 1)
            } else {
                callback("La web de trade sigue limitando las búsquedas; prueba en un minuto.", null)
            }
        } else {
            callback("HTTP " + xhr.status, null)
        }
    }
    xhr.send(JSON.stringify(query))
}

function _fetchListings(queryId, ids, league, poesessid, modsUsed, callback, _retry) {
    if (!ids || ids.length === 0) {
        callback(null, { listings: [], total: 0, modsUsed: modsUsed, searchId: queryId, league: league })
        return
    }
    _throttled(function() {
        _fetchListingsNow(queryId, ids, league, poesessid, modsUsed, callback, _retry || 0)
    })
}
function _fetchListingsNow(queryId, ids, league, poesessid, modsUsed, callback, retry) {

    var xhr = new XMLHttpRequest()
    var url = TRADE_BASE + "fetch/" + ids.join(",") + "?query=" + queryId

    xhr.open("GET", url, true)
    xhr.setRequestHeader("User-Agent", USER_AGENT)
    if (poesessid) xhr.setRequestHeader("Cookie", "POESESSID=" + poesessid)

    xhr.onreadystatechange = function() {
        if (xhr.readyState !== 4) return
        _noteLimits(xhr)
        if (xhr.status === 429 && retry < 3) {
            var secs = _retryAfter(xhr)
            _nextAllowed = Math.max(_nextAllowed, Date.now() + secs * 1000)
            _fetchListings(queryId, ids, league, poesessid, modsUsed, callback, retry + 1)
            return
        }
        if (xhr.status === 200) {
            try {
                var data = JSON.parse(xhr.responseText)
                callback(null, {
                    listings: _parseListings(data.result || []),
                    total: ids.length,
                    modsUsed: modsUsed,
                    searchId: queryId,
                    league: league
                })
            } catch (e) {
                callback("Parse error: " + e, null)
            }
        } else {
            callback("HTTP " + xhr.status, null)
        }
    }
    xhr.send()
}

function _parseListings(results) {
    var out = []
    for (var i = 0; i < results.length; i++) {
        var r = results[i]
        var price = r.listing && r.listing.price
        if (!price) continue
        out.push({
            price: price.amount + " " + price.currency,
            amount: price.amount,
            currency: price.currency,
            account: r.listing ? r.listing.account.name : "?"
        })
    }
    return out
}
