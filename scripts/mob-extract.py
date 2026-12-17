#!/usr/bin/env python3
"""
Fetch a Mobalytics PoE2 build URL and emit a slim JSON describing it.

The page embeds the full document tree in `window.__PRELOADED_STATE__`
as JSON. We extract that, walk the document's content tree (Lexical
nodes) for textual sections, and pull structured equipment + skill gems
straight from the first buildVariant. Output is one line of JSON for
QML to JSON.parse — small enough to fit comfortably in StdioCollector.

Usage:
    mob-extract.py <url>

Exit codes:
    0  → success, JSON on stdout
    1  → fetch/parse failure, error message on stderr
"""

import json
import re
import sys
import urllib.error
import urllib.request


USER_AGENT = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/120.0 Safari/537.36"
)

SLOT_ORDER = [
    "mainHand", "offHand", "helmet", "body", "gloves", "boots",
    "belt", "amulet", "leftRing", "rightRing", "extraRing",
    "flask1", "flask2", "charm1", "charm2", "charm3",
]
SLOT_LABELS = {
    "mainHand":  "Main Hand", "offHand":  "Off Hand",
    "body":      "Body Armour",
    "leftRing":  "Ring (L)",  "rightRing": "Ring (R)",
    "extraRing": "Ring (Extra)",
    "flask1":    "Flask 1",   "flask2":    "Flask 2",
    "charm1":    "Charm 1",   "charm2":    "Charm 2",  "charm3": "Charm 3",
}


def fetch(url):
    req = urllib.request.Request(url, headers={
        "User-Agent":      USER_AGENT,
        "Accept":          "text/html,application/xhtml+xml",
        "Accept-Language": "en-US,en;q=0.9",
    })
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.read().decode("utf-8", errors="replace")


def extract_state(html):
    marker = "window.__PRELOADED_STATE__="
    idx = html.find(marker)
    if idx == -1:
        raise RuntimeError("__PRELOADED_STATE__ not found")
    s = html[idx + len(marker):]
    depth = 0
    end = -1
    for i, c in enumerate(s):
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
    if end == -1:
        raise RuntimeError("malformed JSON")
    return json.loads(s[:end])


def find_document(state):
    queries = (
        state.get("poe2State", {})
             .get("apollo", {})
             .get("graphqlV2", {})
             .get("queries", [])
    )
    for q in queries:
        data = (q.get("state") or {}).get("data")
        if not data:
            continue
        rows = data if isinstance(data, list) else [data]
        for row in rows:
            doc = (
                (((row or {}).get("game") or {}).get("documents") or {})
                .get("userGeneratedDocumentBySlug")
            )
            if doc and doc.get("data"):
                return doc["data"]
    raise RuntimeError("build document not found in state")


def node_text(node, depth=0):
    if not node:
        return ""
    t = node.get("type")
    if t == "text":
        return node.get("text", "")
    if t == "static-data-widget":
        label = node.get("label")
        return f"[{label}]" if label else ""
    inner = "".join(node_text(c, depth + 1) for c in node.get("children") or [])
    if t == "heading":
        tag = (node.get("tag") or "h2").lower()
        hashes = {"h1": "#", "h2": "##", "h3": "###"}.get(tag, "####")
        return f"\n{hashes} {inner}\n"
    if t == "listitem":
        return f"• {inner}\n"
    if t in ("list", "paragraph"):
        return inner + "\n"
    if t == "linebreak":
        return "\n"
    return inner


def lexical_to_text(value):
    if not value or not value.get("root"):
        return ""
    return node_text(value["root"]).strip()


def lexical_to_list(value):
    items = []

    def walk(node):
        if not node:
            return
        if node.get("type") == "listitem":
            t = node_text(node).lstrip("• ").strip()
            if t:
                items.append(t)
            return
        for c in node.get("children") or []:
            walk(c)

    if value and value.get("root"):
        walk(value["root"])
    return items


def slug_to_name(slug):
    if not slug:
        return ""
    s = re.sub(r"^support", "", slug, flags=re.I)
    s = re.sub(r"player$", "", s, flags=re.I)
    s = re.sub(r"(two|three)$", "", s, flags=re.I)
    s = re.sub(r"^new", "", s, flags=re.I)
    s = re.sub(r"([a-z])([A-Z])", r"\1 \2", s)
    return s[:1].upper() + s[1:]


