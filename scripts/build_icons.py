#!/usr/bin/env python3
"""Pone imágenes a las guías importadas (equipo y gemas).

Las imágenes salen de la wiki de PoE2 (poe2wiki.net, «<Nombre> inventory
icon.png») y se guardan en ~/.local/share/poe2-overlay/icons para que el
overlay las cargue en local. Lo que no existe en la wiki se apunta en
misses.json para no volver a pedirlo.

Uso como módulo:   add_icons(guide) -> guide
Uso como script:   build_icons.py <archivo .saved-builds o guía .json>
                   (reescribe el archivo con los iconos añadidos)
"""
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

WIKI = "https://www.poe2wiki.net/images/"
UA = "poe2-overlay (build icons)"
CACHE = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"),
                     "poe2-overlay", "icons")
MISS_FILE = os.path.join(CACHE, "misses.json")
MISS_TTL = 7 * 86400           # reintentar lo que faltaba al cabo de una semana


def _slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def _load_misses():
    try:
        with open(MISS_FILE) as f:
            return json.load(f)
    except Exception:
        return {}


def _fetch(name, misses):
    """Devuelve file:// del icono de <name> o "" si la wiki no lo tiene."""
    if not name:
        return ""
    path = os.path.join(CACHE, _slug(name) + ".png")
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return "file://" + path
    if time.time() - misses.get(name, 0) < MISS_TTL:
        return ""
    # Ruta estática de MediaWiki (images/<md5[0]>/<md5[:2]>/archivo): no
    # pasa por la wiki y la limitan menos que Special:FilePath.
    fn = name.replace(" ", "_") + "_inventory_icon.png"
    h = hashlib.md5(fn.encode("utf-8")).hexdigest()
    url = f"{WIKI}{h[0]}/{h[:2]}/{urllib.parse.quote(fn)}"
    time.sleep(0.4)                    # ser amables con la wiki
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=15) as r:
                if not r.headers.get("Content-Type", "").startswith("image/"):
                    raise ValueError("no es imagen")
                data = r.read()
            tmp = path + ".part"
            with open(tmp, "wb") as f:
                f.write(data)
            os.replace(tmp, path)
            return "file://" + path
        except urllib.error.HTTPError as e:
            if e.code == 404:          # la wiki no lo tiene: apuntarlo
                misses[name] = time.time()
                return ""
            # 429/5xx: la wiki pide calma; esperar y reintentar
            wait = int(e.headers.get("Retry-After") or 0) or 2 * (attempt + 1)
            time.sleep(min(wait, 20))
        except (urllib.error.URLError, ValueError, OSError):
            time.sleep(1 + attempt)
    return ""                          # fallo temporal: no se apunta


# ── Nombres candidatos ──────────────────────────────────────────────
def _split(item):
    name = item.get("name") or ""
    if " — " in name:
        own, base = name.split(" — ", 1)
    else:
        own, base = name, item.get("base") or ""
    return own.strip(), base.strip()


def rarity_of(item):
    r = (item.get("rarity") or "").lower()
    if r:
        return r
    if item.get("isUnique"):
        return "unique"
    own, base = _split(item)
    if base:
        return "rare"
    if re.search(r"\bof (the )?[A-Z]", own) or own.split(" ")[0].endswith("ing"):
        return "magic"
    return "normal"


def item_candidates(item):
    own, base = _split(item)
    out = []
    if item.get("isUnique"):
        out.append(own)
    if base:
        out.append(base)
    if not base:
        # mágico: «Thawing Charm of the Copious» → «Thawing Charm», «Charm»…
        core = re.sub(r"\s+of\s+(the\s+)?.*$", "", own)
        words = core.split()
        for i in range(len(words)):
            out.append(" ".join(words[i:]))
    seen, uniq = set(), []
    for c in out:
        if c and c not in seen:
            seen.add(c)
            uniq.append(c)
    return uniq


def gem_candidates(name):
    """«Rapid Casting II» no siempre tiene imagen propia: probar la I y sin número."""
    out = [name] if name else []
    m = re.match(r"^(.*?)\s+(I{1,3}|IV|V)$", name or "")
    if m:
        out += [m.group(1) + " I", m.group(1)]
    return out


def _walk_sections(guide):
    for s in guide.get("sections") or []:
        yield s
    for v in guide.get("variants") or []:
        for s in v.get("sections") or []:
            yield s


def add_icons(guide):
    os.makedirs(CACHE, exist_ok=True)
    misses = _load_misses()
    items, groups = [], []
    for s in _walk_sections(guide):
        if s.get("kind") == "equipment_real":
            items += s.get("items") or []
        elif s.get("kind") == "skills_real":
            groups += s.get("groups") or []

    names = set()
    for it in items:
        names.update(item_candidates(it))
    for g in groups:
        for n in [g.get("main") or ""] + list(g.get("supports") or []):
            names.update(gem_candidates(n))
    names.discard("")

    with ThreadPoolExecutor(max_workers=1) as ex:
        found = dict(zip(names, ex.map(lambda n: _fetch(n, misses), names)))

    for it in items:
        it["rarity"] = rarity_of(it)
        if not it.get("iconUrl"):
            it["iconUrl"] = next((found[c] for c in item_candidates(it) if found.get(c)), "")
    def gem_icon(n):
        return next((found[c] for c in gem_candidates(n) if found.get(c)), "")
    for g in groups:
        if not g.get("mainIcon"):
            g["mainIcon"] = gem_icon(g.get("main") or "")
        g["supportIcons"] = [gem_icon(s) for s in g.get("supports") or []]

    try:
        with open(MISS_FILE, "w") as f:
            json.dump(misses, f)
    except OSError:
        pass
    return guide


def main():
    if len(sys.argv) != 2:
        sys.stderr.write(__doc__)
        return 1
    path = sys.argv[1]
    with open(path) as f:
        data = json.load(f)
    guides = data if isinstance(data, list) else [data]
    for g in guides:
        add_icons(g)
    tmp = path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, ensure_ascii=True)
    os.replace(tmp, path)
    print(f"iconos añadidos a {len(guides)} guía(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
