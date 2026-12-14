.pragma library

// Paleta y estilo común del overlay: oscuro neutro con un único acento dorado.
// Todos los QML importan este archivo como `Theme` y usan estos tokens en vez de
// colores sueltos, así un cambio de estilo se hace aquí.

// Fondos, de más profundo a más elevado
var bg0 = "#0b0c0f"   // base de ventanas
var bg1 = "#111317"   // paneles, sidebar
var bg2 = "#16191e"   // tarjetas, filas
var bg3 = "#1d2026"   // hover, elementos elevados
var bg4 = "#252930"   // pulsado, campos de texto

// Bordes
var line  = "#24272e" // sutil
var line2 = "#33373f" // marcado

// Texto (blanco cálido → apagado)
var text  = "#ece8e1"
var text2 = "#b5b0a7"
var text3 = "#807c75"
var text4 = "#56534e"

// Acento dorado
var accent     = "#d6b26a"
var accentHi   = "#ecd08f"
var accentDim  = "#9a7f4a"
var accentBg   = "#262014" // fondo de elemento seleccionado
var accentLine = "#5c4a28"

// Semánticos
var pos     = "#6cc49a"
var posBg   = "#12221a"
var posLine = "#2c5a42"
var neg     = "#e06a6a"
var negBg   = "#261313"
var negLine = "#6a2c2c"
var warn    = "#e0a050"
var info    = "#8ec5d6"

// Tipografía
var sans  = "Adwaita Sans"
var serif = "Cinzel"      // títulos, estilo PoE
var mono  = "JetBrainsMono Nerd Font"

// Radios
var r1 = 4
var r2 = 6
var r3 = 10