def walk_content(by_id, root_id, sections, ctx, visited=None):
    if visited is None:
        visited = set()
    if root_id in visited:
        return
    visited.add(root_id)
    block = by_id.get(root_id)
    if not block:
        return
    add_block(block, sections, ctx)
    for cid in (block.get("data") or {}).get("childrenIds") or []:
        walk_content(by_id, cid, sections, ctx, visited)


def content_index(content):
    """Return a dict mapping block id → block, regardless of source shape."""
    if isinstance(content, list):
        return {b.get("id"): b for b in content if isinstance(b, dict) and b.get("id")}
    if isinstance(content, dict):
        return {b.get("id", k): b for k, b in content.items() if isinstance(b, dict)}
    return {}


def add_block(block, sections, ctx=None):
    """ctx provides `by_id`, `variants_by_id`, and `variants_out` (the
    list to append variant tab entries to). General sections go in
    `sections`; variant tabs are extracted as separate top-level entries."""
    t = block.get("__typename")
    d = block.get("data") or {}
    if t == "NgfDocumentCmWidgetRichTextSimplifiedV2":
        sc = d.get("simplifiedContent") or {}
        body = lexical_to_text(sc.get("value"))
        if body:
            sections.append({"kind": "text", "title": d.get("title") or "", "body": body})
    elif t == "NgfDocumentCmWidgetStrengthsAndWeaknessesV1":
        sections.append({
            "kind": "strengths",
            "title": d.get("title") or "Strengths and Weaknesses",
            "strengths":  lexical_to_list((d.get("strengths")  or {}).get("value")),
            "weaknesses": lexical_to_list((d.get("weaknesses") or {}).get("value")),
        })
    elif t == "Poe2DocumentUgWidgetEquipmentV1":
        desc = (d.get("descriptionPoeEquipment") or {}).get("value")
        body = lexical_to_text(desc)
        if body:
            sections.append({"kind": "text", "title": d.get("title") or "Equipment notes", "body": body})
    elif t == "Poe2DocumentUgWidgetSkillGemsV1":
        desc = (d.get("descriptionPoeSkillGems") or {}).get("value")
        body = lexical_to_text(desc)
        if body:
            sections.append({"kind": "text", "title": d.get("title") or "Skill notes", "body": body})
    elif t == "Poe2DocumentUgWidgetPassiveTreeV1":
        desc = (d.get("descriptionPoe2PassiveTree") or {}).get("value")
        body = lexical_to_text(desc)
        if body:
            sections.append({"kind": "text", "title": d.get("title") or "Passive tree", "body": body})
    elif t == "Poe2DocumentUgWidgetAtlasTreeV1":
        desc = (d.get("descriptionPoe2AtlasTree") or {}).get("value")
        body = lexical_to_text(desc)
        if body:
            sections.append({"kind": "text", "title": d.get("title") or "Atlas tree", "body": body})
    elif t == "NgfDocumentCmWidgetContentVariantsV1" and ctx is not None:
        for v in d.get("childrenVariants") or []:
            vsec = []
            for cid in v.get("childrenIds") or []:
                child = ctx["by_id"].get(cid)
                if child:
                    add_block(child, vsec, ctx)
            bv = ctx["variants_by_id"].get(v.get("id")) or {}
            gear = variant_equipment(bv)
            if gear:
                vsec.append({"kind": "equipment_real", "title": "Gear", "items": gear})
            skills = variant_skills(bv)
            if skills:
                vsec.append({"kind": "skills_real", "title": "Skill Gems", "groups": skills})
            tree = variant_passive_summary(bv)
            if tree:
                vsec.append(tree)
            ctx["variants_out"].append({
                "id":          v.get("id"),
                "title":       v.get("title") or ("Variant " + str(v.get("id"))),
                "description": lexical_to_text((v.get("description") or {}).get("value")),
                "sections":    vsec,
            })


def _to_webp(url):
    """Mobalytics' CDN serves the same asset under .webp; rewrite any other
    image extension so Qt6 (which lacks AVIF without an extra plugin) can
    render it directly."""
    if not url:
        return ""
    low = url.lower()
    for ext in (".avif", ".png", ".jpg", ".jpeg", ".dds"):
        if low.endswith(ext):
            return url[: -len(ext)] + ".webp"
    return url


