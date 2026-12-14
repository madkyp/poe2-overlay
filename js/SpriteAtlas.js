.pragma library

// Helpers for looking up GGG sprite-atlas coordinates from the cached
// frame.json / skills.json files.
//
// Usage from QML:
//   import "js/SpriteAtlas.js" as SpriteAtlas
//   var rect = SpriteAtlas.frame(framesData, "frame:NotableFrameAllocated")
//   // -> { x: ..., y: ..., w: ..., h: ... }
//
// The atlas JSON has shape: { "frames": { "<name>": { "frame": {x,y,w,h} } } }.

// Frame name selection per node kind + state.
// kind:   "keystone" | "notable" | "jewel" | "mastery" | "normal" | "ascendancyNotable" | "ascendancyNormal"
// state:  "allocated" | "canAllocate" | "unallocated"
function pickFrame(kind, state) {
    if (kind === "keystone") {
        if (state === "allocated")    return "frame:KeystoneFrameAllocated"
        if (state === "canAllocate")  return "frame:KeystoneFrameCanAllocate"
        return "frame:KeystoneFrameUnallocated"
    }
    if (kind === "notable") {
        if (state === "allocated")    return "frame:NotableFrameAllocated"
        if (state === "canAllocate")  return "frame:NotableFrameCanAllocate"
        return "frame:NotableFrameUnallocated"
    }
    if (kind === "jewel") {
        if (state === "allocated")    return "frame:JewelFrameAllocated"
        if (state === "canAllocate")  return "frame:JewelFrameCanAllocate"
        return "frame:JewelFrameUnallocated"
    }
    if (kind === "ascendancyNotable") {
        if (state === "allocated")    return "frame:AscendancyFrameNotableAllocated"
        if (state === "canAllocate")  return "frame:AscendancyFrameNotableCanAllocate"
        return "frame:AscendancyFrameNotableUnallocated"
    }
    if (kind === "ascendancyNormal") {
        if (state === "allocated")    return "frame:AscendancyFrameNormalAllocated"
        if (state === "canAllocate")  return "frame:AscendancyFrameNormalCanAllocate"
        return "frame:AscendancyFrameNormalUnallocated"
    }
    // normal / mastery / fallback
    if (state === "allocated")    return "frame:PSSkillFrameActive"
    if (state === "canAllocate")  return "frame:PSSkillFrameHighlighted"
    return "frame:PSSkillFrame"
}

function frame(framesData, name) {
    if (!framesData || !framesData.frames) return null
    var f = framesData.frames[name]
    if (!f || !f.frame) return null
    return f.frame
}

// Lookup helper that picks the frame by kind/state and returns its rect.
function rect(framesData, kind, state) {
    return frame(framesData, pickFrame(kind, state))
}

// Icon sprite lookup — skills.json uses keys like
//   "<prefix>:Art/2DArt/SkillIcons/passives/X.png"
// where prefix is normalActive / notableActive / keystoneActive (skills.webp)
// or normalInactive / notableInactive / keystoneInactive (skills-disabled.webp).
function iconKey(kind, iconPath, active) {
    var pref
    if (kind === "keystone") pref = active ? "keystoneActive" : "keystoneInactive"
    else if (kind === "notable") pref = active ? "notableActive" : "notableInactive"
    else                          pref = active ? "normalActive"   : "normalInactive"
    return pref + ":" + iconPath
}

function iconRect(skillsData, kind, iconPath, active) {
    if (!skillsData || !iconPath) return null
    var key = iconKey(kind, iconPath, active)
    return frame(skillsData, key)
}

// GGG's export wraps keywords in link markup: "[Hit|Hits]", "[Evasion]".
// Show only the visible text: "[Key|Text]" -> "Text", "[Text]" -> "Text".
function statText(s) {
    if (!s) return ""
    return String(s)
        .replace(/\[([^\]|]*)\|([^\]]*)\]/g, "$2")
        .replace(/\[([^\]]*)\]/g, "$1")
}

// Draw one tree connection into the current path. Two nodes on the same
// orbit of the same group are joined in-game by an arc of that orbit
// circle, not a straight chord; straight lines there make every cluster
// look deformed. Position objects may carry grp/orb (group id, orbit) and
// gx/gy (group centre, in the same coordinate space as x/y).
function edge(ctx, pa, pb, s, ox, oy) {
    var ax = pa.x * s + ox, ay = pa.y * s + oy
    var bx = pb.x * s + ox, by = pb.y * s + oy
    if (pa.grp !== undefined && pa.grp === pb.grp && pa.orb === pb.orb &&
        pa.orb > 0 && pa.gx !== undefined && pa.gy !== undefined) {
        var cx = pa.gx * s + ox, cy = pa.gy * s + oy
        var r = Math.sqrt((ax - cx) * (ax - cx) + (ay - cy) * (ay - cy))
        if (r > 0.5) {
            var a1 = Math.atan2(ay - cy, ax - cx)
            var a2 = Math.atan2(by - cy, bx - cx)
            var d = a2 - a1
            while (d >  Math.PI) d -= 2 * Math.PI
            while (d < -Math.PI) d += 2 * Math.PI
            ctx.moveTo(ax, ay)
            ctx.arc(cx, cy, r, a1, a1 + d, d < 0)
            return
        }
    }
    ctx.moveTo(ax, ay)
    ctx.lineTo(bx, by)
}
