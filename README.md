# Pradera de Konpeitō

Proyecto final de **Graficación** (Isla de recolección): un juego 3D en Godot 4.7, en el que una bolita gris con ojos color crema junta 12 estrellitas de azúcar de colores pastel en una pradera con lagunas antes de que se acabe el tiempo.

Modalidad: **solo** (roles Mundo, Personaje y Juego).

![Boceto](docs/boceto.png)

## Cómo abrirlo

1. Abre Godot 4.7 (estándar) → **Importar** → elige `project.godot`.
2. Pulsa **F5**.

| Tecla | Acción |
|---|---|
| WASD o flechas | Moverse (relativo a la cámara) |
| Doble toque en una dirección | Impulso: corre 2.4 veces más rápido un momento |
| Espacio | Saltar |
| Q / E | Girar la cámara |
| R | Reiniciar (al ganar o perder) |

## Estructura

Como en las misiones y los Jefes de Mundo, todo el código vive en `alumno/`. Las bibliotecas de las misiones se copian **sin cambios** y el juego las llama.

**Bibliotecas de las misiones**

| Archivo | Misión | Qué aporta al juego |
|---|---|---|
| `alumno/matrices.gd` | M7 · Matrices 3×3 en 2D | Base de `fractales.gd` y del HUD (mover el HUD con una matriz) |
| `alumno/bezier.gd` | M8 · Bézier | Ruta de la libélula (obstáculo 1), ida y vuelta por distancia; largo y punto a una distancia para las piedras |
| `alumno/bspline.gd` | M9 · B-spline | Circuito cerrado de las piedras que ruedan (obstáculo 2) |
| `alumno/fractales.gd` | M10 · Fractales | Regla recursiva (Koch/Sierpinski) de referencia para los arbustos |
| `alumno/matrices3d.gd` | M11 · Matrices 4×4 | Poses de cada rama de los arbustos fractales |
| `alumno/camara.gd` | M12 · Cámara y proyección | Vista y perspectiva (para explicar la cámara del juego) |
| `alumno/mallas.gd` | M13 · Mallas | Esferas del personaje, la libélula y las piedras (`esfera`, `malla_caja`, `normales_suaves`, `a_arraymesh`) |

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
alumno/personaje.gd            PERSONAJE · Bolita gris: movimiento normalizado, impulso por doble toque, salto con gravedad,
                               animación por cuadros clave (@tool)
alumno/camara_seguimiento.gd   PERSONAJE · Cámara en perspectiva que sigue con 1 - exp(-k·dt) (@tool)
alumno/estrella.gd             JUEGO · Estrella con malla propia, recolección por Area3D (@tool)
alumno/estrellas.gd            JUEGO · Coloca las 12 estrellas del boceto (@tool)
alumno/libelula.gd             JUEGO · Obstáculo 1: libélula por una Bézier, ida y vuelta por distancia (@tool)
alumno/piedras.gd              JUEGO · Obstáculo 2: piedras que ruedan por una B-spline cerrada (@tool)
alumno/hud.gd                  JUEGO · HUD 2D con primitivas propias y colores en HSV
docs/boceto.png                Boceto de la pradera (vista desde arriba)
```

Los scripts marcados con @tool también corren en el editor, así el terreno, los arbustos, las estrellas y el personaje se ven en la vista 3D sin ejecutar el juego.

Las posiciones de las estrellas, los arbustos y el inicio salen del boceto: `desde_boceto()` en `terreno.gd` convierte píxeles del dibujo a metros (14 px = 1 m).

> `matrices.gd`, `bezier.gd`, `bspline.gd` y `fractales.gd` se recuperaron del `rally.pck` del Jefe de Mundo 2; `matrices3d.gd`, `camara.gd` y `mallas.gd` siguen el código de las Misiones 11 a 13. Si tienes tus archivos originales de esas misiones, cópialos encima con el mismo nombre.

## Reglas

- Junta las 12 estrellas antes de que pasen 90 segundos: **«¡Pradera dulce!»**.
- Si el tiempo llega a 0: **«Se puso el sol...»**.
- Chocar con la libélula o con una piedra resta 5 segundos y te empuja. Después de un choque hay 1.2 s sin choques, así cada contacto cuenta una vez.
- Choque = la distancia entre el centro del personaje y el centro del obstáculo es menor que la suma de sus radios.

## Piezas

| Rol | Pieza | Dónde |
|---|---|---|
| Mundo | Terreno con malla propia (ArrayMesh) | `terreno.gd` |
| Mundo | Decoración fractal (arbustos, 3 niveles) | `arbusto_fractal.gd`, `arbustos.gd` |
| Mundo | Materiales propios con textura | `terreno.gd` (textura de ruido), `estrella.gd`, `piedras.gd` |
| Mundo | Luces con sombras | Nodos `Sol` (direccional con sombras) y `Ambiente` |
| Mundo | Shader sencillo | `agua.gdshader` (ondas con TIME y bandas) |
| Personaje | Movimiento normalizado + impulso | `personaje.gd` |
| Personaje | Salto con gravedad × delta | `personaje.gd` |
| Personaje | Cámara que sigue, suavizada con delta | `camara_seguimiento.gd` |
| Personaje | Animación por cuadros clave | `personaje.gd` (caminar, reposo, salto, impulso) |
| Juego | 12 objetos que se recogen | `estrella.gd`, `estrellas.gd` |
| Juego | 2 obstáculos por Bézier / B-spline | `libelula.gd`, `piedras.gd` |
| Juego | Colisiones (recoger y chocar) | `estrella.gd` (Area3D), `principal.gd` (esferas) |
| Juego | HUD 2D con puntaje y tiempo | `hud.gd` |
| Juego | Estados jugando / ganaste / perdiste | `principal.gd`, `hud.gd` |

## Cambiar el personaje

Todo el aspecto está en `alumno/personaje.gd`:

- **Constantes de «Aspecto del personaje»** (arriba del archivo): `RADIO`, `COLOR_CUERPO`, `COLOR_OJO`, `COLOR_PUPILA`, `TAMANO_OJO` y `SEPARACION_OJOS`.
- **`_crear_cuerpo()`** (entre las líneas `=====`): las piezas que se ven. Cada pieza es un `MeshInstance3D` hijo de `_cuerpo`.
- Si cambias el tamaño mucho, ajusta también la cápsula de colisión en `_ready()` (`capsula.radius` y `capsula.height`) y `RADIO_PERSONAJE` en `principal.gd`, que se usa para los choques.

## Exportar a web

1. **Proyecto → Exportar… → Agregar… → Web** (si pide plantillas, **Gestionar plantillas → Descargar**).
2. Desactiva **Soporte de hilos** (Thread Support) para que funcione en GitHub Pages.
3. **Exportar proyecto** a una carpeta nueva, por ejemplo `web/`, con el nombre `index.html`.
4. Publica la carpeta (GitHub Pages o itch.io) y pega ese enlace en la entrega.
