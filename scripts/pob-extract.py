#!/usr/bin/env python3
"""Importa una build de Path of Building (PoE2) al formato de BuildsPanel.

Uso: pob-extract.py <código PoB | enlace pobb.in | ruta a .xml/.txt>

Saca el equipo del set activo, las gemas del set activo y el árbol de cada
Spec (una pestaña por Spec). Escribe el JSON en stdout (ASCII escapado).
"""

import base64
import hashlib
import json
import os.path
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

USER_AGENT = "poe2-overlay (build import)"
TREE_CACHE = os.path.expanduser("~/.config/quickshell/poe2/.cache/tree.json")

SLOT_ORDER = [
    "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots",
    "Belt", "Amulet", "Ring 1", "Ring 2", "Ring 3",
    "Flask 1", "Flask 2", "Charm 1", "Charm 2", "Charm 3",
]
SLOT_LABELS = {
    "Weapon 1": "Main Hand", "Weapon 2": "Off Hand",
    "Ring 1": "Ring (L)", "Ring 2": "Ring (R)", "Ring 3": "Ring (Extra)",
}
# Líneas de cabecera del texto de un item que no son mods
META_PREFIXES = (
    "Rarity:", "Unique ID:", "Item Level:", "LevelReq:", "Level:", "Quality:",
    "Sockets:", "Rune:", "Charm Slots:", "Implicits:", "Radius:", "Limited to:",
    "Selected Variant:", "Variant:", "League:", "Requires", "Armour:", "Evasion:",
    "Energy Shield:", "Ward:", "Spirit:", "Corrupted", "Mirrored", "Unidentified",
    "Crafted:", "Prefix:", "Suffix:", "ArmourBasePercentile", "EvasionBasePercentile",
    "EnergyShieldBasePercentile", "Catalyst", "Talisman Tier", "Has Alt Variant",
    "Item class:", "Item Class:", "Str:", "Dex:", "Int:",
)


def read_input(arg):
    """Devuelve (código o xml, url de origen)."""
    if os.path.isfile(arg):
        with open(arg, encoding="utf-8", errors="replace") as f:
            return f.read().strip(), ""
    m = re.match(r"https?://pobb\.in/(?:u/[^/]+/)?([A-Za-z0-9_-]+)", arg)
    if m:
        req = urllib.request.Request("https://pobb.in/" + m.group(1) + "/raw",
                                     headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=20) as resp:
            return resp.read().decode("utf-8", errors="replace").strip(), arg
    if arg.startswith("http"):
        raise RuntimeError("Enlace no soportado: usa pobb.in o pega el código PoB")
    return arg.strip(), ""


def decode(data):
    if data.lstrip().startswith("<"):
        return data
    import zlib
    code = re.sub(r"\s+", "", data).replace("+", "-").replace("/", "_")
    raw = base64.urlsafe_b64decode(code + "=" * (-len(code) % 4))
    return zlib.decompress(raw).decode("utf-8", errors="replace")


def clean_mod(line):
    line = re.sub(r"\{[^}]*\}", "", line).strip()   # {desecrated}, {crafted}, {range:..}
    return line


def parse_item(text):
    lines = [l.strip() for l in (text or "").strip().splitlines() if l.strip()]
    if not lines:
        return None
    rarity = ""
    if lines[0].startswith("Rarity:"):
        rarity = lines[0].split(":", 1)[1].strip().upper()
        lines = lines[1:]
    if not lines:
        return None
    name = lines[0]
    base = ""
    rest = lines[1:]
    if rarity in ("RARE", "UNIQUE") and rest and not rest[0].startswith(META_PREFIXES):
        base = rest[0]
        rest = rest[1:]
    mods = [clean_mod(l) for l in rest if not l.startswith(META_PREFIXES)]
    mods = [m for m in mods if m]
    return {
        "name":     name + (" — " + base if base else ""),
        "isUnique": rarity == "UNIQUE",
        "rarity":   rarity.lower(),
        "base":     base,
        "iconUrl":  "",
        "mods":     mods,
    }


