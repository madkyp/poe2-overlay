.pragma library

var SECTIONS = [
    {
        title: "Calidad",
        color: "#7aaa6a",
        orbs: [
            {
                name: "Blacksmith's Whetstone",
                applies: "Arma marcial",
                effect: "Mejora la calidad de un arma marcial. Máximo 20%.",
                tip: "Aplica antes de subir de rareza para aprovechar el bonus máximo."
            },
            {
                name: "Arcanist's Etcher",
                applies: "Varita, Bastón, Cetro",
                effect: "Mejora la calidad de una varita, bastón o cetro. Máximo 20%.",
                tip: "Equivalente al Whetstone pero para armas de lanzador."
            },
            {
                name: "Armourer's Scrap",
                applies: "Armadura",
                effect: "Mejora la calidad de una armadura. Máximo 20%.",
                tip: "Aplica antes de subir de rareza."
            },
            {
                name: "Glassblower's Bauble",
                applies: "Flask",
                effect: "Mejora la calidad de un flask. Máximo 20%.",
                tip: ""
            },
            {
                name: "Gemcutter's Prism",
                applies: "Gema de habilidad",
                effect: "Mejora la calidad de una gema de habilidad.",
                tip: "Mayor calidad en gemas suele aumentar el efecto base de la habilidad."
            },
            {
                name: "Vaal Infusers (4 tipos)",
                applies: "Item con 20%+ calidad",
                effect: "Sube la calidad hasta un 10% por encima del máximo, con probabilidad de corromper el item. Hay 4 variantes: Armourer's (armadura), Blacksmith's (armas marciales), Arcanist's (varita/bastón/cetro), Catalysing (joyería). Requieren ya 20% de calidad.",
                tip: "Solo úsalo si el item ya está bien crafteado — la corrupción es irreversible."
            }
        ]
    },
    {
        title: "Cambio de rareza",
        color: "#aaa06a",
        orbs: [
            {
                name: "Orb of Transmutation",
                applies: "Normal",
                effect: "Convierte un item Normal en Magic con 1 modificador aleatorio.",
                tip: "En 0.5 (Runes of Aldur) son notablemente más raras que antes."
            },
            {
                name: "Orb of Augmentation",
                applies: "Magic",
                effect: "Añade un nuevo modificador aleatorio a un item Magic.",
                tip: "Úsalo cuando el Magic tiene solo 1 mod y quieres intentar conseguir el segundo. En 0.5 son más raras; las versiones Greater caen desde el Acto 4 con nivel mín. de mod 44."
            },
            {
                name: "Regal Orb",
                applies: "Magic",
                effect: "Convierte un item Magic en Rare.",
                tip: "Úsalo cuando tengas los mods Magic que buscas y quieras subir a Rare."
            },
            {
                name: "Orb of Alchemy",
                applies: "Normal",
                effect: "Convierte un item Normal en Rare con 4 modificadores aleatorios.",
                tip: "Rápido pero sin control sobre los mods."
            },
            {
                name: "Orb of Chance",
                applies: "Normal",
                effect: "Convierte un item Normal en Unique de forma impredecible, o lo destruye.",
                tip: "Úsalo en bases específicas cuando buscas un Unique concreto. Alto riesgo."
            }
        ]
    },
    {
        title: "Modificación de mods",
        color: "#6a9aaa",
        orbs: [
            {
                name: "Chaos Orb",
                applies: "Rare",
                effect: "Elimina un modificador aleatorio del item y añade uno nuevo aleatorio. Solo cambia 1 mod, no rerollea todo.",
                tip: "⚠ Diferente a PoE1. No rerollea todos los mods, solo sustituye uno. Más quirúrgico."
            },
            {
                name: "Exalted Orb",
                applies: "Rare",
                effect: "Añade 1 nuevo modificador aleatorio a un item Rare.",
                tip: "Úsalo solo cuando el item ya tiene los mods base que buscas."
            },
            {
                name: "Orb of Annulment",
                applies: "Magic / Rare",
                effect: "Elimina 1 modificador aleatorio del item.",
                tip: "Alto riesgo. Úsalo si el item tiene un mod malo que quieres intentar borrar."
            },
            {
                name: "Divine Orb",
                applies: "Magic / Rare / Unique",
                effect: "Rerollea los valores numéricos de todos los mods del item. Los tipos de mod no cambian.",
                tip: "Para maximizar valores una vez tienes los mods que quieres."
            },
            {
                name: "Fracturing Orb",
                applies: "Rare con al menos 4 mods fracturables",
                effect: "Fractura un modificador aleatorio del item bloqueándolo en su lugar. El mod fracturado no puede ser cambiado. En 1.0 exige 4 mods *fracturables* (antes bastaban 4 mods cualesquiera).",
                tip: "Úsalo cuando tienes el mod más importante que quieres conservar pase lo que pase."
            },
            {
                name: "Hinekora's Lock",
                applies: "Cualquier item",
                effect: "Permite prever el resultado del siguiente orbe que uses en el item. Modificar el item de cualquier forma elimina la previsión.",
                tip: "Planifica antes de usar un orbe caro. Si el resultado previsto no convence, no uses el orbe."
            }
        ]
    },
    {
        title: "Essences",
        color: "#9a6aaa",
        orbs: [
            {
                name: "Lesser / Essence / Greater",
                applies: "Magic",
                effect: "Sube un item Magic a Rare añadiendo un modificador garantizado según el tipo de Essence (Body → Vida, Mind → Mana, Haste → Attack Speed, Alacrity → Cast Speed, Sorcery → Spell Damage, Abrasion → daño Físico, Insulation/Thawing/Grounding → resistencias...).",
                tip: "Flujo típico: base Normal → Transmutation (y Augmentation) → Essence. Los mods Magic que ya tenías se conservan."
            },
            {
                name: "Perfect Essence",
                applies: "Rare",
                effect: "Elimina un modificador aleatorio y añade uno garantizado, normalmente distinto al de los tiers bajos (p.ej. Perfect Body: % increased maximum Life en pecho; Perfect Sorcery: +Level of all Spell Skills).",
                tip: "Combínala con Omen of Sinistral/Dextral Crystallisation para que solo borre prefijo o sufijo."
            },
            {
                name: "Essences corruptas (Hysteria, Delirium, Horror, Insanity, Abyss, Breach)",
                applies: "Rare",
                effect: "Igual que la Perfect: quitan un mod aleatorio y añaden uno especial. Hysteria: +1 Minion Skills en casco, 30% Movement Speed en botas. Delirium: Notable aleatorio en pecho. Abyss: Mark of the Abyssal Lord. Breach: mod Fractured Crafted en joyería.",
                tip: "Hysteria cambia de mod según el slot — mira la descripción antes de usarla."
            }
        ]
    },
    {
        title: "Corrupción y Vaal",
        color: "#aa4a4a",
        orbs: [
            {
                name: "Vaal Orb",
                applies: "Cualquier item",
                effect: "Corrompe el item aplicando un efecto aleatorio e impredecible. El item no puede modificarse más.",
                tip: "Irreversible. Solo corrompe items cuando ya son casi perfectos."
            },
            {
                name: "Vaal Cultivation Orb",
                applies: "Unique Vaal corrompido / Unique normal",
                effect: "En Uniques Vaal corrompidos: reemplaza hasta 2 modificadores. En otros Uniques: los convierte en un Unique corrompido de la misma clase de item.",
                tip: "Útil para mejorar Uniques Vaal o transformar Uniques normales en variantes corrompidas."
            },
            {
                name: "Architect's Orb",
                applies: "Equipo o Joya corrompidos",
                effect: "Modifica un item corrompido de forma impredecible, o lo destruye.",
                tip: "Segunda oportunidad para un item ya corrompido — solo si puedes asumir perderlo."
            },
            {
                name: "Vaal Siphoner",
                applies: "Joyería Rare corrompida",
                effect: "Añade un umbral de muertes al item. Al cumplirlo, absorbe un modificador aleatorio y mejora los valores numéricos de los demás.",
                tip: "Úsalo en joyería cuyo mod más flojo no te importe perder."
            },
            {
                name: "Orbs of Sacrifice (Yaomac's / Kopec's / Kamasa's / Yugul's)",
                applies: "Rare con Corruption Enchantment",
                effect: "Mejoran el Corruption Enchantment del item y eliminan un modificador aleatorio. Cada una es para un tipo: Yaomac's → arma o carcaj, Kopec's → armadura, Kamasa's → amuleto/anillo/cinturón, Yugul's → joya.",
                tip: "El mod eliminado es aleatorio: mejor en items con un enchant corrupto bueno y algún mod prescindible."
            },
            {
                name: "Crystallised Corruption",
                applies: "Gema de habilidad corrompida",
                effect: "Modifica una gema corrompida de forma impredecible, o la destruye.",
                tip: "Solo en gemas que puedas reponer."
            },
            {
                name: "Ancient Infuser",
                applies: "Tablet",
                effect: "Modifica una Tablet de forma impredecible y la corrompe.",
                tip: ""
            }
        ]
    },
    {
        title: "Desecramiento (Abyss)",
        color: "#8a7a5a",
        orbs: [
            {
                name: "Collarbone (Ancient / Gnawed / Preserved)",
                applies: "Amuleto, Anillo o Cinturón Rare",
                effect: "Desecra el item. Ancient = efecto más fuerte, Preserved = más débil.",
                tip: "El desecramiento añade mods Abyss especiales al item."
            },
            {
                name: "Jawbone (Ancient / Gnawed / Preserved)",
                applies: "Arma o Carcaj Rare",
                effect: "Desecra el arma o carcaj.",
                tip: ""
            },
            {
                name: "Rib (Ancient / Gnawed / Preserved)",
                applies: "Armadura Rare",
                effect: "Desecra la armadura.",
                tip: ""
            },
            {
                name: "Preserved Cranium",
                applies: "Joya Rare",
                effect: "Desecra una joya Rare.",
                tip: ""
            },
            {
                name: "Preserved Vertebrae",
                applies: "Waystone Rare",
                effect: "Desecra un Waystone Rare.",
                tip: ""
            }
        ]
    },
    {
        title: "Sockets de gema",
        color: "#6a7aaa",
        orbs: [
            {
                name: "Artificer's Orb",
                applies: "Arma marcial o Armadura",
                effect: "Añade un socket al item para colocar Runes o Soul Cores.",
                tip: "Necesario para equipar Runes. Los sockets se pueden rellenar y vaciar libremente."
            },
            {
                name: "Lesser Jeweller's Orb",
                applies: "Gema de habilidad",
                effect: "Establece la gema con 3 sockets de soporte.",
                tip: ""
            },
            {
                name: "Greater Jeweller's Orb",
                applies: "Gema de habilidad",
                effect: "Establece la gema con 4 sockets de soporte.",
                tip: ""
            },
            {
                name: "Perfect Jeweller's Orb",
                applies: "Gema de habilidad",
                effect: "Establece la gema con 5 sockets de soporte (máximo).",
                tip: "Muy caro. Guárdalo para gemas principales de tu build."
            }
        ]
    },
    {
        title: "Omens (Ritual)",
        color: "#c4903a",
        orbs: [
            {
                name: "Omen of Whittling",
                applies: "Chaos Orb",
                effect: "El siguiente Chaos Orb quita el mod de menor nivel.",
                tip: "Para borrar el mod más flojo sin tocar los buenos."
            },
            {
                name: "Omen of Sinistral / Dextral Erasure",
                applies: "Chaos Orb",
                effect: "El siguiente Chaos Orb solo quita prefijos / solo sufijos.",
                tip: ""
            },
            {
                name: "Omen of Sinistral / Dextral Annulment",
                applies: "Orb of Annulment",
                effect: "El siguiente Annulment solo quita prefijos / solo sufijos.",
                tip: ""
            },
            {
                name: "Omen of Greater Annulment",
                applies: "Orb of Annulment",
                effect: "El siguiente Annulment quita dos mods.",
                tip: ""
            },
            {
                name: "Omen of Light",
                applies: "Orb of Annulment",
                effect: "El siguiente Annulment solo quita mods Desecrated.",
                tip: ""
            },
            {
                name: "Omen of Sinistral / Dextral Exaltation",
                applies: "Exalted Orb",
                effect: "El siguiente Exalted solo añade prefijo / solo sufijo.",
                tip: "El omen más usado para controlar huecos."
            },
            {
                name: "Omen of Greater Exaltation",
                applies: "Exalted Orb",
                effect: "El siguiente Exalted añade dos mods aleatorios.",
                tip: ""
            },
            {
                name: "Omen of Homogenising Exaltation",
                applies: "Exalted Orb",
                effect: "Añade un mod del mismo tipo que uno ya existente.",
                tip: ""
            },
            {
                name: "Omen of Catalysing Exaltation",
                applies: "Exalted Orb",
                effect: "Consume toda la calidad de Catalyst para favorecer ese tipo de mod.",
                tip: "Combínalo con Catalysts en anillos y amuletos."
            },
            {
                name: "Omen of Sinistral / Dextral Coronation",
                applies: "Regal Orb",
                effect: "El siguiente Regal solo añade prefijo / solo sufijo.",
                tip: ""
            },
            {
                name: "Omen of Homogenising Coronation",
                applies: "Regal Orb",
                effect: "Añade un mod del mismo tipo que uno ya existente.",
                tip: ""
            },
            {
                name: "Omen of Sinistral / Dextral Alchemy",
                applies: "Orb of Alchemy",
                effect: "El Alchemy sale con el máximo de prefijos / de sufijos.",
                tip: ""
            },
            {
                name: "Omen of Sinistral / Dextral Crystallisation",
                applies: "Perfect / corrupted Essence",
                effect: "La siguiente Essence Perfect o corrupta solo quita prefijos / solo sufijos.",
                tip: "Clave para usar Hysteria sin perder el mod bueno."
            },
            {
                name: "Omen of the Blessed",
                applies: "Divine Orb",
                effect: "El siguiente Divine solo rerollea los Implicits.",
                tip: ""
            },
            {
                name: "Omen of Sanctification",
                applies: "Divine Orb",
                effect: "El siguiente Divine sobre un Rare lo Santifica.",
                tip: ""
            },
            {
                name: "Omen of Chance / of the Ancients",
                applies: "Orb of Chance",
                effect: "Chance: no destruye el item. Ancients: lo convierte en un Unique aleatorio de la misma clase.",
                tip: ""
            },
            {
                name: "Omen of Abyssal Echoes",
                applies: "Revelar Desecrated",
                effect: "Un reroll de las 3 opciones al revelar.",
                tip: ""
            },
            {
                name: "Omen of Sinistral / Dextral Necromancy",
                applies: "Abyssal Bone",
                effect: "El hueso solo añade prefijo / solo sufijo.",
                tip: ""
            },
            {
                name: "Omen of the Sovereign / Liege / Blackblooded",
                applies: "Abyssal Bone (arma/joyería)",
                effect: "Garantiza un mod de Ulaman / Amanamu / Kurgal.",
                tip: ""
            },
            {
                name: "Omen of Putrefaction",
                applies: "Abyssal Bone",
                effect: "Sustituye todos los mods por hasta 6 ocultos y corrompe el item.",
                tip: "Todo o nada."
            },
            {
                name: "Omen of Chaotic Rarity / Quantity / Monsters / Effectiveness",
                applies: "Chaos Orb sobre Waystone",
                effect: "Rehace todos los mods del Waystone sin los de ese tipo.",
                tip: ""
            }
        ]
    },
    {
        title: "Catalysts (Breach)",
        color: "#3aaa8a",
        orbs: [
            {
                name: "Flesh Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Vida. Sustituye cualquier otro tipo de calidad.",
                tip: "Para cerrar vida en anillos/amuletos."
            },
            {
                name: "Neural Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Mana. Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Carapace Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Armour, Evasion y Energy Shield. Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Uul-Netol's Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de daño Físico. Sustituye cualquier otro tipo de calidad.",
                tip: "Builds de ataque físico."
            },
            {
                name: "Xoph's Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Fuego (daño y resistencia). Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Tul's Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Frío (daño y resistencia). Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Esh's Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Rayo (daño y resistencia). Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Chayula's Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Caos. Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Reaver Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Ataque. Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Sibilant Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Hechizos (caster). Sustituye cualquier otro tipo de calidad.",
                tip: "Para amuletos de caster."
            },
            {
                name: "Skittering Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Velocidad. Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Adaptive Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Atributos (STR/DEX/INT). Sustituye cualquier otro tipo de calidad.",
                tip: ""
            },
            {
                name: "Necrotic Catalyst",
                applies: "Anillo / Amuleto",
                effect: "Añade calidad que potencia los mods de Minions. Sustituye cualquier otro tipo de calidad.",
                tip: "Builds de minions."
            },
            {
                name: "Refined … Catalyst (13 tipos)",
                applies: "Joyas (Jewels)",
                effect: "Misma idea que los anteriores pero para Jewels: Refined Flesh, Refined Xoph's, etc.",
                tip: "Omen of Catalysing Exaltation: el siguiente Exalted consume la calidad de Catalyst para favorecer ese tipo de mod."
            }
        ]
    },
    {
        title: "Runeforging y Runas",
        color: "#5a8aca",
        orbs: [
            {
                name: "Verisium (Runeforging)",
                applies: "Armadura / armas de lanzador",
                effect: "Vino con la liga Runes of Aldur (0.5) y desde 0.5.5 es parte del juego base. Gastas Verisium para añadir Runic Ward (defensa) a tus armaduras: por debajo de nivel 55 la armadura gana Runic Ward sin penalización; las de nivel alto cambian parte de su defensa base por Runic Ward. También hay Runeforging de armas (Staves/Wands/Foci).",
                tip: "Runic Ward se activa al llegar a 1 de vida y absorbe daño mientras dura — una capa extra de supervivencia. Precios de Verisium en la categoría Verisium de Economía."
            },
            {
                name: "Runas especiales",
                applies: "Sockets de Rune",
                effect: "Ancient Runes (efectos especiales según el tipo de arma), Runic Ward Runes (ligadas a Runic Ward) y runas de Augment/meta-crafting que, en vez de un bonus fijo, añaden una línea de modificador nueva al item.",
                tip: "Cadigan's Epiphany convierte todos los sockets de Rune del item en un único socket de Joya."
            },
            {
                name: "Aldur's Legacy",
                applies: "Unique Kalguuran o Ezomyte",
                effect: "Destruye el Unique y forja una runa que hereda parte de sus mods. En 1.0 hay 7 runas Legacy nuevas, y las runas Legacy son Socket-Bound: no se pueden poner en el mismo Unique del que salieron ni en los Runic Meridian Tattoos del Martial Artist.",
                tip: "Si tenías runas Legacy tatuadas como Martial Artist, se recuperan con el comando /reclaimsocketboundtattooedrunes."
            }
        ]
    },
    {
        title: "Conquerors of Wraeclast (1.0) — Reforging Bench",
        color: "#b04040",
        orbs: [
            {
                name: "Forgemark (Crimson Iron / Scarlet Hide / Vermilion Gold)",
                applies: "Rare — Iron: arma/carcaj · Hide: armadura/cinturón · Gold: amuleto/anillo",
                effect: "Marca el modificador que elijas; al reforjar en el Reforging Bench se sustituye por un modificador aleatorio que queda Fractured (bloqueado aunque sigas crafteando). Varios materiales marcan varios mods. Un item ya reforjado no se puede volver a reforjar.",
                tip: "Los materiales básicos solo valen hasta item level 64: guarda tus buenas bases de nivel 65+ para los tiers superiores."
            },
            {
                name: "Forgemark Greater (Sanguine Iron / Incurable Hide / Auric Gold) y Raw Bloodstone",
                applies: "Mismos slots · Raw Bloodstone: Joyas",
                effect: "Versión de tier superior (caen a partir de nivel 65). Raw Bloodstone es el Forgemark para joyas.",
                tip: ""
            },
            {
                name: "Forgemark Perfect (Sovereign Iron / Undying Hide / Eternal Gold)",
                applies: "Mismos slots",
                effect: "El tier más alto (caen a partir de nivel 75).",
                tip: "Úsalos en bases de item level alto donde el mod fracturado puede salir en su mejor tier."
            },
            {
                name: "Forgemark de mejora (Crimson Copper / Crimson Leather / Crimson Silver)",
                applies: "Copper: arma/carcaj · Leather: armadura/cinturón · Silver: amuleto/anillo",
                effect: "En vez de cambiar el mod marcado, sube su tier en el Reforging Bench.",
                tip: "Ideal para mejorar un mod que ya te gusta sin arriesgarlo."
            },
            {
                name: "Bloodvials (Komaki / Eldra / Rithva / Sevira)",
                applies: "Sufijo — Komaki: arma · Eldra: armadura · Rithva: amuleto/anillo · Sevira: amuleto/cinturón",
                effect: "Ponen un Bloodmark en el sufijo que elijas: al reforjar, el item puede sacar modificadores de la reserva del linaje (bloodline). Para mods de nivel alto (65+).",
                tip: "Salen de los encuentros de endgame de la liga. Precios en la categoría Forgemarks de Economía."
            }
        ]
    },
    {
        title: "Soul Cores",
        color: "#4a6a9a",
        orbs: [
            {
                name: "Soul Core",
                applies: "Socket de Rune/Augment (arma, armadura, casco, guantes, botas, escudo/foco)",
                effect: "Socketable mucho más potente que una Rune normal: bonus fuertes y a menudo build-defining (escalado de ailments, crítico, generación de cargas, penetración, conversión de daño, resistencias, recoup...). El efecto cambia según si se coloca en arma o en armadura.",
                tip: "Se obtienen sobre todo del Trial of Chaos (Inscribed Ultimatums) — mínimo 1 garantizada por run, más en Ultimatums de nivel alto; las rondas 4, 7 y 10 siempre ofrecen una como recompensa."
            },
            {
                name: "Core Destabiliser",
                applies: "Soul Core",
                effect: "Intenta mejorar una Soul Core a Ancient Soul Core (mucho más fuerte). Riesgo real de destruir la Soul Core en el intento.",
                tip: "Se encuentra en el Templo de Atziri. Solo puedes llevar un Ancient Augment por personaje — Ancient Soul Core y Abyssal Eye son mutuamente excluyentes."
            },
            {
                name: "Orb of Extraction",
                applies: "Item con Soul Core socketeada",
                effect: "Recupera la Soul Core de un item, destruyendo el item en el proceso.",
                tip: "Útil para recuperar una Soul Core cara antes de descartar o reemplazar el item que la lleva."
            }
        ]
    }
]