def variant_equipment(variant):
    items = []
    eq = variant.get("equipment") or {}
    for key in SLOT_ORDER:
        slot = eq.get(key)
        if not slot:
            continue
        c = slot.get("commonItem") or slot
        if not c or not c.get("name"):
            continue
        mods = [
            x["description"]
            for x in (c.get("explicitDescriptions") or [])
            if x.get("description")
        ]
        items.append({
            "slot":     SLOT_LABELS.get(key, key.title()),
            "name":     c["name"],
            "isUnique": bool(c.get("isUnique")),
            "iconUrl":  _to_webp(c.get("iconURL")),
            "mods":     mods,
        })
    return items


import os.path

_TREE_CACHE_PATH = os.path.expanduser("~/.config/quickshell/poe2/.cache/tree.json")
_TREE_DATA = None


def _load_tree_once():
    """Lazily load the cached PoB tree.json. Returns None if the cache
    isn't built yet (in which case we skip connectivity filtering and
    fall back to the raw combined list)."""
    global _TREE_DATA
    if _TREE_DATA is not None:
        return _TREE_DATA if _TREE_DATA else None
    try:
        with open(_TREE_CACHE_PATH, encoding="utf-8") as f:
            _TREE_DATA = json.load(f)
        return _TREE_DATA
    except (FileNotFoundError, json.JSONDecodeError):
        _TREE_DATA = {}   # sentinel so we don't retry every call
        return None


def _filter_connected(allocated, anchor_ids):
    """Return only the allocated IDs reachable from any anchor_id through
    nodes also present in `allocated` (using PoB tree connections, treated
    as undirected). Falls back to the unfiltered list if the cache is
    missing or the resulting filter would yield zero nodes (defensive)."""
    tree = _load_tree_once()
    if not tree:
        return list(allocated)
    nodes = tree.get("nodes") or {}
    alloc_set = set(allocated)
    if not anchor_ids:
        return list(allocated)
    # Build undirected adjacency restricted to allocated nodes
    adj = {nid: set() for nid in alloc_set}
    for nid in alloc_set:
        n = nodes.get(str(nid))
        if not n:
            continue
        for c in n.get("connections") or []:
            oid = c.get("id")
            if oid in alloc_set:
                adj[nid].add(oid)
                adj[oid].add(nid)
    # Also walk every node in the tree to catch asymmetric edges (PoB stores
    # each edge once — the source could be either endpoint).
    for nid_str, n in nodes.items():
        try:
            nid = int(nid_str)
        except ValueError:
            continue
        if nid not in alloc_set:
            continue
        for c in n.get("connections") or []:
            oid = c.get("id")
            if oid in alloc_set:
                adj[nid].add(oid)
                adj[oid].add(nid)
    # BFS from any anchor
    seen = set()
    stack = [a for a in anchor_ids if a in alloc_set]
    while stack:
        x = stack.pop()
        if x in seen:
            continue
        seen.add(x)
        stack.extend(adj.get(x, set()) - seen)
    if not seen:
        return list(allocated)
    return [a for a in allocated if a in seen]