def _active(parent, tag, active_id):
    nodes = parent.findall(tag) if parent is not None else []
    for n in nodes:
        if n.get("id") == str(active_id):
            return n
    return nodes[0] if nodes else None


def equipment(root, iset=None):
    items_el = root.find("Items")
    if items_el is None:
        return []
    by_id = {}
    for it in items_el.findall("Item"):
        # El texto del item es el .text del elemento (los ModRange van detrás)
        by_id[it.get("id")] = it.text or ""
    if iset is None:
        iset = _active(items_el, "ItemSet", items_el.get("activeItemSet") or "1")
    slots = {}
    if iset is not None:
        for s in iset.findall("Slot"):
            slots[s.get("name")] = s.get("itemId")
    # PoB antiguo: <Slot> directamente bajo <Items>
    for s in items_el.findall("Slot"):
        slots.setdefault(s.get("name"), s.get("itemId"))
    out = []
    for name in SLOT_ORDER:
        iid = slots.get(name)
        if not iid or iid == "0" or iid not in by_id:
            continue
        it = parse_item(by_id[iid])
        if it:
            it["slot"] = SLOT_LABELS.get(name, name)
            out.append(it)
    return out


def _is_support(g):
    sid = (g.get("skillId") or "") + " " + (g.get("gemId") or "")
    return "Support" in sid


def skills(root, sset=None):
    sk = root.find("Skills")
    if sk is None:
        return []
    if sset is None:
        sset = _active(sk, "SkillSet", sk.get("activeSkillSet") or "1")
    container = sset if sset is not None else sk
    groups = []
    for s in container.findall("Skill"):
        if s.get("enabled") == "false":
            continue
        gems = [g for g in s.findall("Gem") if g.get("enabled") != "false"]
        if not gems:
            continue
        actives = [g for g in gems if not _is_support(g)]
        main = actives[0] if actives else gems[0]
        supports = [g.get("nameSpec") or "" for g in gems if g is not main]
        groups.append({
            "main":     main.get("nameSpec") or main.get("skillId") or "?",
            "mainIcon": "",
            "supports": [x for x in supports if x],
            "level":    int(main.get("level") or 0),
        })
    return groups


def tree_variants(root):
    try:
        with open(TREE_CACHE, encoding="utf-8") as f:
            tnodes = json.load(f).get("nodes") or {}
    except (OSError, ValueError):
        tnodes = {}
    tr = root.find("Tree")
    if tr is None:
        return []
    specs = tr.findall("Spec")
    active = int(tr.get("activeSpec") or 1)
    out = []
    for i, sp in enumerate(specs, 1):
        ids = []
        for x in (sp.get("nodes") or "").split(","):
            try:
                ids.append(int(x))
            except ValueError:
                pass
        main, asc = [], []
        for n in ids:
            info = tnodes.get(str(n)) or {}
            (asc if info.get("ascendancyName") else main).append(n)
        out.append({
            "active": i == active,
            "title":  sp.get("title") or ("Árbol " + str(i)),
            "summary": {
                "kind":            "passive_summary",
                "title":           "Passive Tree",
                "mainCount":       len(main),
                "ascendancyCount": len(asc),
                "jewels":          [],
                "allocatedIds":    main,
                "ascendancyIds":   asc,
            },
        })
    return out


def _closest(key, table):
    """Título igual o muy parecido ("Endgame - Spark Setup" ~ "... Spark Swap")."""
    if key in table:
        return key
    import difflib
    m = difflib.get_close_matches(key, list(table), n=1, cutoff=0.75)
    return m[0] if m else None


