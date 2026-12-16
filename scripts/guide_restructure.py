"""Reparte los textos generales de una guía importada entre sus pestañas.

Los bloques cuyo título nombra una pestaña ("ACT 2 SKILL USAGE:",
"ENDGAME – SPARK SWAP:", "CAST ON ELEMENTAL AILMENT COMET:"...) se mueven a
esa pestaña, junto a la parte a la que se refieren (equipo, gemas, árbol).
Lo que no nombra a ninguna pestaña se queda en la parte general.

Uso como script: guide_restructure.py <archivo.json>  (lista de guías o una
guía) → reescribe el archivo en su sitio.
"""

import json
import re
import sys

STOP = {"endgame", "setup", "swap", "act", "acts", "build", "the", "of", "and",
        "a", "to", "early", "late", "variant", "version", "-", "–"}
# Sección de origen → tipo de sección junto a la que va en la pestaña
ANCHOR = {
    "notas de equipo": "equipment_real", "equipment": "equipment_real",
    "notas de gemas": "skills_real", "skill gems": "skills_real",
    "notas del árbol": "passive_summary", "passive tree": "passive_summary",
}


VERSION = 2


def _is_heading(line):
    t = line.strip().rstrip(":").strip()
    if not t or len(t) > 70 or not re.search(r"[A-Z]", t):
        return False
    letters = re.sub(r"[^A-Za-zÀ-ÿ]", "", t)
    return len(letters) >= 3 and letters.upper() == letters


def _tokens(s):
    return {w for w in re.findall(r"[a-z0-9]+", s.lower()) if w not in STOP}


def _target(heading, variants):
    """Índice de la pestaña a la que se refiere un título, o None."""
    h = heading.lower()
    m = re.search(r"\bact\s*(\d+)\b", h)
    if m:
        for i, v in enumerate(variants):
            if re.search(r"\bact\s*" + m.group(1) + r"\b", (v.get("title") or "").lower()):
                return i
        return None
    htoks = _tokens(heading)
    best, best_score, tie = None, 0, False
    for i, v in enumerate(variants):
        title = (v.get("title") or "").lower()
        if re.search(r"\bact\s*\d+\b", title):
            continue
        vt = _tokens(title)
        score = len(vt & htoks)
        if score > best_score:
            best, best_score, tie = i, score, False
        elif score and score == best_score:
            tie = True
    return None if tie or best_score == 0 else best


def _split_blocks(body):
    """[(título o "", texto del bloque)] partiendo en las líneas de título."""
    blocks, head, cur = [], "", []
    for line in body.split("\n"):
        if _is_heading(line):
            if head or "".join(cur).strip():
                blocks.append((head, "\n".join(cur).strip()))
            head, cur = line.strip(), []
        else:
            cur.append(line)
    if head or "".join(cur).strip():
        blocks.append((head, "\n".join(cur).strip()))
    return blocks


def restructure(guide):
    if (guide.get("restructured") or 0) >= VERSION:
        return guide
    variants = guide.get("variants") or []
    if guide.get("restructured"):
        # Versión anterior ya repartida: solo falta la pestaña General
        return _general_tab(guide)
    if len(variants) < 2:
        guide["restructured"] = VERSION
        return guide
    moved = {}          # (índice pestaña, título sección) → [texto]
    general = []
    for sec in guide.get("sections") or []:
        if sec.get("kind") != "text" or not sec.get("body"):
            general.append(sec)
            continue
        keep = []
        for head, text in _split_blocks(sec["body"]):
            idx = _target(head, variants) if head else None
            chunk = (head + "\n" + text).strip() if head else text
            if idx is None:
                keep.append(chunk)
            else:
                moved.setdefault((idx, sec.get("title") or ""), []).append(chunk)
        if keep:
            general.append(dict(sec, body="\n\n".join(keep)))
    for (idx, title), chunks in moved.items():
        v = variants[idx]
        secs = v.setdefault("sections", [])
        new = {"kind": "text", "title": title, "body": "\n\n".join(chunks)}
        anchor = ANCHOR.get(title.lower())
        pos = 0
        if anchor:
            for j, s in enumerate(secs):
                if s.get("kind") == anchor:
                    pos = j
                    break
        secs.insert(pos, new)
    guide["sections"] = general
    return _general_tab(guide)


def _general_tab(guide):
    """Los textos generales van a una primera pestaña "General" para que las
    pestañas queden arriba y no debajo de una pared de texto."""
    general = guide.get("sections") or []
    variants = guide.get("variants") or []
    if general and variants and variants[0].get("id") != "general":
        variants.insert(0, {"id": "general", "title": "General",
                            "description": "", "sections": general})
        guide["sections"] = []
    guide["restructured"] = VERSION
    return guide


def main():
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if isinstance(data, list):
        data = [restructure(g) for g in data]
    else:
        data = restructure(data)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=True)


if __name__ == "__main__":
    main()