def variant_passive_summary(variant):
    pt = variant.get("passiveTree") or {}
    main = ((pt.get("mainTree") or {}).get("selectedSlugs")) or []
    ascend = ((pt.get("ascendancyTree") or {}).get("selectedSlugs")) or []
    jewels_raw = pt.get("jewels") or []
    if not main and not ascend and not jewels_raw:
        return None

    # Strip the "node-" prefix and convert to integers for the renderer.
    def to_ints(slugs):
        out = []
        for s in slugs:
            if not isinstance(s, str):
                continue
            num = s.split("-")[-1]
            try:
                out.append(int(num))
            except ValueError:
                pass
        return out

    # attributeNodes are the auto-allocated str/dex/int starting nodes the
    # player gets for free near the class start. They're part of the actual
    # path and must be included so the line drawing doesn't gap.
    attr_nodes = pt.get("attributeNodes") or []
    attr_ids = []
    for a in attr_nodes:
        if isinstance(a, dict):
            ns = a.get("nodeSlug") or ""
            try:
                attr_ids.append(int(ns.split("-")[-1]))
            except ValueError:
                pass

    # Mobalytics only visually highlights mainTree (explicit picks).
    # attributeNodes are auto-allocated +5 stat nodes that satisfy
    # attribute requirements on the path — they're saved in the build
    # data but Mobalytics doesn't draw them as part of the allocated
    # tree. We follow that convention.
    allocated_ids = list(dict.fromkeys(to_ints(main)))
    jewels = []
    for j in jewels_raw:
        if not isinstance(j, dict):
            continue
        slug = j.get("jewelSlug") or ""
        # Slug format e.g. "jewel-fouruniquejewel4-megalomaniac" or
        # "jewel-jewelradiusint" (rare/magic placeholder).
        s = re.sub(r"^jewel-", "", slug)
        if j.get("isUnique"):
            # Strip the variable "fouruniquejewelN" / "newuniqueX" type prefix
            s = re.sub(r"^[a-z]+(unique)?jewel\d+-?", "", s)
            name = s.replace("-", " ").title() or "Unique Jewel"
        elif "radius" in s.lower():
            name = "Jewel (radius)"
        else:
            name = "Jewel"
        jewels.append({
            "name":     name,
            "iconUrl":  _to_webp(j.get("iconURL")),
            "isUnique": bool(j.get("isUnique")),
        })
    return {
        "kind":            "passive_summary",
        "title":           "Passive Tree",
        "mainCount":       len(main),
        "ascendancyCount": len(ascend),
        "jewels":          jewels,
        "allocatedIds":    allocated_ids,
        "ascendancyIds":   to_ints(ascend),
    }


def variant_skills(variant):
    groups = []
    for g in (variant.get("skillGems") or {}).get("gems") or []:
        active = g.get("activeSkill") or {}
        if not active.get("name") and not active.get("gemSlug"):
            continue
        supports = [
            slug_to_name(s.get("gemSlug") or "")
            for s in g.get("subSkills") or []
            if s.get("gemSlug")
        ]
        groups.append({
            "main":     active.get("name") or slug_to_name(active.get("gemSlug") or ""),
            "mainIcon": _to_webp(active.get("iconURL") or active.get("gemIconURL")),
            "supports": [s for s in supports if s],
            "level":    active.get("level") or 0,
        })
    return groups


def flatten(doc, source_url):
    d = doc.get("data") or {}
    content = doc.get("content") or {}
    variants = (d.get("buildVariants") or {}).get("values") or []
    variant = variants[0] if variants else {}

    tags = ((doc.get("tags") or {}).get("data")) or []

    def _tag_by_group(group):
        for t in tags:
            if t.get("groupSlug") == group:
                return t
        return None

    cls_tag    = _tag_by_group("class")
    ascend_tag = _tag_by_group("ascendancy")

    guide = {
        "id":             doc.get("id"),
        "slug":           doc.get("slugifiedName"),
        "url":            source_url,
        "name":           d.get("name") or doc.get("slugifiedName") or "Sin título",
        "author":         ((doc.get("author") or {}).get("displayName")
                           or (doc.get("author") or {}).get("username")
                           or (doc.get("author") or {}).get("name")
                           or "Anónimo"),
        "updatedAt":      doc.get("updatedAt") or doc.get("firstPublishedAt") or "",
        "coverImage":     d.get("backgroundImage") or "",
        "pobCode":        d.get("pobCode") or "",
        "charClass":      (cls_tag or {}).get("name") or "Otros",
        "classIcon":      _to_webp((cls_tag or {}).get("imageUrl")),
        "ascendancy":     (ascend_tag or {}).get("name") or "",
        "ascendancyIcon": _to_webp((ascend_tag or {}).get("imageUrl")),
        "sections":       [],
        "variants":       [],
    }

    by_id = content_index(content)
    ctx = {
        "by_id":           by_id,
        "variants_by_id":  {v.get("id"): v for v in variants if v.get("id") is not None},
        "variants_out":    guide["variants"],
    }
    if "root" in by_id:
        walk_content(by_id, "root", guide["sections"], ctx)
    else:
        for block in by_id.values():
            add_block(block, guide["sections"], ctx)

    # Fallback: if no variant tabs were found, emit first variant's content
    # as a synthetic single-tab so the UI still has gear/skills.
    if not guide["variants"] and variant:
        fallback = []
        gear = variant_equipment(variant)
        if gear:
            fallback.append({"kind": "equipment_real", "title": "Gear", "items": gear})
        skills = variant_skills(variant)
        if skills:
            fallback.append({"kind": "skills_real", "title": "Skill Gems", "groups": skills})
        if fallback:
            guide["variants"].append({
                "id": variant.get("id") or "default",
                "title": "Default",
                "description": "",
                "sections": fallback,
            })

    return guide


