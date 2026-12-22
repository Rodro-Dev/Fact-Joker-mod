# Fact Joker

Mod para **Balatro** que añade un único Joker legendario.

## Dependencias

- **Steamodded**: framework con el que se registra el Joker.
- **Amulet**: dependencia requerida para el manejo de números grandes.

Ambos deben estar instalados y habilitados.

## Efecto

Al final de la evaluación de una mano, si la ciega actual es una **Ciega Jefe**, Fact Joker transforma el Mult actual en su factorial y muestra el mensaje **“Fact!”**.

- Rareza: Legendario (`rarity = 4`).
- **Sin precio configurado**: no se compra en la tienda.
- Se obtiene mediante la carta espectral **Soul**, como los demás Jokers legendarios.
- No se activa en ciegas normales, pequeñas ni grandes.
- No es compatible con Blueprint, para evitar aplicar el factorial dos veces por copia.
- Admite Mult no negativo, incluidos valores decimales mediante la función Gamma.
- No tiene un tope artificial como `170!` o `1e300`; usa `to_big()` cuando está disponible para operar con números grandes. El límite efectivo depende de la representación numérica que proporcione Amulet.

## Instalación

1. Instala **Steamodded** y **Amulet**.
2. Copia la carpeta `FactJoker` completa dentro de `Balatro/Mods/`.
3. Inicia o reinicia Balatro.

La estructura debe quedar así:

```text
Balatro/
└── Mods/
    └── FactJoker/
        ├── manifest.json
        ├── main.lua
        ├── README.md
        └── assets/
            ├── 1x/fact_joker.png
            └── 2x/fact_joker.png
```

## Reemplazar el sprite

Los PNG incluidos son marcadores transparentes para que puedas sustituirlos por tu arte:

- `assets/1x/fact_joker.png`: 71 × 95 píxeles.
- `assets/2x/fact_joker.png`: 142 × 190 píxeles.

Mantén esos nombres y dimensiones al reemplazarlos. El Joker usa la posición `{ x = 0, y = 0 }` del atlas, así que cada PNG debe contener un único sprite.

## Nota técnica

El efecto se ejecuta en `context.final_scoring_step`, usa el Mult vigente en `context.mult` y devuelve la diferencia necesaria para establecer el resultado como su factorial. La parte entera del factorial se calcula mediante multiplicaciones sucesivas con el tipo numérico grande de Amulet (`to_big()` cuando está expuesto).