def build_guide(xml_text, code, source_url):
    root = ET.fromstring(xml_text)
    b = root.find("Build")
    b = b if b is not None else ET.Element("Build")
    cls = b.get("className") or "Otros"
    asc = b.get("ascendClassName") or ""
    if asc in ("None", "nil"):
        asc = ""
    level = b.get("level") or ""
    gear = equipment(root)
    sk = skills(root)
    main_skill = sk[0]["main"] if sk else ""
    trees = tree_variants(root)

    name = " · ".join(x for x in (main_skill, asc or cls) if x) or "Build de PoB"
    if level:
        name += " (nv " + level + ")"

    # Sets de equipo/gemas con título → se emparejan con el árbol del mismo título
    # (las guías suelen tener "Act 1", "Act 2"... en los tres).
    def _titled(parent_tag, tag):
        parent = root.find(parent_tag)
        out = {}
        for el in (parent.findall(tag) if parent is not None else []):
            t = (el.get("title") or "").strip().lower()
            if t:
                out[t] = el
        return out
    item_sets = _titled("Items", "ItemSet")
    skill_sets = _titled("Skills", "SkillSet")
    matched = any((t["title"].strip().lower() in item_sets or
                   t["title"].strip().lower() in skill_sets) for t in trees)

    variants = []
    if matched:
        ordered = trees     # orden de la guía (Act 1 → Endgame)
    else:
        ordered = sorted(trees, key=lambda t: not t["active"]) or [None]
    first = True
    for t in ordered:
        secs = []
        key = t["title"].strip().lower() if t else ""
        if matched:
            ik, kk = _closest(key, item_sets), _closest(key, skill_sets)
            g = equipment(root, item_sets[ik]) if ik else []
            k = skills(root, skill_sets[kk]) if kk else []
        else:
            g, k = (gear, sk) if first else ([], [])
        if g:
            secs.append({"kind": "equipment_real", "title": "Gear", "items": g})
        if k:
            secs.append({"kind": "skills_real", "title": "Skill Gems", "groups": k})
        if t:
            secs.append(t["summary"])
        variants.append({
            "id":          "spec-" + str(len(variants) + 1),
            "title":       (t["title"] if t else "Build"),
            "description": "",
            "sections":    secs,
        })
        first = False

    sections = []
    notes = root.find("Notes")
    if notes is not None and (notes.text or "").strip():
        body = re.sub(r"\^(x[0-9A-Fa-f]{6}|\d)", "", notes.text.strip())  # códigos de color de PoB
        sections.append({"kind": "text", "title": "Notas", "body": body})

    digest = hashlib.sha1((code or xml_text).encode("utf-8")).hexdigest()[:12]
    return {
        "id":             "pob-" + digest,
        "slug":           "pob-" + digest,
        "url":            source_url,
        "name":           name,
        "author":         "Path of Building",
        "updatedAt":      "",
        "coverImage":     "",
        "pobCode":        code if not code.lstrip().startswith("<") else "",
        "charClass":      cls,
        "classIcon":      "",
        "ascendancy":     asc,
        "ascendancyIcon": "",
        "sections":       sections,
        "variants":       variants,
    }



def _restructure(guide):
    """Reparte los textos por pestañas (scripts/guide_restructure.py)."""
    try:
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        from guide_restructure import restructure
        guide = restructure(guide)
    except Exception as e:
        sys.stderr.write(f"aviso: no se pudo reorganizar la guía ({e})\n")
    try:
        from build_icons import add_icons
        guide = add_icons(guide)
    except Exception as e:
        sys.stderr.write(f"aviso: no se pudieron poner las imágenes ({e})\n")
    return guide

def main():
    if len(sys.argv) != 2:
        sys.stderr.write("usage: pob-extract.py <código PoB | pobb.in | archivo>\n")
        return 1
    try:
        data, src = read_input(sys.argv[1])
        xml_text = decode(data)
        guide = build_guide(xml_text, data, src)
        sys.stdout.write(json.dumps(_restructure(guide), ensure_ascii=True))
        return 0
    except Exception as e:
        sys.stderr.write(f"No se pudo leer el código PoB ({type(e).__name__}: {e})\n")
        return 1


if __name__ == "__main__":
    sys.exit(main())