def _download_dirs():
    dirs = []
    try:
        import subprocess
        d = subprocess.run(["xdg-user-dir", "DOWNLOAD"], capture_output=True,
                           text=True, timeout=3).stdout.strip()
        if d:
            dirs.append(d)
    except Exception:
        pass
    for d in ("~/Descargas", "~/Downloads"):
        d = os.path.expanduser(d)
        if d not in dirs:
            dirs.append(d)
    return [d for d in dirs if os.path.isdir(d)]


def find_saved_page(slug):
    """Busca en Descargas una página de Mobalytics guardada con Ctrl+S que
    contenga esa build (la más reciente)."""
    found = []
    for d in _download_dirs():
        for name in os.listdir(d):
            if not name.lower().endswith((".html", ".htm")):
                continue
            path = os.path.join(d, name)
            try:
                with open(path, encoding="utf-8", errors="replace") as f:
                    html = f.read()
            except OSError:
                continue
            if "__PRELOADED_STATE__" in html and (not slug or slug in html):
                found.append((os.path.getmtime(path), html))
    found.sort(reverse=True)
    return found[0][1] if found else None


SAVE_HELP = ("Mobalytics bloquea la descarga directa (Cloudflare). Abre la build "
             "en tu navegador, guárdala con Ctrl+S en Descargas y vuelve a pulsar "
             "Importar con la misma URL.")



# ── Textos de una página guardada (DOM renderizado de Mobalytics) ──────────
SKIP_WIDGETS = {
    "comments", "featured builds", "become a creator", "table of contents",
    "live seasonal characters", "video guide", "build planner export",
    "path of building code", "build variants",
}
SECTION_TITLES = {
    "equipment": "Notas de equipo", "skill gems": "Notas de gemas",
    "passive tree": "Notas del árbol",
}


def dom_sections(html):
    from html.parser import HTMLParser

    class P(HTMLParser):
        def __init__(self):
            super().__init__(convert_charrefs=True)
            self.widgets = []          # [{title, lex: [str], all: [str]}]
            self.cur = None
            self.in_h2 = False
            self.lex_depth = 0         # >0 dentro de un editor Lexical
            self.skip = 0              # dentro de <script>/<style>/<button>
            self.buf = None

        def handle_starttag(self, tag, attrs):
            a = dict(attrs)
            if "data-widgetid" in a:
                self.cur = {"title": "", "lex": [], "all": []}
                self.widgets.append(self.cur)
            if tag in ("script", "style", "button"):
                self.skip += 1
            if self.cur is None:
                return
            if tag == "h2" and not self.cur["title"]:
                self.in_h2 = True
            if tag == "div":
                if self.lex_depth:
                    self.lex_depth += 1
                elif a.get("data-lexical-editor") == "true":
                    self.lex_depth = 1
                    self.buf = []
            if self.lex_depth:
                if tag in ("p", "h1", "h2", "h3", "h4", "h5", "h6", "br"):
                    self.buf.append("\n")
                elif tag == "li":
                    self.buf.append("\n• ")
            elif tag in ("p", "li", "h3", "h4", "div", "span"):
                self.cur["all"].append("\n")

        def handle_startendtag(self, tag, attrs):
            if self.lex_depth and tag == "br":
                self.buf.append("\n")

        def handle_endtag(self, tag):
            if tag in ("script", "style", "button") and self.skip:
                self.skip -= 1
            if tag == "h2":
                self.in_h2 = False
            if tag == "div" and self.lex_depth:
                self.lex_depth -= 1
                if self.lex_depth == 0 and self.cur is not None:
                    self.cur["lex"].append("".join(self.buf))
                    self.buf = None
            if self.lex_depth and tag in ("p", "h1", "h2", "h3", "h4", "h5", "h6", "li"):
                self.buf.append("\n")

        def handle_data(self, data):
            if self.skip or self.cur is None:
                return
            if self.in_h2:
                self.cur["title"] += data
            elif self.lex_depth:
                self.buf.append(data)
            else:
                self.cur["all"].append(data)

    def tidy(text):
        lines = [re.sub(r"[ \t\u00a0]+", " ", l).strip() for l in text.split("\n")]
        out = []
        for l in lines:
            if l == "•":
                continue
            if not l and (not out or not out[-1]):
                continue
            out.append(l)
        return "\n".join(out).strip()

    p = P()
    p.feed(html)
    sections = []
    for w in p.widgets:
        title = w["title"].strip()
        key = title.lower()
        if not title or key in SKIP_WIDGETS:
            continue
        body = tidy("\n\n".join(w["lex"]))
        if not body and key.startswith("strengths"):
            # Puntos fuertes/débiles: texto plano del widget, sin el título
            raw = tidy("".join(w["all"]))
            body = "\n".join(raw.split("\n")[1:]).strip()
        if body:
            sections.append({"kind": "text",
                             "title": SECTION_TITLES.get(key, title),
                             "body": body})
    return sections


