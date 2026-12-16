.pragma library

// Guías de crafteo para PoE2 1.0 (Conquerors of Wraeclast).
// Datos contrastados con poe2db.tw (Essences, Catalysts, Omens, bases, Charms, Liquid Emotions).
// Regla clave en PoE2: las Essences Lesser/normal/Greater suben Magic → Rare; las Perfect y
// las corruptas (Hysteria, Delirium...) actúan sobre un Rare quitando un mod aleatorio.

var GUIDES = [
    {
        id: "reading_items",
        title: "Cómo leer un item: Tiers y Prefijos/Sufijos",
        category: "Fundamentos",
        categoryColor: "#6a9aaa",
        difficulty: "Beginner",
        summary: "Entiende si un mod es bueno o malo, qué es T1, y cómo distinguir prefijos de sufijos.",
        sections: [
            {
                heading: "Prefijos y Sufijos",
                content: "Un item Rare puede tener hasta 6 mods explícitos: 3 Prefijos y 3 Sufijos. Saber de qué tipo es cada mod es crítico: si tienes 3 prefijos llenos, un Exalted Orb solo puede añadir sufijos. Pulsa Alt sobre el item en el juego para ver qué es cada mod y su tier.",
                steps: [],
                tips: [
                    "Prefijos típicos: Vida, Mana, ES/Armour/Evasion, daño añadido, % Spell Damage, +Level of Skills, Movement Speed en botas",
                    "Sufijos típicos: Resistencias, Attack Speed, Cast Speed, Crítico, Accuracy, Atributos",
                    "Algunas bases cambian el reparto (Dusk/Gloam/Penumbra/Tenebrous Ring dan prefijos o sufijos extra a cambio de quitar del otro tipo)"
                ]
            },
            {
                heading: "Tiers de mods (T1, T2, T3...)",
                content: "Cada mod tiene varios tiers: T1 es el mejor. El tier que puede salir depende del item level (ilvl) de la base: los T1 de la mayoría de mods necesitan ilvl alto (75–82). Con Alt pulsado el juego muestra el tier de cada mod.",
                steps: [],
                tips: [
                    "Un T1 con valor bajo sigue siendo T1 — un Divine Orb puede subir el valor dentro del tier",
                    "Un T2 con valor máximo normalmente es peor que un T1 con valor mínimo"
                ]
            },
            {
                heading: "Cómo saber si un valor es bueno",
                content: "Cada tier tiene un rango (min–max). Si el valor está cerca del máximo es casi perfecto; si está cerca del mínimo, un Divine Orb puede mejorarlo. poe2db.tw muestra los rangos exactos por tier e ilvl.",
                steps: [],
                tips: [
                    "No uses Divine en un item al que aún le faltan mods — primero los mods, luego los valores",
                    "Omen of the Blessed hace que el siguiente Divine solo rerollee los Implicits"
                ]
            },
            {
                heading: "Implicits vs. Explicits",
                content: "El Implicit viene fijo con la base (p.ej. Prismatic Ring: +(7–10)% a todas las resistencias elementales; Heavy Belt: % increased Stun Threshold). Los Explicit son los que añades crafteando. Los Implicits no cuentan para el límite de 3+3 y los orbes normales no los cambian.",
                steps: [],
                tips: [
                    "Elige la base por su implicit: es un mod 'gratis' que no ocupa hueco",
                    "La corrupción puede añadir enchantments/implicits adicionales"
                ]
            }
        ]
    },
    {
        id: "fracturing_strategy",
        title: "Fracturing Orb: cuándo y cómo usarla",
        category: "Mecánicas",
        categoryColor: "#aa4a4a",
        difficulty: "Advanced",
        summary: "La Fracturing Orb bloquea un mod para siempre. Úsala bien y ahorra recursos enormes; úsala mal y los desperdicias.",
        sections: [
            {
                heading: "Qué hace exactamente",
                content: "La Fracturing Orb elige un mod aleatorio de un Rare con al menos 4 mods y lo fractura: queda bloqueado para siempre. Chaos, Annulment, Exalted, etc. no lo tocan nunca. El resto de mods se siguen pudiendo modificar.",
                steps: [],
                tips: [
                    "Solo un mod fracturado por item con la orbe",
                    "Elige el mod al AZAR — cuantos menos mods buenos haya, más fácil acertar",
                    "Hinekora's Lock te deja ver el resultado del siguiente orbe antes de usarlo — úsalo en items caros",
                    "Alternativas que también dejan mods Fractured: Essence of Breach (joyería) y el Reforging Bench de la liga 1.0"
                ]
            },
            {
                heading: "Cuándo usarla",
                content: "Cuando el item tiene UN mod muy valioso (T1 alto) que no quieres arriesgar al seguir crafteando. Truco habitual: deja el item con 4 mods donde 3 sean basura y uno el bueno, y fractura: si sale el malo pierdes poco.",
                steps: [],
                tips: [
                    "Buenos candidatos: +Level of Skills, daño físico añadido T1, Vida T1 alta, 30% Movement Speed",
                    "No fractures mods mediocres"
                ]
            },
            {
                heading: "Orden correcto",
                content: "",
                steps: [
                    { n: 1, action: "Consigue el mod objetivo", detail: "Con Essence, Exalted o crafteo normal, y con buen valor dentro del tier." },
                    { n: 2, action: "Previsualiza con Hinekora's Lock", detail: "Aplica el Lock y comprueba qué mod fracturaría la orbe." },
                    { n: 3, action: "Fractura", detail: "El mod queda bloqueado para siempre." },
                    { n: 4, action: "Sigue crafteando", detail: "Chaos, Annulment y Exalted ya no pueden quitar el mod fracturado." }
                ],
                tips: [
                    "Un item con un buen mod fracturado vale más en el trade: es una base 'segura' para craftear"
                ]
            },
            {
                heading: "Errores comunes",
                content: "Fracturar con el valor bajo dentro del tier (luego el Divine ya no lo cambia). Fracturar sin previsualizar. Fracturar un mod que tu build no necesita.",
                steps: [],
                tips: [
                    "El Divine Orb no cambia el mod fracturado — si el valor importa, optimízalo antes"
                ]
            }
        ]
    },
    {
        id: "essence_table",
        title: "Tabla de Essences: qué usar para cada slot",
        category: "Referencia",
        categoryColor: "#9a6aaa",
        difficulty: "Beginner",
        summary: "Qué Essence garantiza qué mod, y en qué rareza de item se usa cada tier.",
        sections: [
            {
                heading: "Cómo se usan (importante)",
                content: "Lesser, normal y Greater: suben un item MAGIC a Rare añadiendo el mod garantizado. Perfect y las corruptas (Hysteria, Delirium, Horror, Insanity, Abyss, Breach): sobre un item RARE, quitan un mod aleatorio y añaden el garantizado. Ninguna funciona sobre un item Normal: primero Transmutation (y Augmentation si quieres).",
                steps: [],
                tips: [
                    "Omen of Sinistral/Dextral Crystallisation: la siguiente Perfect o corrupta solo quita prefijos / sufijos",
                    "Varias Essences del mismo tipo se pueden subir de tier en el bench de 3 → 1"
                ]
            },
            {
                heading: "Vida, Mana y Defensa",
                content: "Body → + Vida (Greater: 120–139 en pecho/casco/cinturón/escudo, 100–119 en amuleto/botas/guantes; Perfect en pecho: 8–10% increased maximum Life). Mind → + Mana (Perfect en anillo: % maximum Mana). Enhancement → % increased Armour/Evasion/ES en armadura (Perfect en amuleto: % global de defensas). No hay Essence de ES plano.",
                steps: [],
                tips: [
                    "Essence of the Body es la más usada: casi cualquier pieza defensiva empieza por ella"
                ]
            },
            {
                heading: "Resistencias y Atributos",
                content: "Insulation → Fuego, Thawing → Frío, Grounding → Rayo (Lesser 11–15%, normal 21–25%, Greater 31–35%; en armadura, cinturón y joyería). Ruin → Caos (Greater 16–19%). Infinite → +Atributo (Greater +25–27). Opulence → Rarity en botas/guantes/casco/joyería.",
                steps: [],
                tips: [
                    "Las Perfect de resistencias dan recoup: Insulation en cinturón, Thawing en casco, Grounding en guantes"
                ]
            },
            {
                heading: "Armas de ataque",
                content: "Abrasion → Adds Physical Damage. Flames / Ice / Electricity → daño elemental añadido. Haste → % Attack Speed. Battle → Accuracy (Greater también en guantes y carcaj). Seeking → % Critical Hit Chance. Perfect Battle → +2/+3 Level of all Attack Skills; Perfect Abrasion/Flames/Ice/Electricity → % del daño como daño extra de ese tipo.",
                steps: [],
                tips: [
                    "Haste (Attack Speed) y Abrasion (físico) son la base de casi cualquier arma de ataque"
                ]
            },
            {
                heading: "Armas de hechizo y Sceptres",
                content: "Sorcery → % Spell Damage en Wand/Staff/Focus (Perfect: +2 Spell Skills en Wand, +3 en Staff). Alacrity → % Cast Speed en Focus/Wand/Staff. Seeking → crítico de hechizos. Command (Sceptre) → daño de aliados en tu Presence.",
                steps: [],
                tips: [
                    "Perfect Sorcery es la forma de garantizar +Level of all Spell Skills"
                ]
            },
            {
                heading: "Essences especiales (sobre Rare)",
                content: "Hysteria (cambia según slot): casco +1 Level of all Minion Skills · botas 30% Movement Speed · guantes % Critical Damage Bonus · pecho Thorns físico · amuleto % daño recibido recuperado como Vida · cinturón Stun Threshold · anillo Mana Regeneration · escudo Block · carcaj daño con arcos · Focus recarga de ES. Delirium → pecho: asigna un Notable aleatorio. Horror → guantes/botas: 60% más efecto de lo que lleves en los sockets. Insanity → cinturón: al corromper gana dos Enchantments. Abyss → Mark of the Abyssal Lord. Breach → joyería: +20% calidad máxima y un mod Fractured Crafted.",
                steps: [],
                tips: [
                    "Hysteria es la única forma de garantizar 30% Movement Speed en botas",
                    "Como quitan un mod al azar, úsalas cuando el item aún tiene mods prescindibles"
                ]
            }
        ]
    },
    {
        id: "example_helmet",
        title: "Ejemplo: Casco (Helmet)",
        category: "Ejemplo",
        categoryColor: "#c47a3a",
        difficulty: "Beginner",
        summary: "Casco Rare con Vida + Resistencias. Si juegas Minions: +1 Minion Skills con Essence of Hysteria.",
        sections: [
            {
                heading: "Dos rutas según tu build",
                content: "Ruta A (cualquier build): Vida + dos Resistencias + un mod secundario. Ruta B (Minions): +1 to Level of all Minion Skills con Essence of Hysteria y el resto Vida y Resistencias.",
                steps: [],
                tips: [
                    "Perfect Essence of Thawing en casco da recoup de daño de frío — opción defensiva interesante"
                ]
            },
            {
                heading: "Material",
                content: "Base ilvl 75+ del tipo de defensa de tu build. Armourer's Scrap. Transmutation/Augmentation. Essence of the Body (Greater). Essence of Hysteria (ruta Minions). Exalted Orbs ×2–3. Chaos Orb + Omen of Whittling o Erasure. Divine Orb.",
                steps: [],
                tips: []
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Armourer's Scrap", detail: "Sube la defensa base del casco." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Las Essences necesitan un item Magic. Si sale algo útil (Vida, Resistencia), mejor." },
                    { n: 3, action: "Greater Essence of the Body → Rare", detail: "Garantiza +(120–139) Vida y lo convierte en Rare conservando los mods Magic." },
                    { n: 4, action: "Rellena con Exalted Orbs", detail: "Resistencias (sufijos). Usa Omen of Dextral Exaltation para que solo añada sufijos." },
                    { n: 5, action: "Ruta Minions: Essence of Hysteria", detail: "Sobre el Rare: quita un mod al azar y añade +1 Minion Skills. Hazlo cuando aún quede algún mod prescindible, y vuelve a rellenar con Exalted." },
                    { n: 6, action: "Limpia mods malos", detail: "Chaos Orb + Omen of Whittling (quita el de menor nivel) o Sinistral/Dextral Erasure." },
                    { n: 7, action: "Divine Orb", detail: "Optimiza Vida y Resistencias." }
                ],
                tips: [
                    "+1 Minion Skills sube el nivel de todas tus gemas de minion a la vez"
                ]
            }
        ]
    },
    {
        id: "example_belt",
        title: "Ejemplo: Cinturón",
        category: "Ejemplo",
        categoryColor: "#8a7a5a",
        difficulty: "Beginner",
        summary: "Cinturón Rare con Vida + Resistencias. Fácil de craftear y la base decide los Charm Slots.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Cinturón Rare con Vida alta, dos Resistencias y un mod útil (Stun Threshold, Armour, Atributo o mods de Flask/Charm). Los cinturones tienen además 1–3 Charm Slots según la base.",
                steps: [],
                tips: [
                    "Essence of Insanity en cinturón: al corromperlo gana dos Enchantments"
                ]
            },
            {
                heading: "Elegir la base",
                content: "Heavy Belt: % Stun Threshold (melee). Plate Belt: +Armour. Rawhide Belt: % recuperación de Vida de flasks. Linen Belt: recuperación de Mana de flasks. Wide/Mail/Fine Belt: cargas de flask. Long/Ornate/Double Belt: duración y cargas de Charms. Utility Belt: 20% de la recuperación de flask instantánea. Invoking Belt: % Cast Speed. Sinew Belt: +Strength. Golden Obi: Rarity. Siempre ilvl 75+.",
                steps: [],
                tips: [
                    "Para casters Invoking Belt da Cast Speed en un slot donde normalmente no existe",
                    "Si juegas con varios Charms, mira cuántos Charm Slots tiene la base"
                ]
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Transmutation (+ Augmentation)", detail: "Deja el cinturón Magic; si sale una resistencia, perfecto." },
                    { n: 2, action: "Greater Essence of the Body → Rare", detail: "Garantiza +(120–139) Vida en cinturón." },
                    { n: 3, action: "Rellena con Exalted Orbs", detail: "Resistencias (sufijos). Omen of Dextral Exaltation para forzar sufijo." },
                    { n: 4, action: "Limpia el mod inútil", detail: "Chaos Orb + Omen of Whittling o Erasure." },
                    { n: 5, action: "Divine Orb", detail: "Optimiza Vida y Resistencias." },
                    { n: 6, action: "Opcional: Perfect Essence of Insulation", detail: "Recoup de daño de fuego como Vida (quita un mod al azar)." }
                ],
                tips: [
                    "Es un slot barato para practicar el flujo completo de crafteo"
                ]
            }
        ]
    },
    {
        id: "example_weapon_minion",
        title: "Ejemplo: Arma para Builds de Minions",
        category: "Ejemplo",
        categoryColor: "#aa4a4a",
        difficulty: "Intermediate",
        summary: "Arma/Sceptre para builds de minions. Los mods objetivo son distintos a los de ataque o hechizo propio.",
        sections: [
            {
                heading: "Diferencia clave",
                content: "En builds de Minions el daño lo hacen los minions: Adds Physical Damage o Spell Damage para ti no sirven. Objetivo: +Level of all Minion Skills, % Minion Damage, velocidad de minions, vida de minions.",
                steps: [],
                tips: [
                    "+Level of all Minion Skills es el mod más potente",
                    "Necrotic Catalyst potencia los mods de minion en anillos y amuletos"
                ]
            },
            {
                heading: "Elegir la base",
                content: "Lo habitual es Wand o Sceptre (el Sceptre aporta Spirit y la Essence of Command da daño de aliados en tu Presence). Lo importante es ilvl alto (75+).",
                steps: [],
                tips: [
                    "En muchos casos es más barato comprar en trade un arma con +Minion Skills ya hecha"
                ]
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Base ilvl 75+", detail: "Wand o Sceptre según tu build." },
                    { n: 2, action: "Calidad al 20% con Arcanist's Etcher", detail: "Etcher para armas de caster, no Whetstone." },
                    { n: 3, action: "Orb of Alchemy → Rare", detail: "Omen of Sinistral Alchemy fuerza el máximo de prefijos, que es donde están casi todos los mods de minion." },
                    { n: 4, action: "Exalted Orbs", detail: "Busca +Minion Skills y Minion Damage (prefijos). Omen of Sinistral Exaltation para forzar prefijo." },
                    { n: 5, action: "Fracturing Orb", detail: "Si consigues +Minion Skills, fracturalo previsualizando con Hinekora's Lock." },
                    { n: 6, action: "Divine Orb", detail: "Optimiza % Minion Damage y velocidad." }
                ],
                tips: [
                    "Essence of Hysteria en CASCO da +1 Minion Skills — casco y arma se suman"
                ]
            }
        ]
    },
    {
        id: "example_gloves",
        title: "Ejemplo: Guantes",
        category: "Ejemplo",
        categoryColor: "#6a9aaa",
        difficulty: "Beginner",
        summary: "Guantes Rare con Vida + Resistencias + Accuracy o mods de ataque.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Guantes Rare con Vida, una o dos Resistencias y un mod ofensivo útil para tu build (Accuracy, daño añadido a ataques, Attack Speed si tu build lo permite en guantes). Hysteria en guantes da % Critical Damage Bonus.",
                steps: [],
                tips: [
                    "Greater Essence of Battle también puede ir en guantes (Accuracy)",
                    "Perfect Essence of Grounding en guantes: recoup de daño de rayo"
                ]
            },
            {
                heading: "Elegir la base",
                content: "Elige el tipo de defensa de tu build (Armour, Evasion, ES o híbrido). ilvl 75+ para acceder a los T1.",
                steps: [],
                tips: []
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Armourer's Scrap", detail: "" },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic para poder usar la Essence." },
                    { n: 3, action: "Essence → Rare", detail: "Body (Vida 100–119 en Greater) o la resistencia que más te falte (Insulation/Thawing/Grounding)." },
                    { n: 4, action: "Exalted Orbs", detail: "Rellena Vida/Resistencias y el mod ofensivo. Controla los huecos de prefijo/sufijo." },
                    { n: 5, action: "Limpia mods malos", detail: "Chaos Orb + Omen of Whittling o Erasure." },
                    { n: 6, action: "Divine Orb", detail: "Optimiza valores." },
                    { n: 7, action: "Socket", detail: "Artificer's Orb y una Rune o Soul Core." }
                ],
                tips: []
            }
        ]
    },
    {
        id: "example_recombinator",
        title: "Ejemplo: Recombinator paso a paso",
        category: "Ejemplo",
        categoryColor: "#c47a3a",
        difficulty: "Advanced",
        summary: "Fusionar los mejores mods de dos items en uno. Ejemplo con dos anillos.",
        sections: [
            {
                heading: "El objetivo",
                content: "Anillo A con Vida T1 + Resistencia T1 y dos mods malos. Anillo B con un mod ofensivo T1 y mods malos. Queremos un anillo con los mods buenos de ambos.",
                steps: [],
                tips: [
                    "Solo merece la pena con mods T1 difíciles de juntar",
                    "Cuantos más mods intentas pasar, menos probabilidad"
                ]
            },
            {
                heading: "Preparación",
                content: "Los dos items deben ser de la MISMA clase (dos anillos). La base del resultado sale al azar entre las dos. Se paga con Artifacts de Expedition.",
                steps: [],
                tips: [
                    "Ten varias copias de cada item: si falla se pierden"
                ]
            },
            {
                heading: "Proceso",
                content: "",
                steps: [
                    { n: 1, action: "Prepara los dos anillos", detail: "Cada uno con el mod o mods que quieres conservar." },
                    { n: 2, action: "Selecciona los mods", detail: "En el Recombinator marca qué mods quieres en el resultado." },
                    { n: 3, action: "Revisa coste y probabilidad", detail: "La interfaz muestra el coste en Artifacts y la probabilidad." },
                    { n: 4, action: "Confirma", detail: "Si falla, ambos items se destruyen." },
                    { n: 5, action: "Completa el resultado", detail: "Rellena huecos libres con Exalted Orbs." }
                ],
                tips: [
                    "No intentes pasar 3+ mods: la probabilidad cae demasiado"
                ]
            }
        ]
    },
    {
        id: "corruption_by_slot",
        title: "Corrupción estratégica",
        category: "Mecánicas",
        categoryColor: "#aa4a4a",
        difficulty: "Advanced",
        summary: "Qué puede pasar al corromper, cómo reducir el riesgo y qué alternativas hay.",
        sections: [
            {
                heading: "Cómo funciona",
                content: "Al usar un Vaal Orb el item queda corrompido y puede: no cambiar, alterar sus valores, ganar un enchantment/implicit corrupto, ganar un socket, o cambiar a peor. Después ya no se puede modificar con currency normal. Cada clase de item tiene su propia lista de resultados (consúltala en poe2db).",
                steps: [],
                tips: [
                    "Hinekora's Lock previsualiza el resultado del Vaal Orb — en items caros, úsalo siempre",
                    "Desde 0.5 el Omen of Corruption (siempre cambia) dejó de obtenerse — si tienes alguno guardado aún funciona",
                    "Essence of Insanity en cinturón: al corromper gana dos Enchantments"
                ]
            },
            {
                heading: "Después de corromper",
                content: "Architect's Orb modifica un item corrompido de forma impredecible o lo destruye. Vaal Cultivation Orb actúa sobre Uniques. Ancient Infuser y Crystallised Corruption son otras vías de la 1.0 — mira la sección Corrupción en la pestaña de orbes.",
                steps: [],
                tips: [
                    "Comprar el item ya corrompido con el resultado que buscas suele ser más barato que intentarlo"
                ]
            },
            {
                heading: "Cuándo corromper",
                content: "Solo cuando el item ya está terminado y puedes asumir perderlo o empeorarlo. Es siempre el último paso.",
                steps: [],
                tips: []
            }
        ]
    },
    {
        id: "campaign_vs_endgame",
        title: "Campaña vs. Endgame: cuándo craftear",
        category: "Progresión",
        categoryColor: "#7aaa6a",
        difficulty: "Beginner",
        summary: "Qué currency guardar, qué gastar y cuándo merece la pena invertir en craftear.",
        sections: [
            {
                heading: "Durante la campaña (Actos 1–6)",
                content: "No inviertas currency seria en gear de campaña: lo cambiarás pronto. Equipa lo que caiga y usa Transmutation + Augmentation (y Regal) en buenas bases.",
                steps: [],
                tips: [
                    "USA libremente: Transmutation, Augmentation, Armourer's Scrap, Whetstone, Etcher",
                    "GUARDA: Exalted, Divine, Fracturing, Perfect Essences, Omens",
                    "Las Essences normales sí compensan en campaña para cerrar resistencias o vida"
                ]
            },
            {
                heading: "Primeros mapas",
                content: "Al entrar en el Atlas tu gear de campaña se queda corto. Empieza a usar Essences y Exalted en bases de ilvl alto para cerrar resistencias y vida.",
                steps: [],
                tips: [
                    "Cierra las resistencias primero (cap 75%)",
                    "Los materiales básicos de Forgemark solo sirven hasta item level 64 — úsalos en esta fase"
                ]
            },
            {
                heading: "Endgame establecido",
                content: "Crafteo completo: base ilvl 75+, Essence, Exalted con Omens para controlar prefijo/sufijo, Chaos + Omens para limpiar, Divine para valores, Fracturing o Reforging Bench para fijar mods.",
                steps: [],
                tips: [
                    "El trade es una opción válida: a veces comprar la base hecha es más barato"
                ]
            },
            {
                heading: "Regla de oro",
                content: "¿Vas a usar este item más de 10 mapas? Si no, solo currency barata. Si sí, invierte.",
                steps: [],
                tips: [
                    "Un item 'bueno pero no perfecto' que te deja farmear más es mejor que quedarte sin currency"
                ]
            }
        ]
    },
    {
        id: "reforging_bench",
        title: "Reforging Bench: Forgemarks y Bloodvials (1.0)",
        category: "Mecánicas",
        categoryColor: "#b04040",
        difficulty: "Intermediate",
        summary: "El crafteo de la liga Conquerors of Wraeclast: marca mods y reforjalos en mods Fractured que ya no se pueden tocar.",
        sections: [
            {
                heading: "Cómo funciona",
                content: "Los materiales de Forgemark salen sobre todo de los tesoros de los castillos de la liga. Clic derecho sobre un item Rare para marcar como 'Forgemarked' el modificador que elijas (varios materiales marcan varios mods). En el Reforging Bench los mods marcados se cambian por modificadores aleatorios que quedan Fractured: bloqueados aunque después sigas crafteando con Chaos, Annulment, etc.",
                steps: [],
                tips: ["Un item ya reforjado no se puede volver a reforjar", "Es la forma de 'fijar' una base antes de gastar currency cara en el resto de mods"]
            },
            {
                heading: "Materiales por slot y tier",
                content: "Iron → arma o carcaj · Hide → armadura o cinturón · Gold → amuleto o anillo. Tier básico: Crimson Iron / Scarlet Hide / Vermilion Gold (solo hasta item level 64). Greater (caen desde nivel 65): Sanguine Iron / Incurable Hide / Auric Gold, más Raw Bloodstone para joyas. Perfect (caen desde nivel 75): Sovereign Iron / Undying Hide / Eternal Gold.",
                steps: [],
                tips: ["Separa tus bases Rare buenas de item level 65+ — los materiales básicos no sirven en ellas", "Los precios de todos están en la categoría Forgemarks de Economía"]
            },
            {
                heading: "Forgemarks de mejora",
                content: "Crimson Copper (arma/carcaj), Crimson Leather (armadura/cinturón) y Crimson Silver (amuleto/anillo) no cambian el mod marcado: suben su tier en el Reforging Bench.",
                steps: [],
                tips: ["Úsalos cuando el mod ya es el que quieres pero en un tier bajo"]
            },
            {
                heading: "Bloodvials",
                content: "Ponen un Bloodmark en un sufijo que elijas: al reforjar, el item puede sacar modificadores de la reserva del linaje. Komaki → arma, Eldra → armadura, Rithva → amuleto/anillo, Sevira → amuleto/cinturón. Pensados para mods de nivel alto (65+) y salen de los encuentros de endgame de la liga.",
                steps: [],
                tips: ["Son el material caro de la liga: guárdalos para bases de endgame"]
            }
        ]
    },
    {
        id: "liquid_emotions",
        title: "Liquid Emotions y Anointment de Amuletos",
        category: "Mecánicas",
        categoryColor: "#9a6aaa",
        difficulty: "Intermediate",
        summary: "Cómo instilar un Notable del árbol en tu amuleto combinando tres Liquid Emotions.",
        sections: [
            {
                heading: "Qué son",
                content: "Currency de Delirium. Hay 13 emociones: Diluted (Ire, Guilt, Greed), normales (Paranoia, Envy, Disgust, Despair), Concentrated (Fear, Suffering, Isolation) y Potent (Melancholy, Ferocity, Contempt). También sirven para craftear Jewels Rare (quitan un mod y añaden uno Crafted garantizado).",
                steps: [],
                tips: [
                    "Las Diluted son las comunes; las Concentrated y Potent, las caras",
                    "Se suben de tier juntando 3 iguales en el bench de 3 → 1"
                ]
            },
            {
                heading: "Anointment (instilar)",
                content: "Se combinan TRES Liquid Emotions sobre un amuleto y la combinación exacta decide qué Notable del árbol pasivo gana (p.ej. Ire + Ire + Ire → Insulated Treads; Paranoia ×3 → Hunter's Talisman). Si ya tienes ese Notable asignado en el árbol, no se suma dos veces.",
                steps: [],
                tips: [
                    "Busca la receta del Notable que quieres en poe2db (página Liquid Emotions) antes de comprar las emociones",
                    "Elige Notables lejos de tu camino en el árbol: los cercanos ya los cogerías con puntos",
                    "Un amuleto nuevo pierde el anoint — no lo hagas en amuletos de transición"
                ]
            }
        ]
    },
    {
        id: "example_chest",
        title: "Ejemplo: Pecho Defensivo (Body Armour)",
        category: "Ejemplo",
        categoryColor: "#6a9aaa",
        difficulty: "Intermediate",
        summary: "Pecho Rare con Vida o ES + Resistencias. El slot con más impacto en supervivencia.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Pecho Rare con Vida alta (o ES alto si juegas ES), dos o tres Resistencias y % de defensa. Merece la mayor inversión del equipo.",
                steps: [],
                tips: [
                    "Decide ANTES si vas a Vida o a ES: cambia la base y los mods objetivo"
                ]
            },
            {
                heading: "Elegir la base",
                content: "Armour (STR), Evasion (DEX), Energy Shield (INT) o híbridos. Dentro de tu tipo, la base de mayor nivel que puedas equipar. ilvl 75+ (82 para los T1 más altos).",
                steps: [],
                tips: [
                    "Comprueba que cumples el requisito de atributos de la base"
                ]
            },
            {
                heading: "Material",
                content: "Base ilvl 75+ ×2–3. Armourer's Scrap. Transmutation/Augmentation. Greater Essence of the Body (Vida) o Greater Essence of Enhancement (% defensa, para builds de ES). Exalted Orbs ×3. Chaos + Omens. Divine Orb. Artificer's Orb.",
                steps: [],
                tips: []
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Armourer's Scrap", detail: "Sube la defensa base." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic, a ser posible con un mod útil." },
                    { n: 3, action: "Greater Essence → Rare", detail: "Body: +(120–139) Vida en pecho. Enhancement: % Armour/Evasion/ES para builds de ES." },
                    { n: 4, action: "Exalted Orbs", detail: "Resistencias (sufijos) y % defensa o Vida/ES plano (prefijos). Usa Omens de Exaltation para forzar el tipo." },
                    { n: 5, action: "Limpia el peor mod", detail: "Chaos Orb + Omen of Whittling o Erasure." },
                    { n: 6, action: "Divine Orb", detail: "En el pecho el rango de Vida/ES es grande — el Divine tiene mucho impacto." },
                    { n: 7, action: "Sockets", detail: "Artificer's Orb (el pecho admite hasta 2) y Runes o Soul Cores defensivas." },
                    { n: 8, action: "Endgame: Perfect Essence", detail: "Perfect Body (8–10% increased maximum Life), Perfect Ruin o Perfect Seeking (menos daño crítico recibido) sustituyen un mod al azar." }
                ],
                tips: [
                    "Essence of Delirium en pecho asigna un Notable aleatorio — lotería cara"
                ]
            }
        ]
    },
    {
        id: "example_ring",
        title: "Ejemplo: Anillo de Resistencias + Vida",
        category: "Ejemplo",
        categoryColor: "#3aaa8a",
        difficulty: "Beginner",
        summary: "Anillo Rare con Resistencias, Vida y un tercer mod útil.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Anillo Rare con Vida, dos resistencias altas (o All Elemental Resistances) y un tercer mod útil (Atributos, Accuracy, daño añadido). Sirve para cerrar resistencias en cualquier build.",
                steps: [],
                tips: []
            },
            {
                heading: "Elegir la base",
                content: "Prismatic Ring: +(7–10)% a todas las elementales. Two-Stone Ring: +(12–16)% a dos elementales. Ruby/Sapphire/Topaz: +(20–30)% a una. Amethyst: Caos. Vitalic Ring: % maximum Life. Biostatic Ring: +1% a todas las resistencias máximas. Ilvl 75+.",
                steps: [],
                tips: [
                    "Ruby/Sapphire/Topaz son baratas y su implicit es enorme para cerrar una resistencia concreta"
                ]
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Catalyst para calidad", detail: "Flesh Catalyst (Vida) o el elemental que más uses (Xoph's fuego, Tul's frío, Esh's rayo). Solo un tipo de calidad a la vez." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 3, action: "Essence → Rare", detail: "Body (Vida) o la de la resistencia que más te falte." },
                    { n: 4, action: "Exalted Orbs", detail: "Rellena Vida/Resistencias. Omen of Catalysing Exaltation consume la calidad para favorecer el tipo de mod del Catalyst." },
                    { n: 5, action: "Limpia mods malos", detail: "Chaos Orb + Omen of Whittling o Erasure." },
                    { n: 6, action: "Divine Orb (opcional)", detail: "Maximiza valores." }
                ],
                tips: [
                    "Essence of Breach en joyería: +20% calidad máxima y un mod Fractured Crafted"
                ]
            }
        ]
    },
    {
        id: "example_boots",
        title: "Ejemplo: Botas con Movement Speed garantizado",
        category: "Ejemplo",
        categoryColor: "#6a9aaa",
        difficulty: "Beginner",
        summary: "Botas Rare con 30% Movement Speed usando Essence of Hysteria + Vida + Resistencias.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Botas Rare con 30% increased Movement Speed, Vida y una o dos Resistencias.",
                steps: [],
                tips: ["El 30% de Hysteria es el valor más alto de Movement Speed en botas"]
            },
            {
                heading: "Material",
                content: "Botas ilvl 75+ de tu tipo de defensa. Armourer's Scrap. Transmutation/Augmentation. Essence of the Body. Essence of Hysteria. Exalted Orbs ×2–3. Chaos + Omen. Divine Orb.",
                steps: [],
                tips: ["Hysteria es cara — mira su precio en Economía > Essences"]
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20%", detail: "Armourer's Scrap." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 3, action: "Greater Essence of the Body → Rare", detail: "Vida garantizada (+100–119 en botas)." },
                    { n: 4, action: "Exalted Orbs", detail: "Resistencias (sufijos). Deja un hueco de prefijo libre o con un mod malo." },
                    { n: 5, action: "Essence of Hysteria", detail: "Sobre el Rare: quita un mod al azar y añade 30% Movement Speed. Omen of Dextral Crystallisation hace que solo quite sufijos; Sinistral, solo prefijos — elige según dónde esté el mod que puedes perder." },
                    { n: 6, action: "Rellena y limpia", detail: "Exalted para lo que se perdió, Chaos + Omen para mods malos." },
                    { n: 7, action: "Divine Orb", detail: "Optimiza Vida y Resistencias." },
                    { n: 8, action: "Socket", detail: "Artificer's Orb + Rune/Soul Core. Essence of Horror en botas: +60% efecto de lo socketeado." }
                ],
                tips: ["Movement Speed en botas es prefijo — deja hueco de prefijo para él", "MS + Vida + 1 resistencia ya es una bota muy usable"]
            }
        ]
    },
    {
        id: "example_amulet",
        title: "Ejemplo: Amuleto Caster (Hechizos)",
        category: "Ejemplo",
        categoryColor: "#9a6aaa",
        difficulty: "Intermediate",
        summary: "Amuleto Rare para hechizos con Vida/ES, +Skills o Spell Damage, y anointment con Liquid Emotions.",
        sections: [
            {
                heading: "Objetivo final",
                content: "Amuleto Rare con Vida o ES, +Level of Spell Skills o mods de caster, Cast Speed o una Resistencia, y un Notable instilado con Liquid Emotions.",
                steps: [],
                tips: ["+Level of all Spell Skills en amuleto es de los mejores mods para casters"]
            },
            {
                heading: "Elegir la base",
                content: "Lapis Amulet: +Intelligence. Lunar Amulet: +maximum Energy Shield. Bloodstone Amulet: +maximum Life. Solar Amulet: +Spirit. Stellar Amulet: +todos los atributos. Crimson: regeneración de vida. Azure: regeneración de maná. Gold: Rarity. Ilvl 75+.",
                steps: [],
                tips: ["Para un caster de ES, Lunar o Lapis; para uno de Vida, Bloodstone"]
            },
            {
                heading: "Pasos",
                content: "",
                steps: [
                    { n: 1, action: "Catalyst", detail: "Sibilant Catalyst (mods de caster) o Flesh (Vida)." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 3, action: "Essence → Rare", detail: "Body (Vida) o una de resistencia/atributo según necesites." },
                    { n: 4, action: "Exalted Orbs", detail: "Mods de caster. Omen of Catalysing Exaltation aprovecha la calidad del Sibilant." },
                    { n: 5, action: "Limpia mods", detail: "Chaos Orb + Omen of Whittling o Erasure." },
                    { n: 6, action: "Divine Orb", detail: "Optimiza valores." },
                    { n: 7, action: "Instila", detail: "Tres Liquid Emotions → Notable. Busca la receta en poe2db antes." }
                ],
                tips: ["Perfect Essence of Enhancement en amuleto: % global de Armour/Evasion/ES", "Perfect Essence of Infinite en amuleto: % de un atributo"]
            }
        ]
    },
    {
        id: "jewelry",
        title: "Craftear Joyería (Anillo, Amuleto, Cinturón)",
        category: "Joyería",
        categoryColor: "#3aaa8a",
        difficulty: "Intermediate",
        summary: "Cómo craftear accesorios para cerrar resistencias y stats clave. Incluye Catalysts.",
        sections: [
            {
                heading: "1. Mods objetivo por pieza",
                content: "Anillos: Resistencias, Vida, Mana, Atributos, Accuracy, daño añadido a ataques, Rarity. Amuleto: lo mismo + +Level of Skills y anointment. Cinturón: Vida, Resistencias, Armour, Stun Threshold, Atributos, mods de Flask/Charm.",
                steps: [],
                tips: ["Los anillos son el slot más fácil para cerrar resistencias"]
            },
            {
                heading: "2. Catalysts (Breach)",
                content: "Añaden calidad a anillos y amuletos (no cinturones) que potencia un tipo de mod. Solo uno a la vez: un Catalyst nuevo sustituye al anterior. Flesh → Vida · Neural → Mana · Carapace → Armour/Evasion/ES · Uul-Netol's → Físico · Xoph's → Fuego · Tul's → Frío · Esh's → Rayo · Chayula's → Caos · Reaver → Ataque · Sibilant → Caster · Skittering → Velocidad · Adaptive → Atributos · Necrotic → Minions. Las versiones Refined son para Jewels.",
                steps: [],
                tips: ["Omen of Catalysing Exaltation: el siguiente Exalted consume la calidad para favorecer ese tipo de mod"]
            },
            {
                heading: "3. Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Base con buen implicit", detail: "Ruby/Sapphire/Topaz/Two-Stone/Prismatic para resistencias, Vitalic para vida, Bloodstone/Lunar en amuletos, Heavy/Plate en cinturones." },
                    { n: 2, action: "Catalyst", detail: "El del tipo de mod que más te importe." },
                    { n: 3, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 4, action: "Essence → Rare", detail: "Body, Mind o la resistencia que necesites." },
                    { n: 5, action: "Exalted Orbs", detail: "Con Omens de Exaltation para controlar prefijo/sufijo." },
                    { n: 6, action: "Limpia", detail: "Chaos + Omen of Whittling o Erasure." },
                    { n: 7, action: "Divine Orb", detail: "Solo cuando todos los mods sean los correctos." },
                    { n: 8, action: "Opcional: Abyss o Reforging Bench", detail: "Collarbone para un mod Desecrated; Forgemarks (Gold) para fijar mods en Fractured." }
                ],
                tips: []
            }
        ]
    },
    {
        id: "armor",
        title: "Craftear Armadura (Pecho, Casco, Guantes, Botas)",
        category: "Armadura",
        categoryColor: "#6a9aaa",
        difficulty: "Intermediate",
        summary: "Guía para craftear piezas defensivas con Vida, ES, Evasion o Armour según tu build.",
        sections: [
            {
                heading: "1. Elegir la base",
                content: "Armour (STR), Evasion (DEX), Energy Shield (INT) o híbridos. Elige la que encaje con los nodos defensivos de tu árbol. ilvl 75+.",
                steps: [],
                tips: ["Las bases híbridas reparten la defensa base entre dos tipos"]
            },
            {
                heading: "2. Mods objetivo por slot",
                content: "Pecho: Vida/ES, % defensa, Resistencias. Casco: Vida/ES, Resistencias (+1 Minion Skills con Hysteria). Guantes: Vida/ES, Resistencias, Accuracy o mods de ataque. Botas: Movement Speed (prefijo), Vida/ES, Resistencias.",
                steps: [],
                tips: ["Movement Speed en botas es casi obligatorio — Hysteria lo garantiza al 30%"]
            },
            {
                heading: "3. Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Armourer's Scrap", detail: "" },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Las Essences normales necesitan un item Magic." },
                    { n: 3, action: "Essence → Rare", detail: "Body (Vida), Enhancement (% defensa) o la resistencia que falte." },
                    { n: 4, action: "Exalted Orbs", detail: "Rellena Vida/ES + Resistencias." },
                    { n: 5, action: "Limpia", detail: "Chaos + Omen of Whittling o Erasure." },
                    { n: 6, action: "Divine Orb", detail: "Muy útil en Vida y ES." },
                    { n: 7, action: "Sockets", detail: "Artificer's Orb + Runes/Soul Cores. Casco, pecho, guantes y botas también admiten Idols." },
                    { n: 8, action: "Opcional", detail: "Rib (Abyss) para un mod Desecrated, Forgemarks (Hide) para fijar mods, o corrupción si el item ya está terminado." }
                ],
                tips: []
            }
        ]
    },
    {
        id: "waystones",
        title: "Craftear Waystones (Maps)",
        category: "Endgame",
        categoryColor: "#c4903a",
        difficulty: "Beginner",
        summary: "Cómo modificar Waystones para maximizar drops y experiencia en endgame.",
        sections: [
            {
                heading: "¿Por qué craftear Waystones?",
                content: "Los mods del Waystone aumentan la dificultad y a cambio dan más Item Rarity, Pack Size, Monster Rarity o efectividad de monstruos. A más mods, más recompensa.",
                steps: [],
                tips: ["En endgame casi todo el mundo corre Waystones Rare"]
            },
            {
                heading: "Mods peligrosos",
                content: "Con poco gear evita: menos resistencias máximas de jugador, menos regeneración/recuperación, maldiciones fuertes y monstruos con daño extra elemental. El filtro de Waystones del overlay (Ctrl+D sobre el mapa) te avisa de ellos.",
                steps: [],
                tips: []
            },
            {
                heading: "Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Transmutation + Augmentation", detail: "Waystone Magic con 2 mods." },
                    { n: 2, action: "Regal Orb → Rare", detail: "" },
                    { n: 3, action: "Exalted Orbs", detail: "Hasta llenar los mods." },
                    { n: 4, action: "Si sale un mod que no puedes correr", detail: "Orb of Annulment, o Chaos Orb." },
                    { n: 5, action: "Omens de Chaos para mapas", detail: "Omen of Chaotic Rarity / Quantity / Monsters / Effectiveness: el siguiente Chaos rehace todos los mods del Waystone sin los del tipo indicado." }
                ],
                tips: ["Guarda los Waystones de tier alto para correrlos con todos los mods"]
            },
            {
                heading: "Abyss en Waystones",
                content: "El Preserved Vertebrae añade un mod Desecrated a un Waystone.",
                steps: [],
                tips: ["Útil si farmeas Abyssal Bones"]
            }
        ]
    },
    {
        id: "flasks",
        title: "Flasks y Charms",
        category: "General",
        categoryColor: "#7aaa6a",
        difficulty: "Beginner",
        summary: "En PoE2 los Flasks solo recuperan Vida o Mana; las inmunidades vienen de los Charms.",
        sections: [
            {
                heading: "Flasks",
                content: "Solo hay Life Flasks y Mana Flasks (de Lesser a Ultimate). No existen flasks de utilidad como en PoE1. Sus mods mejoran recuperación, cargas y efectos al usarlos.",
                steps: [],
                tips: [
                    "Glassblower's Bauble sube la calidad (más recuperación)",
                    "El cinturón influye mucho: Rawhide/Linen (recuperación), Wide/Mail/Fine (cargas), Utility Belt (20% instantáneo)"
                ]
            },
            {
                heading: "Charms",
                content: "Se activan solos cuando se cumple su condición y usan cargas. Thawing → inmune a Freeze. Staunching → Bleeding. Antidote → Poison. Dousing → Ignite. Grounding → Shock. Stone → no te pueden stunnear. Silver → ignora Slows. Ruby/Sapphire/Topaz → +25% a la resistencia de su elemento al recibir ese daño. Amethyst → +18% Caos. Cleansing → inmune a Curses. Golden → Rarity al matar Rare/Unique.",
                steps: [],
                tips: [
                    "Máximo 3 Charm Slots, y la base del cinturón decide cuántos tienes (1–3)",
                    "Elige los Charms por lo que más te mata: Freeze y Stun suelen ser los primeros"
                ]
            },
            {
                heading: "Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Base del tier más alto que encuentres", detail: "" },
                    { n: 2, action: "Calidad con Glassblower's Bauble", detail: "" },
                    { n: 3, action: "Transmutation + Augmentation", detail: "Flasks y Charms son Magic: un prefijo y un sufijo." },
                    { n: 4, action: "Si los mods no sirven", detail: "Son baratos: coge otra base y repite, u Orb of Annulment si solo sobra uno." }
                ],
                tips: []
            }
        ]
    },
    {
        id: "weapon_physical",
        title: "Craftear un Arma Física (Attack)",
        category: "Armas",
        categoryColor: "#c47a3a",
        difficulty: "Intermediate",
        summary: "Arma física Rare para builds de ataque.",
        sections: [
            {
                heading: "1. Elegir la base",
                content: "ilvl 75+ (82 para los T1 más altos). Prioriza bases con daño físico base alto y un implicit útil para tu build. Ten varias copias.",
                steps: [],
                tips: ["El ilvl decide los tiers que pueden salir"]
            },
            {
                heading: "2. Mods objetivo",
                content: "Prefijos: Adds Physical Damage, % increased Physical Damage, daño elemental añadido. Sufijos: % Attack Speed, % Critical Hit Chance, Critical Damage Bonus, Accuracy, +Level of Attack/Melee Skills.",
                steps: [],
                tips: ["% Physical + Adds Physical en la misma arma es lo que más DPS da"]
            },
            {
                heading: "3. Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Blacksmith's Whetstone", detail: "La calidad sube el daño físico base." },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 3, action: "Essence → Rare", detail: "Haste (Attack Speed) o Abrasion (Adds Physical Damage)." },
                    { n: 4, action: "Exalted Orbs", detail: "Con Omens de Exaltation para controlar prefijo/sufijo." },
                    { n: 5, action: "Limpia", detail: "Chaos + Omen of Whittling o Sinistral/Dextral Erasure." },
                    { n: 6, action: "Fija el mejor mod", detail: "Fracturing Orb (con Hinekora's Lock) o Forgemark de Iron en el Reforging Bench." },
                    { n: 7, action: "Divine Orb", detail: "Optimiza valores." },
                    { n: 8, action: "Endgame", detail: "Perfect Essence of Battle (+2/+3 Attack Skills) o Perfect Abrasion (% del daño como físico extra) sustituyendo un mod malo." }
                ],
                tips: []
            },
            {
                heading: "4. Abyss (avanzado)",
                content: "Un Jawbone añade un mod Desecrated oculto. Al revelarlo eliges entre 3 opciones. Omen of the Sovereign / Liege / Blackblooded garantizan un mod de Ulaman / Amanamu / Kurgal.",
                steps: [],
                tips: []
            }
        ]
    },
    {
        id: "weapon_spell",
        title: "Craftear un Arma de Hechizo (Caster)",
        category: "Armas",
        categoryColor: "#9a6aaa",
        difficulty: "Intermediate",
        summary: "Staff, Wand o Focus para builds de hechizos.",
        sections: [
            {
                heading: "1. Elegir la base",
                content: "Staff: dos manos, los valores más altos de Spell Damage y de +Spell Skills. Wand: una mano, combinable con Focus o escudo. ilvl 75+.",
                steps: [],
                tips: ["Wand + Focus da más mods en total; Staff concentra más en un item"]
            },
            {
                heading: "2. Mods objetivo",
                content: "Prefijos: % Spell Damage, daño elemental de hechizos, +Level of all Spell Skills (o de un elemento). Sufijos: % Cast Speed, crítico de hechizos, Mana.",
                steps: [],
                tips: ["+Level of Spell Skills es el mod más valioso en Staves y Wands"]
            },
            {
                heading: "3. Ruta de crafteo",
                content: "",
                steps: [
                    { n: 1, action: "Calidad al 20% con Arcanist's Etcher", detail: "" },
                    { n: 2, action: "Transmutation (+ Augmentation)", detail: "Item Magic." },
                    { n: 3, action: "Essence → Rare", detail: "Sorcery (Spell Damage), Alacrity (Cast Speed) o Seeking (crítico)." },
                    { n: 4, action: "Exalted Orbs", detail: "Con Omens de Exaltation para prefijo/sufijo." },
                    { n: 5, action: "Limpia", detail: "Chaos + Omen of Whittling o Erasure." },
                    { n: 6, action: "Perfect Essence of Sorcery", detail: "+2 Spell Skills en Wand, +3 en Staff (quita un mod al azar)." },
                    { n: 7, action: "Fracturing Orb / Reforging Bench", detail: "Para fijar el mejor mod." },
                    { n: 8, action: "Divine Orb", detail: "Optimiza valores." }
                ],
                tips: []
            },
            {
                heading: "4. Abyss (avanzado)",
                content: "Jawbone para un mod Desecrated en el arma. Revélalo eligiendo entre 3 opciones.",
                steps: [],
                tips: []
            }
        ]
    },
    {
        id: "general",
        title: "Crafteo paso a paso (resumen)",
        category: "General",
        categoryColor: "#6a9aaa",
        difficulty: "Intermediate",
        summary: "El proceso completo, de la base a la corrupción.",
        sections: [
            {
                heading: "Conceptos clave",
                content: "Máximo 3 prefijos y 3 sufijos. El item level decide qué tiers pueden salir. Las Essences normales necesitan un item Magic; las Perfect, un Rare.",
                steps: [],
                tips: ["Bases ilvl 75+ para endgame", "Planifica qué va en prefijo y qué en sufijo antes de empezar"]
            },
            {
                heading: "Proceso",
                content: "",
                steps: [
                    { n: 1, action: "Base", detail: "ilvl alto y el implicit correcto." },
                    { n: 2, action: "Calidad", detail: "Whetstone / Armourer's Scrap / Etcher, o Catalyst en joyería." },
                    { n: 3, action: "Magic", detail: "Transmutation (+ Augmentation)." },
                    { n: 4, action: "Essence → Rare", detail: "Mod garantizado. Alternativa: Regal Orb (con Omens de Coronation) o Alchemy (con Omens de Alchemy)." },
                    { n: 5, action: "Exalted Orbs", detail: "Sinistral/Dextral Exaltation para controlar el tipo; Greater Exaltation añade dos." },
                    { n: 6, action: "Limpiar", detail: "Chaos + Whittling / Erasure, o Annulment con Sinistral/Dextral/Greater Annulment." },
                    { n: 7, action: "Fijar", detail: "Fracturing Orb, Essence of Breach (joyería) o Reforging Bench con Forgemarks." },
                    { n: 8, action: "Valores", detail: "Divine Orb." },
                    { n: 9, action: "Sockets", detail: "Artificer's Orb + Runes / Soul Cores / Idols." },
                    { n: 10, action: "Opcional: corromper", detail: "Vaal Orb, previsualizando con Hinekora's Lock. Irreversible." }
                ],
                tips: []
            }
        ]
    },
    {
        id: "recombinator",
        title: "Recombinator (resumen)",
        category: "Expedition",
        categoryColor: "#c4903a",
        difficulty: "Advanced",
        summary: "Fusiona los mejores mods de dos items en uno usando Artifacts de Expedition.",
        sections: [
            {
                heading: "Cómo funciona",
                content: "Combina dos items de la misma clase. Eliges qué mods pasan al resultado. Si falla, ambos se destruyen.",
                steps: [],
                tips: ["La base del resultado sale al azar entre las dos"]
            },
            {
                heading: "Probabilidades",
                content: "Mods más raros y potentes bajan la probabilidad. Más de 2 mods la hunden. El coste en Artifacts sube con la rareza del mod.",
                steps: [],
                tips: ["Apunta a 2 mods como máximo"]
            }
        ]
    },
    {
        id: "corruption",
        title: "Items corrompidos",
        category: "Vaal",
        categoryColor: "#aa4a4a",
        difficulty: "Beginner",
        summary: "La corrupción es permanente e impredecible. Corrompe solo items terminados.",
        sections: [
            {
                heading: "Qué hace",
                content: "Aplica un efecto aleatorio: puede mejorar, empeorar o no cambiar nada. Después el item no se puede modificar con currency normal.",
                steps: [],
                tips: ["Siempre el último paso", "Previsualiza con Hinekora's Lock", "El Omen of Corruption ya no se obtiene desde 0.5"]
            },
            {
                heading: "Después de corromper",
                content: "Architect's Orb (cambia o destruye un item corrompido), Vaal Cultivation Orb (Uniques), Vaal Siphoner, Crystallised Corruption y Ancient Infuser. Detalle en la pestaña de orbes, sección Corrupción.",
                steps: [],
                tips: []
            }
        ]
    },
    {
        id: "reforging",
        title: "Bench de reciclaje 3 → 1",
        category: "General",
        categoryColor: "#7aaa6a",
        difficulty: "Beginner",
        summary: "Junta 3 items iguales para obtener uno nuevo, o sube de tier Essences, Runes y Liquid Emotions. No confundir con el Reforging Bench de la liga 1.0.",
        sections: [
            {
                heading: "Recetas",
                content: "3 × misma base y misma rareza → item nuevo con mods rehechos (hereda el ilvl más bajo de los tres). También sirve para Waystones, Runes, Essences y Liquid Emotions (sube el tier). Soul Cores y Catalysts dan una variante aleatoria.",
                steps: [],
                tips: ["Los 3 items deben tener exactamente la misma base y rareza", "Usa items de ilvl parecido para no perder nivel"]
            },
            {
                heading: "Dónde",
                content: "En los pueblos de la campaña y en tu hideout, una vez desbloqueado durante la campaña.",
                steps: [],
                tips: []
            }
        ]
    },
    {
        id: "abyss",
        title: "Abyss y mods Desecrated",
        category: "Abyss",
        categoryColor: "#8a7a5a",
        difficulty: "Intermediate",
        summary: "Añade mods ocultos con Abyssal Bones y revélalos eligiendo entre 3 opciones.",
        sections: [
            {
                heading: "Cómo funciona",
                content: "Aplica un Abyssal Bone a un item con hueco libre: añade un mod Desecrated oculto (sin efecto). Al revelarlo eliges 1 de 3 opciones.",
                steps: [],
                tips: ["Essence of the Abyss pone una Mark of the Abyssal Lord en el item", "Los huesos Gnawed llegan solo a ilvl 64: usa Preserved o Ancient en endgame"]
            },
            {
                heading: "Tipos de hueso",
                content: "Jawbone → armas y carcaj. Rib → armadura. Collarbone → amuletos, anillos y cinturones. Preserved Cranium → Jewels. Preserved Vertebrae → Waystones. Tiers: Gnawed / Preserved / Ancient.",
                steps: [],
                tips: []
            },
            {
                heading: "Omens del Abyss",
                content: "Abyssal Echoes: un reroll de las 3 opciones al revelar. Sovereign / Liege / Blackblooded: garantizan un mod de Ulaman / Amanamu / Kurgal (armas y joyería). Sinistral / Dextral Necromancy: solo prefijo / solo sufijo. Putrefaction: sustituye TODOS los mods por hasta 6 ocultos y corrompe el item. Omen of Light: el Annulment solo quita mods Desecrated.",
                steps: [],
                tips: ["Putrefaction es todo o nada: el item queda corrompido"]
            }
        ]
    },
    {
        id: "sockets",
        title: "Sockets, Runes, Soul Cores e Idols",
        category: "Sockets",
        categoryColor: "#6a7aaa",
        difficulty: "Beginner",
        summary: "Añade sockets a armas y armaduras para Runes y Soul Cores, y usa los Idols en casco/pecho/guantes/botas/Sceptre.",
        sections: [
            {
                heading: "Límites de sockets",
                content: "Artificer's Orb (10 Artificer's Shards) añade un socket a un arma o pieza de armadura: hasta 2 en pecho y armas a dos manos, 1 en el resto. Los items corrompidos o únicos pueden superar el límite.",
                steps: [],
                tips: ["Essence of Horror en guantes o botas: +60% efecto de lo socketeado", "Cadigan's Epiphany destruye los sockets de aumento y los convierte en un socket de Jewel"]
            },
            {
                heading: "Runes",
                content: "Las Runes normales tienen 4 tiers (Lesser, normal, Greater, Perfect) y dan resistencias, atributos, recuperación o defensas. Desde 0.5 también hay Ancient Runes, Runes de Runic Ward y Runes que añaden una línea de mods completa. Verisium sirve para Runeforging.",
                steps: [],
                tips: ["Aldur's Legacy convierte un Unique Kalguuran o Ezomyte en una Rune con parte de sus mods. En 1.0 hay 7 nuevas y son Socket-Bound: no pueden volver al Unique del que salieron"]
            },
            {
                heading: "Soul Cores",
                content: "Salen sobre todo del Trial of Chaos. Su efecto cambia mucho según vayan en arma o en armadura.",
                steps: [],
                tips: ["Mira su precio en Economía > Soul Cores antes de usarlas"]
            },
            {
                heading: "Idols",
                content: "Van en casco, pecho, guantes, botas y Sceptre, y el mismo Idol da un efecto distinto según el slot.",
                steps: [],
                tips: ["Salen sobre todo de monstruos poseídos por Azmerian Spirits"]
            }
        ]
    },
    {
        id: "essences",
        title: "Essences (resumen)",
        category: "General",
        categoryColor: "#9a6aaa",
        difficulty: "Beginner",
        summary: "La mejor forma de garantizar un mod. Para la lista completa mira la Tabla de Essences.",
        sections: [
            {
                heading: "Cómo funcionan",
                content: "Lesser, normal y Greater: Magic → Rare con un mod garantizado. Perfect y corruptas: sobre un Rare, quitan un mod aleatorio y añaden el garantizado. El mod depende del tipo de Essence Y del slot.",
                steps: [],
                tips: ["Úsalas en buenas bases (ilvl alto, buen implicit)", "Omen of Sinistral/Dextral Crystallisation controla qué tipo de mod quita la Perfect"]
            }
        ]
    }
]

