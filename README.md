# Pradera de Konpeitō

Proyecto final de **Graficación** (Isla de recolección): un juego 3D en Godot 4.7, en el que un pequeño espíritu junta 12 estrellitas de azúcar de colores pastel en una pradera con lagunas antes de que se acabe el tiempo.

Modalidad: **solo** (roles Mundo, Personaje y Juego).

![Boceto](docs/boceto.png)

## Cómo abrirlo

1. Abre Godot 4.7 (estándar) → **Importar** → elige `project.godot`.
2. Pulsa **F5**.

| Tecla | Acción |
|---|---|
| WASD o flechas | Moverse (relativo a la cámara) |
| Espacio | Saltar |
| Q / E | Girar la cámara |
| R | Reiniciar (al ganar o perder) |

## Estructura

Como en las misiones y los Jefes de Mundo, todo el código vive en `alumno/`. Las bibliotecas de las misiones se copian **sin cambios** y el juego las llama.

**Bibliotecas de las misiones**

| Archivo | Misión | Qué aporta al juego |
|---|---|---|
| `alumno/matrices.gd` | M7 · Matrices 3×3 en 2D | Base de `fractales.gd` y del HUD (mover el HUD con una matriz) |
| `alumno/bezier.gd` | M8 · Bézier | Ruta de la libélula (obstáculo 1), ida y vuelta por distancia |
| `alumno/bspline.gd` | M9 · B-spline | Ruta cerrada del remolino de pétalos (obstáculo 2) |
| `alumno/fractales.gd` | M10 · Fractales | Regla recursiva (Koch/Sierpinski) de referencia para los arbustos |
| `alumno/matrices3d.gd` | M11 · Matrices 4×4 | Poses de cada rama de los arbustos fractales |
| `alumno/camara.gd` | M12 · Cámara y proyección | Vista y perspectiva (para explicar la cámara del juego) |
| `alumno/mallas.gd` | M13 · Mallas | Esferas del personaje (`esfera` + `a_arraymesh`) |

**Archivos del proyecto**

```
alumno/plan.gd                 Lo que decidí construir (coincide con el boceto)
alumno/principal.tscn          Escena principal: Ambiente, Sol, Terreno, Agua, Montanas, Arbustos,
                               Estrellas, Personaje, Camara y HUD (se ven y se editan en el editor)
alumno/principal.gd            Reglas del juego: teclas, puntaje, tiempo y estados
alumno/terreno.gd              MUNDO · Terreno con ArrayMesh, normales, UV, colores y colisión (@tool)
alumno/arbusto_fractal.gd      MUNDO · Un arbusto: regla recursiva con matrices 4×4
alumno/arbustos.gd             MUNDO · Coloca los arbustos del boceto (@tool)
alumno/montanas.gd             MUNDO · Montañas nevadas y nubes del fondo (@tool)
alumno/agua.gdshader           MUNDO · Shader del agua (ondas con TIME y bandas de color)
alumno/personaje.gd            PERSONAJE · Movimiento normalizado, salto con gravedad, animación por cuadros clave (@tool)
alumno/camara_seguimiento.gd   PERSONAJE · Cámara en perspectiva que sigue con 1 - exp(-k·dt) (@tool)
alumno/estrella.gd             JUEGO · Estrella con malla propia, recolección por Area3D (@tool)
alumno/estrellas.gd            JUEGO · Coloca las 12 estrellas del boceto (@tool)
alumno/hud.gd                  JUEGO · HUD 2D con primitivas propias y colores en HSV
docs/boceto.png                Boceto de la pradera (vista desde arriba)
```

Los scripts marcados con @tool también corren en el editor, así el terreno, los arbustos, las estrellas y el personaje se ven en la vista 3D sin ejecutar el juego.

Las posiciones de las estrellas, los arbustos y el inicio salen del boceto: `desde_boceto()` en `terreno.gd` convierte píxeles del dibujo a metros (14 px = 1 m).

> `matrices.gd`, `bezier.gd`, `bspline.gd` y `fractales.gd` se recuperaron del `rally.pck` del Jefe de Mundo 2; `matrices3d.gd`, `camara.gd` y `mallas.gd` siguen el código de las Misiones 11 a 13. Si tienes tus archivos originales de esas misiones, cópialos encima con el mismo nombre.

## Avance por piezas

| Rol | Pieza | Estado |
|---|---|---|
| Mundo | Terreno con malla propia (ArrayMesh) | ✅ |
| Mundo | Decoración fractal (arbustos, 3 niveles) | ✅ |
| Mundo | Materiales propios con textura | ✅ (textura de ruido en el pasto) |
| Mundo | Luces con sombras | ✅ (sol direccional + luz ambiental del cielo) |
| Mundo | Shader sencillo | ✅ (agua) |
| Personaje | Movimiento normalizado | ✅ |
| Personaje | Salto con gravedad × delta | ✅ |
| Personaje | Cámara que sigue, suavizada con delta | ✅ |
| Personaje | Animación por cuadros clave | ✅ (provisional, con el cuerpo de esferas) |
| Juego | 12 objetos que se recogen | ✅ |
| Juego | 2 obstáculos por Bézier / B-spline | ⏳ siguiente entrega |
| Juego | Colisiones (recoger y chocar) | ⏳ falta el choque con obstáculos |
| Juego | HUD 2D con puntaje y tiempo | ✅ |
| Juego | Estados jugando / ganaste / perdiste | ✅ |

El personaje es provisional: su aspecto se cambia en `_crear_cuerpo()` de `personaje.gd` sin tocar el movimiento.