def guide_from_pob_input(html, url):
    import html as htmlmod
    import importlib.util
    codes = re.findall(r'<input[^>]*id="poe2PobCode"[^>]*value="([^"]+)"', html) + \
            re.findall(r'<input[^>]*value="([^"]+)"[^>]*id="poe2PobCode"', html)
    if not codes:
        raise RuntimeError("La página guardada no contiene la build ni su código PoB")
    here = os.path.dirname(os.path.abspath(__file__))
    spec = importlib.util.spec_from_file_location("pob_extract", os.path.join(here, "pob-extract.py"))
    pob = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(pob)
    code = htmlmod.unescape(codes[0])
    guide = pob.build_guide(pob.decode(code), code, url)
    m = re.search(r"<title>(.*?)</title>", html, re.S)
    if m:
        title = htmlmod.unescape(m.group(1)).strip()
        title = re.sub(r"\s+-\s+PoE 2 .*$", "", title)
        if title:
            guide["name"] = title
    guide["author"] = "Mobalytics (código PoB)"
    try:
        guide["sections"] = dom_sections(html) + guide.get("sections", [])
    except Exception as e:
        sys.stderr.write(f"aviso: no se pudieron leer los textos ({e})\n")
    if url:
        slug = url.rstrip("/").split("/")[-1].split("?")[0]
        guide["id"] = "mob-" + slug
        guide["slug"] = slug
    return guide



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
        sys.stderr.write("usage: mob-extract.py <url | página .html guardada>\n")
        return 1
    arg = sys.argv[1]
    try:
        if os.path.isfile(arg):
            url = ""
            with open(arg, encoding="utf-8", errors="replace") as f:
                html = f.read()
        else:
            url = arg
            if "mobalytics.gg" not in url or "/builds/" not in url:
                sys.stderr.write("URL must be a mobalytics.gg/...build URL\n")
                return 1
            slug = url.rstrip("/").split("/")[-1].split("?")[0]
            # Primero una página guardada; si no hay, se intenta descargar.
            html = find_saved_page(slug)
            if html is None:
                try:
                    html = fetch(url)
                except urllib.error.HTTPError as e:
                    if e.code in (403, 503):
                        sys.stderr.write(SAVE_HELP + "\n")
                        return 1
                    raise
                if "__PRELOADED_STATE__" not in html:
                    sys.stderr.write(SAVE_HELP + "\n")
                    return 1
        try:
            state = extract_state(html)
            doc   = find_document(state)
        except RuntimeError:
            # Página guardada con Ctrl+S: el estado embebido no trae la build,
            # pero el HTML renderizado sí incluye su código de Path of Building.
            guide = guide_from_pob_input(html, url)
            sys.stdout.write(json.dumps(_restructure(guide), ensure_ascii=True))
            return 0
        if not url:
            url = "https://mobalytics.gg/poe-2/builds/" + (doc.get("slugifiedName") or "")
        guide = flatten(doc, url)
        # ensure_ascii=True: escape non-ASCII as \uXXXX so Quickshell's
        # StdioCollector doesn't misread UTF-8 bytes as Latin-1.
        sys.stdout.write(json.dumps(_restructure(guide), ensure_ascii=True))
        return 0
    except Exception as e:
        sys.stderr.write(f"{type(e).__name__}: {e}\n")
        return 1


if __name__ == "__main__":
    sys.exit(main())