// ── Agrupación por tipo (filtros y cabeceras de la pestaña Guías) ──
var GROUPS = [
    { id: "basicos",   label: "Básicos"    },
    { id: "equipo",    label: "Por equipo" },
    { id: "mecanicas", label: "Mecánicas"  },
    { id: "ejemplos",  label: "Ejemplos"   }
]
var _GROUP_BY_ID = {
    reading_items: "basicos", general: "basicos", campaign_vs_endgame: "basicos",
    essences: "basicos", essence_table: "basicos", reforging: "basicos", sockets: "basicos",
    jewelry: "equipo", armor: "equipo", weapon_physical: "equipo", weapon_spell: "equipo",
    flasks: "equipo", waystones: "equipo",
    fracturing_strategy: "mecanicas", corruption: "mecanicas", corruption_by_slot: "mecanicas",
    reforging_bench: "mecanicas", liquid_emotions: "mecanicas", recombinator: "mecanicas",
    abyss: "mecanicas"
}
function groupOf(g) {
    if (g.id.indexOf("example_") === 0) return "ejemplos"
    return _GROUP_BY_ID[g.id] || "mecanicas"
}
function groupLabel(id) {
    for (var i = 0; i < GROUPS.length; i++) if (GROUPS[i].id === id) return GROUPS[i].label
    return id
}
