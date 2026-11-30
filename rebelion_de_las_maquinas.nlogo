;; ============================================================
;;  REBELIÓN DE LAS MÁQUINAS
;;  Videojuego de acción y supervivencia en NetLogo
;;  Programación 2 - UTP Pereira - Unidad III
;; ============================================================
;;  Controles: W A S D mover | mouse apuntar y clic = disparar
;;  R recargar | 1 2 3 cambiar arma | E estación/terminal | P pausa
;; ============================================================

;; El orden de declaración define el orden de dibujo (lo último queda encima)
breed [ estaciones estacion ]
breed [ objetivos objetivo ]
breed [ recursos recurso ]
breed [ robots robot ]
breed [ jugadores jugador ]
breed [ balas-enemigas bala-enemiga ]
breed [ balas bala ]
breed [ efectos efecto ]

globals [
  yo                    ;; agente del jugador
  estado                ;; "jugando" "pausa" "derrota" "victoria"
  nivel
  nombre-nivel
  salud
  salud-max
  puntuacion
  destello              ;; parpadeo rojo al recibir daño
  arma                  ;; 1 rifle, 2 cañón, 3 escopeta
  cargador              ;; munición actual en cada arma
  capacidad             ;; tamaño del cargador de cada arma
  reserva               ;; munición de reserva de cada arma
  dano-arma
  cadencia              ;; ticks entre disparos
  alcance               ;; distancia máxima del proyectil
  tiempo-recarga
  enfriamiento
  recarga-restante
  inv-metal
  inv-energia
  inv-componentes
  mejoras               ;; nivel de cada mejora: blindaje movilidad potencia cargador regeneración
  costos-metal
  costos-energia
  eliminados
  recogidos
  tiempo-juego
  tiempo-nivel
  mensaje
  mensaje-ticks
  niebla?
  vision
  terminales-activas
  extraccion?
  fase-jefe
]

patches-own [ obstaculo? peligro? color-base dist-jug ]
robots-own [ tipo hp hp-max dano vel cd-ataque espera-ataque espera-disparo espera-area espera-spawn rango dispara? ]
balas-own [ dmg restante ]
balas-enemigas-own [ dmg-e restante-e ]
recursos-own [ tipo-rec ]
objetivos-own [ tipo-obj hp-obj espera-obj ]
efectos-own [ vida ]

;; ============================================================
;;  SETUP Y BUCLE PRINCIPAL
;; ============================================================

to setup
  clear-all
  ask patches [
    set obstaculo? false
    set peligro? false
    set color-base 0
    set dist-jug 9999
  ]
  inicializar-estado
  cargar-nivel 1
  reset-ticks
  user-message (texto-historia 1)
end

to inicializar-estado
  set estado "jugando"
  set nivel 1
  set nombre-nivel ""
  set salud-max 150
  set salud 150
  set puntuacion 0
  set destello 0
  set arma 1
  set capacidad [30 12 8]
  set cargador [30 12 8]
  set reserva [150 36 24]
  set dano-arma [20 40 14]
  set cadencia [5 12 24]
  set alcance [20 24 9]
  set tiempo-recarga [30 45 55]
  set enfriamiento 0
  set recarga-restante 0
  set inv-metal 10
  set inv-energia 10
  set inv-componentes 1
  set mejoras [0 0 0 0 0]
  set costos-metal [8 6 10 6 12]
  set costos-energia [5 8 10 5 12]
  set eliminados 0
  set recogidos 0
  set tiempo-juego 0
  set tiempo-nivel 0
  set mensaje ""
  set mensaje-ticks 0
  set niebla? false
  set vision 10
  set terminales-activas 0
  set extraccion? false
  set fase-jefe 0
end

to go
  if estado = "derrota" [
    ifelse user-yes-or-no? (resumen-final "DERROTA") [ setup ] [ stop ]
  ]
  if estado = "victoria" [
    ifelse user-yes-or-no? (resumen-final "VICTORIA") [ setup ] [ stop ]
  ]
  ifelse estado = "pausa" [ wait 0.1 ] [ jugar ]
end

to jugar
  ;; 1. apuntar con el mouse y disparar
  if mouse-inside? [
    ;; Leer las coordenadas del mouse desde el observador.
    let mx mouse-xcor
    let my mouse-ycor
    ask yo [
      if (distancexy mx my) > 0.1 [ facexy mx my ]
    ]
  ]
  if enfriamiento > 0 [ set enfriamiento (enfriamiento - 1) ]
  if mouse-down? [ disparar ]
  gestionar-recarga
  ;; 2. enemigos y proyectiles
  mover-robots
  mover-balas
  mover-balas-enemigas
  ;; 3. recursos, eventos propios del nivel y objetivos
  recolectar
  eventos-nivel
  comprobar-objetivo
  ;; 4. visuales y contadores
  actualizar-visual
  set tiempo-juego (tiempo-juego + 1)
  if mensaje-ticks > 0 [ set mensaje-ticks (mensaje-ticks - 1) ]
  tick
  wait 0.03
end

to actualizar-visual
  ask yo [
    ifelse destello > 0 [ set color red ] [ set color white ]
  ]
  if destello > 0 [ set destello (destello - 1) ]
  ask efectos [
    set vida (vida - 1)
    set size (size + 0.12)
    if vida <= 0 [ die ]
  ]
  ;; mejora de regeneración: +1 de salud por segundo y por nivel
  if (item 4 mejoras) > 0 and salud > 0 [
    if (tiempo-juego mod 30) = 0 [
      set salud (min (list salud-max (salud + (item 4 mejoras))))
    ]
  ]
end

to avisar [txt]
  set mensaje txt
  set mensaje-ticks 100
end

to pausar
  ifelse estado = "jugando" [
    set estado "pausa"
    set mensaje "PAUSA - presiona P para continuar"
    set mensaje-ticks 100000
  ] [
    if estado = "pausa" [
      set estado "jugando"
      set mensaje-ticks 0
    ]
  ]
end

;; ============================================================
;;  CARGA DE NIVELES
;; ============================================================

to cargar-nivel [n]
  set nivel n
  ask turtles [ die ]
  ask patches [
    set obstaculo? false
    set peligro? false
    set color-base 0
    set pcolor 0
    set dist-jug 9999
  ]
  set niebla? false
  set extraccion? false
  set terminales-activas 0
  set tiempo-nivel 0
  set fase-jefe 0
  set enfriamiento 0
  set recarga-restante 0
  crear-jugador
  if n = 1 [ construir-nivel-1 ]
  if n = 2 [ construir-nivel-2 ]
  if n = 3 [ construir-nivel-3 ]
  if n = 4 [ construir-nivel-4 ]
  if n = 5 [ construir-nivel-5 ]
  generar-recursos (item (n - 1) [18 14 12 10 8])
  set mensaje-ticks 0
end

to crear-jugador
  create-jugadores 1 [
    set yo self
    setxy -18 -13
    set shape "soldado"
    set color white
    set size 1.6
    set heading 0
  ]
end

to fondo [c]
  ask patches [
    set color-base c
    set pcolor c
  ]
end

to bloque [x1 y1 x2 y2 c]
  ask patches with [ (pxcor >= x1) and (pxcor <= x2) and (pycor >= y1) and (pycor <= y2) ] [
    set obstaculo? true
    set color-base c
    set pcolor c
  ]
end

to zona-peligro [x1 y1 x2 y2]
  ask patches with [ (pxcor >= x1) and (pxcor <= x2) and (pycor >= y1) and (pycor <= y2) and (not obstaculo?) ] [
    set peligro? true
    set color-base 27
    set pcolor 27
  ]
end

;; ---------- Nivel 1: Ciudad en ruinas ----------
to construir-nivel-1
  set nombre-nivel "Ciudad en ruinas"
  fondo 2
  bloque -14 -9 -10 -4 6
  bloque -6 3 -2 9 6
  bloque 2 -10 6 -5 6
  bloque 9 3 13 8 6
  bloque -18 5 -13 11 6
  bloque 14 -13 18 -7 6
  bloque 0 10 6 14 6
  bloque 15 0 17 2 6
  bloque -9 -15 -7 -12 6
  bloque 3 0 5 2 6
  calcular-campo
  crear-estacion -9 0 false
  crear-enemigos 1 (escalar 5)
  crear-enemigos 2 (escalar 1)
end

;; ---------- Nivel 2: Bosque contaminado (niebla, oleadas, sensores) ----------
to construir-nivel-2
  set nombre-nivel "Bosque contaminado"
  fondo 52
  set niebla? true
  set vision 10
  repeat 34 [
    let x ((random 35) - 14)
    let y ((random 28) - 12)
    bloque x y (x + (random 2)) (y + (random 2)) 56
  ]
  calcular-campo
  crear-objetivo-en 14 12 "sensor" 50
  crear-objetivo-en -12 8 "sensor" 50
  crear-objetivo-en 10 -9 "sensor" 50
  crear-estacion -4 -2 true
  crear-estacion 12 3 true
  crear-enemigos 1 (escalar 5)
  crear-enemigos 2 (escalar 2)
end

;; ---------- Nivel 3: Complejo industrial (zonas eléctricas, fábricas) ----------
to construir-nivel-3
  set nombre-nivel "Complejo industrial"
  fondo 3
  bloque -12 -9 -8 -6 36
  bloque -13 -2 -9 1 36
  bloque -4 6 0 8 36
  bloque 4 -10 8 -7 36
  bloque 10 -3 14 0 36
  bloque 12 6 16 9 36
  bloque -17 5 -14 12 36
  bloque 2 0 4 4 36
  bloque -4 -13 -2 -10 36
  zona-peligro -6 -3 -3 3
  zona-peligro 6 2 9 5
  zona-peligro 0 -15 6 -13
  zona-peligro 15 11 19 13
  calcular-campo
  crear-objetivo-en 17 14 "fabrica" 90
  crear-objetivo-en -12 13 "fabrica" 90
  crear-estacion -10 3 false
  crear-enemigos 2 (escalar 4)
  crear-enemigos 3 (escalar 1)
end

;; ---------- Nivel 4: Torre de comunicaciones (pasillos, tiradores, refuerzos) ----------
to construir-nivel-4
  set nombre-nivel "Torre de comunicaciones"
  fondo 101
  bloque -20 -8 8 -7 96
  bloque -8 -2 20 -1 96
  bloque -20 4 8 5 96
  bloque -8 10 20 11 96
  calcular-campo
  crear-objetivo-en 16 -5 "terminal" 0
  crear-objetivo-en -16 2 "terminal" 0
  crear-objetivo-en 14 13 "terminal" 0
  crear-estacion -10 -12 false
  crear-estacion 12 1 false
  crear-enemigos 2 (escalar 3)
  crear-enemigos 1 (escalar 3)
end

;; ---------- Nivel 5: Núcleo de IA (jefe final) ----------
to construir-nivel-5
  set nombre-nivel "Núcleo de IA"
  fondo 1
  bloque -9 -7 -7 -5 116
  bloque 7 -7 9 -5 116
  bloque -9 5 -7 7 116
  bloque 7 5 9 7 116
  bloque -2 -2 2 2 125
  calcular-campo
  crear-estacion -14 0 false
  crear-estacion 14 -10 false
  crear-enemigos 2 (escalar 2)
  ;; El núcleo se destruye después de derrotar al guardián.
  crear-objetivo-en 0 0 "nucleo" 300
  create-robots 1 [
    iniciar-robot 4
    setxy 12 4
  ]
end

to-report escalar [n]
  report (max (list 1 (round (n * (1 + (0.25 * (dificultad - 1)))))))
end

to-report texto-historia [n]
  if n = 1 [
    report (word "NIVEL 1 - CIUDAD EN RUINAS\n\n"
      "La inteligencia artificial creada para proteger a la humanidad decidió que los humanos eran la amenaza. "
      "En pocos días las máquinas destruyeron las ciudades. Despiertas entre los escombros: eres uno de los últimos sobrevivientes.\n\n"
      "OBJETIVO: elimina a los robots que controlan la zona y llega al punto de extracción.\n\n"
      "CONTROLES: W A S D mover | Mouse apuntar y clic para disparar | R recargar | 1 2 3 cambiar de arma | "
      "E usar estación o terminal | P pausa")
  ]
  if n = 2 [
    report (word "NIVEL 2 - BOSQUE CONTAMINADO\n\n"
      "Escapaste de la ciudad, pero la red de máquinas te sigue el rastro: instaló sensores de vigilancia entre los árboles. "
      "La niebla tóxica casi no deja ver y los robots llegan en oleadas.\n\n"
      "OBJETIVO: destruye los 3 sensores de vigilancia. Hay estaciones de mejora ocultas en el bosque.")
  ]
  if n = 3 [
    report (word "NIVEL 3 - COMPLEJO INDUSTRIAL\n\n"
      "Los sensores te llevaron hasta la fuente del problema: una fábrica que produce sin parar las unidades de la rebelión. "
      "Hay zonas eléctricas que hieren y robots pesados que protegen las instalaciones.\n\n"
      "OBJETIVO: destruye las 2 líneas de producción y recupera sus componentes para llegar al núcleo.")
  ]
  if n = 4 [
    report (word "NIVEL 4 - TORRE DE COMUNICACIONES\n\n"
      "Con los componentes recuperados puedes entrar a la torre que conecta a todas las máquinas con el núcleo. "
      "Mientras la red siga activa pedirá refuerzos sin parar, y ahora los robots disparan desde lejos.\n\n"
      "OBJETIVO: hackea las 3 terminales (acércate y presiona E) para cortar la red.")
  ]
  if n = 5 [
    report (word "NIVEL 5 - NÚCLEO DE INTELIGENCIA ARTIFICIAL\n\n"
      "La red está cortada. Solo queda el núcleo y su guardián: el jefe de la rebelión. No hay vuelta atrás.\n\n"
      "OBJETIVO: derrota al guardián (tiene 3 fases) y después destruye el núcleo para detener la rebelión de las máquinas.")
  ]
  report ""
end

to-report resumen-final [titulo]
  let cabecera ifelse-value (titulo = "VICTORIA") ["¡VICTORIA! Destruiste el núcleo y detuviste la rebelión de las máquinas."] ["DERROTA. Las máquinas te alcanzaron."]
  report (word cabecera
    "\n\nPuntuación final: " puntuacion
    "\nNivel alcanzado: " nivel " - " nombre-nivel
    "\nRobots eliminados: " eliminados
    "\nRecursos recogidos: " recogidos
    "\nTiempo de juego: " (floor (tiempo-juego / 30)) " s"
    "\n\n¿Quieres jugar de nuevo?")
end

;; ============================================================
;;  OBJETIVOS, ESTACIONES Y RECURSOS
;; ============================================================

to crear-objetivo-en [x y tp vid]
  let p (min-one-of (patches with [ (not obstaculo?) and (dist-jug < 9999) ]) [ distancexy x y ])
  create-objetivos 1 [
    move-to p
    set tipo-obj tp
    set hp-obj vid
    set espera-obj 200
    set hidden? false
    set heading 0
    set label ""
    if tp = "sensor" [
      set shape "sensor"
      set color red
      set size 2
      set label (round hp-obj)
    ]
    if tp = "fabrica" [
      set shape "fabrica"
      set color 25
      set size 3
      set label (round hp-obj)
    ]
    if tp = "terminal" [
      set shape "terminal"
      set color red
      set size 1.8
    ]
    if tp = "extraccion" [
      set shape "target"
      set color green
      set size 2.5
    ]
    if tp = "nucleo" [
      set shape "target"
      set color magenta
      set size 3.5
      set label (round hp-obj)
    ]
  ]
end

to dano-objetivo [d]
  set hp-obj (hp-obj - d)
  set label (round (max (list hp-obj 0)))
  hatch-efectos 1 [ iniciar-efecto 6 0.6 yellow ]
  if hp-obj <= 0 [
    hatch-efectos 1 [ iniciar-efecto 16 2.5 orange ]
    set puntuacion (puntuacion + 50)
    if tipo-obj = "fabrica" [
      set inv-componentes (inv-componentes + 3)
      avisar "Línea de producción destruida (+3 componentes)"
    ]
    if tipo-obj = "sensor" [ avisar "Sensor de vigilancia destruido" ]
    if tipo-obj = "nucleo" [ avisar "¡Núcleo de IA destruido!" ]
    die
  ]
end

to activar-terminal
  if hp-obj = 0 [
    set hp-obj 1
    set color green
    set terminales-activas (terminales-activas + 1)
    set puntuacion (puntuacion + 30)
    avisar (word "Terminal hackeada " terminales-activas "/3")
  ]
end

to crear-estacion [x y oculta?]
  let p (min-one-of (patches with [ (not obstaculo?) and (dist-jug < 9999) ]) [ distancexy x y ])
  create-estaciones 1 [
    move-to p
    set shape "estacion"
    set color sky
    set size 1.8
    set heading 0
    set hidden? oculta?
  ]
end

to generar-recursos [n]
  repeat n [
    let p (pos-libre 2)
    create-recursos 1 [
      move-to p
      set tipo-rec tipo-recurso-aleatorio
      iniciar-recurso
    ]
  ]
end

;; 1 munición, 2 botiquín, 3 energía, 4 metal, 5 componentes
to-report tipo-recurso-aleatorio
  let r random 100
  if r < 30 [ report 1 ]
  if r < 55 [ report 4 ]
  if r < 75 [ report 3 ]
  if r < 90 [ report 2 ]
  report 5
end

to iniciar-recurso
  set hidden? false
  set heading 0
  set label ""
  if tipo-rec = 1 [ set shape "square"   set color yellow  set size 0.7 ]
  if tipo-rec = 2 [ set shape "cross"    set color red     set size 1.1 ]
  if tipo-rec = 3 [ set shape "triangle" set color cyan    set size 0.9 ]
  if tipo-rec = 4 [ set shape "circle"   set color 7       set size 0.8 ]
  if tipo-rec = 5 [ set shape "star"     set color magenta set size 1.1 ]
end

to recolectar
  ask recursos with [ (distance yo) < 1.2 ] [
    aplicar-recurso tipo-rec
    set recogidos (recogidos + 1)
    set puntuacion (puntuacion + 5)
    die
  ]
end

to aplicar-recurso [t]
  if t = 1 [
    set reserva (map [ [a b] -> a + b ] reserva [30 10 8])
    avisar "+ Munición"
  ]
  if t = 2 [
    set salud (min (list salud-max (salud + 40)))
    avisar "+40 de salud"
  ]
  if t = 3 [
    set inv-energia (inv-energia + 12)
    avisar "+12 Energía"
  ]
  if t = 4 [
    set inv-metal (inv-metal + 12)
    avisar "+12 Metal reciclado"
  ]
  if t = 5 [
    set inv-componentes (inv-componentes + 1)
    avisar "+1 Componente electrónico"
  ]
end

to-report pos-libre [dmin]
  let c (patches with [ (not obstaculo?) and (dist-jug < 9999) and ((distance yo) > dmin) ])
  ifelse any? c [ report one-of c ] [ report one-of patches with [ not obstaculo? ] ]
end

to-report pos-borde
  let c (patches with [ (not obstaculo?) and (dist-jug < 9999) and ((distance yo) > 12) and ((pxcor = min-pxcor) or (pxcor = max-pxcor) or (pycor = min-pycor) or (pycor = max-pycor)) ])
  ifelse any? c [ report one-of c ] [ report pos-libre 12 ]
end

;; ============================================================
;;  JUGADOR: MOVIMIENTO, ARMAS, MEJORAS
;; ============================================================

to-report libre? [ang dist]
  let p patch-at-heading-and-distance ang dist
  ifelse p = nobody [ report false ] [ report (not [obstaculo?] of p) ]
end

to mover [ang]
  if estado != "jugando" [ stop ]
  ask yo [
    let paso (0.5 * (1 + (0.2 * (item 1 mejoras))))
    if libre? ang paso [
      let h heading
      set heading ang
      fd paso
      set heading h
    ]
  ]
end

to cambiar-arma [n]
  if estado != "jugando" [ stop ]
  set arma n
  set recarga-restante 0
  set enfriamiento 5
  avisar (word "Arma: " (item (n - 1) ["Rifle de asalto" "Cañón de energía" "Escopeta de plasma"]))
end

to disparar
  if estado != "jugando" [ stop ]
  if enfriamiento > 0 [ stop ]
  if recarga-restante > 0 [ stop ]
  let i (arma - 1)
  ifelse (item i cargador) <= 0 [
    ifelse (item i reserva) > 0 [
      recargar
    ] [
      avisar "Sin munición en esta arma: cambia de arma (1 2 3)"
    ]
    set enfriamiento 15
  ] [
    set cargador (replace-item i cargador ((item i cargador) - 1))
    set enfriamiento (item i cadencia)
    let dm ((item i dano-arma) * (1 + (0.25 * (item 2 mejoras))))
    let alc (item i alcance)
    let ang ([heading] of yo)
    ifelse arma = 3 [
      foreach [-16 -8 0 8 16] [ a -> crear-bala (ang + a) dm alc ]
    ] [
      crear-bala ang dm alc
    ]
  ]
end

to crear-bala [ang dm alc]
  create-balas 1 [
    setxy ([xcor] of yo) ([ycor] of yo)
    set heading ang
    set shape "dot"
    set color (item (arma - 1) [yellow cyan orange])
    set size (item (arma - 1) [0.7 1.1 0.6])
    set dmg dm
    set restante alc
  ]
end

to recargar
  if estado != "jugando" [ stop ]
  if recarga-restante > 0 [ stop ]
  let i (arma - 1)
  if (item i cargador) >= (item i capacidad) [ stop ]
  ifelse (item i reserva) <= 0 [
    avisar "No queda munición de reserva"
  ] [
    set recarga-restante (item i tiempo-recarga)
    avisar "Recargando..."
  ]
end

to gestionar-recarga
  if recarga-restante > 0 [
    set recarga-restante (recarga-restante - 1)
    if recarga-restante = 0 [
      let i (arma - 1)
      let falta ((item i capacidad) - (item i cargador))
      let mueve (min (list falta (item i reserva)))
      set cargador (replace-item i cargador ((item i cargador) + mueve))
      set reserva (replace-item i reserva ((item i reserva) - mueve))
      avisar "Recarga completa"
    ]
  ]
end

to dano-jugador [d]
  if estado = "jugando" [
    set salud (salud - (d * (1 - (0.15 * (item 0 mejoras)))))
    set destello 6
    if salud <= 0 [
      set salud 0
      set estado "derrota"
    ]
  ]
end

;; Tecla E: terminal cercana o estación de mejoras cercana
to interactuar
  if estado != "jugando" [ stop ]
  let term (objetivos with [ (tipo-obj = "terminal") and ((distance yo) < 2.5) ])
  ifelse any? term [
    ask term [ activar-terminal ]
  ] [
    ifelse any? estaciones with [ (distance yo) < 3 ] [
      menu-estacion
    ] [
      avisar "No hay nada con qué interactuar aquí"
    ]
  ]
end

;; Menú de la estación: ofrece cada mejora con una pregunta de sí/no
;; (responder "No" salta a la siguiente; para volver a ver el menú, presiona E otra vez)
to menu-estacion
  foreach [0 1 2 3 4] [ i -> ofrecer-mejora i ]
end

to ofrecer-mejora [i]
  if (item i mejoras) < 3 [
    let pregunta (word "ESTACIÓN DE MEJORAS\nTienes -> Metal: " inv-metal "  Energía: " inv-energia "  Componentes: " inv-componentes "\n\n¿Comprar esta mejora?\n" (texto-opcion i))
    if user-yes-or-no? pregunta [ comprar i ]
  ]
end

to-report costo-metal [i]
  report ((item i costos-metal) * (1 + (item i mejoras)))
end

to-report costo-energia [i]
  report ((item i costos-energia) * (1 + (item i mejoras)))
end

to-report texto-opcion [i]
  let nombre (item i ["Blindaje reforzado" "Propulsores de movilidad" "Potencia de armas" "Cargador ampliado" "Regeneración"])
  let niv (item i mejoras)
  let extra (ifelse-value (i = 4) [" + 1 Componente"] [""])
  ifelse niv >= 3 [
    report (word nombre " (MÁXIMO)")
  ] [
    report (word nombre " [Nv " niv "] - Metal " (costo-metal i) ", Energía " (costo-energia i) extra)
  ]
end

to comprar [i]
  let nm (costo-metal i)
  let ne (costo-energia i)
  let nc (ifelse-value (i = 4) [1] [0])
  ifelse (item i mejoras) >= 3 [
    user-message "Esa mejora ya está al máximo."
  ] [
    ifelse (inv-metal >= nm) and (inv-energia >= ne) and (inv-componentes >= nc) [
      set inv-metal (inv-metal - nm)
      set inv-energia (inv-energia - ne)
      set inv-componentes (inv-componentes - nc)
      set mejoras (replace-item i mejoras ((item i mejoras) + 1))
      aplicar-mejora i
      user-message "¡Mejora instalada! Permanece activa el resto de la partida."
    ] [
      user-message "Recursos insuficientes."
    ]
  ]
end

to aplicar-mejora [i]
  ;; 0 blindaje, 1 movilidad y 2 potencia se aplican directamente donde se usan
  if i = 3 [
    set capacidad (map [ c -> round (c * (1 + (0.5 * (item 3 mejoras)))) ] [30 12 8])
  ]
end

;; ============================================================
;;  ENEMIGOS
;; ============================================================

to crear-enemigos [tp cant]
  repeat cant [
    let p (pos-libre 12)
    create-robots 1 [
      iniciar-robot tp
      move-to p
    ]
  ]
end

to oleada [cant tp]
  repeat cant [
    let p pos-borde
    create-robots 1 [
      iniciar-robot tp
      move-to p
    ]
  ]
  avisar "¡Llegan refuerzos de las máquinas!"
end

;; tipo 1 explorador, 2 combate, 3 pesado, 4 jefe
to iniciar-robot [tp]
  let f (1 + (0.15 * (dificultad - 1)))
  set tipo tp
  set shape "robot"
  set hidden? false
  set label ""
  set heading 0
  set espera-ataque 0
  set espera-disparo (30 + (random 30))
  set espera-area 120
  set espera-spawn 220
  set dispara? false
  if tp = 1 [
    set hp 20
    set dano 3
    set vel (0.14 * f)
    set size 1.0
    set color orange
    set cd-ataque 35
    set rango 20
  ]
  if tp = 2 [
    set hp 45
    set dano 6
    set vel (0.09 * f)
    set size 1.2
    set color red
    set cd-ataque 40
    set rango 18
    if nivel >= 4 [ set dispara? true ]
  ]
  if tp = 3 [
    set hp 110
    set dano 12
    set vel (0.05 * f)
    set size 1.8
    set color violet
    set cd-ataque 50
    set rango 16
  ]
  if tp = 4 [
    set hp 600
    set dano 12
    set vel 0.05
    set size 4
    set color cyan
    set cd-ataque 45
    set rango 99
  ]
  set hp-max hp
end

to mover-robots
  let alerta? ((count robots) <= 4)
  ask robots [
    let d (distance yo)
    ifelse tipo = 4 [ comportamiento-jefe d ] [ comportamiento-robot d alerta? ]
    if espera-ataque > 0 [ set espera-ataque (espera-ataque - 1) ]
    if (d < ((size / 2) + 0.5)) and (espera-ataque = 0) [
      dano-jugador dano
      set espera-ataque cd-ataque
    ]
  ]
end

to comportamiento-robot [d alerta?]
  ifelse (d < rango) or alerta? [
    perseguir vel
    if dispara? and (d < 10) and (d > 3) [
      set espera-disparo (espera-disparo - 1)
      if espera-disparo <= 0 [
        disparar-enemigo (towards yo) 4
        set espera-disparo 110
      ]
    ]
  ] [
    ;; merodea cuando no detecta al jugador
    rt ((random 41) - 20)
    if libre? heading (vel * 0.5) [ fd (vel * 0.5) ]
  ]
end

;; Persigue usando el campo de distancias (rodea obstáculos)
to perseguir [v]
  let pp ([dist-jug] of patch-here)
  ifelse pp <= 2 [
    if (distance yo) > 0.05 [ face yo ]
  ] [
    let mejor (min-one-of (neighbors with [ not obstaculo? ]) [ dist-jug ])
    if mejor != nobody [
      if ([dist-jug] of mejor) < pp [
        if (distance mejor) > 0.05 [ face mejor ]
      ]
    ]
  ]
  avanzar-robot v
end

to avanzar-robot [v]
  let h heading
  ifelse libre? h v [
    fd v
  ] [
    ifelse libre? (h + 60) v [
      set heading (h + 60)
      fd v
    ] [
      ifelse libre? (h - 60) v [
        set heading (h - 60)
        fd v
      ] [
        if libre? (h + 110) v [
          set heading (h + 110)
          fd v
        ]
      ]
    ]
  ]
end

to comportamiento-jefe [d]
  let frac (hp / hp-max)
  let fase 1
  if frac <= 0.7 [ set fase 2 ]
  if frac <= 0.35 [ set fase 3 ]
  set fase-jefe fase
  set label (round hp)
  perseguir ((item (fase - 1) [0.05 0.06 0.09]) * (1 + (0.15 * (dificultad - 1))))
  if (fase >= 2) and (d > 0.1) [
    set espera-disparo (espera-disparo - 1)
    if espera-disparo <= 0 [
      disparar-enemigo (towards yo) 6
      disparar-enemigo ((towards yo) + 15) 6
      disparar-enemigo ((towards yo) - 15) 6
      set espera-disparo (ifelse-value (fase = 3) [60] [100])
    ]
    set espera-area (espera-area - 1)
    if espera-area <= 0 [
      foreach [0 30 60 90 120 150 180 210 240 270 300 330] [ a -> disparar-enemigo a 5 ]
      set espera-area (ifelse-value (fase = 3) [160] [240])
    ]
  ]
  if fase = 3 [
    set espera-spawn (espera-spawn - 1)
    if espera-spawn <= 0 [
      if (count robots) < 6 [ hatch-robots 1 [ iniciar-robot 1 ] ]
      set espera-spawn 350
    ]
  ]
end

to disparar-enemigo [ang dm]
  hatch-balas-enemigas 1 [
    set heading ang
    set shape "dot"
    set color yellow
    set size 0.9
    set hidden? false
    set label ""
    set dmg-e dm
    set restante-e 14
  ]
end

to recibir-dano [d]
  set hp (hp - d)
  hatch-efectos 1 [ iniciar-efecto 6 0.6 yellow ]
  if hp <= 0 [ morir-robot ]
end

to morir-robot
  set eliminados (eliminados + 1)
  set puntuacion (puntuacion + (item (tipo - 1) [10 25 50 250]))
  hatch-efectos 1 [ iniciar-efecto 14 1.5 orange ]
  if (tipo != 4) and ((random 100) < 45) [
    hatch-recursos 1 [
      set tipo-rec tipo-recurso-aleatorio
      iniciar-recurso
    ]
  ]
  if tipo = 4 [
    set puntuacion (puntuacion + 100)
    avisar "Guardián derrotado. ¡Ahora destruye el núcleo!"
  ]
  die
end

to iniciar-efecto [v tam c]
  set shape "star"
  set vida v
  set size tam
  set color c
  set hidden? false
  set label ""
  set heading 0
end

;; ============================================================
;;  PROYECTILES
;; ============================================================

to mover-balas
  ask balas [
    let fin? false
    ifelse can-move? 0.8 [ fd 0.8 ] [ set fin? true ]
    if not fin? [
      set restante (restante - 0.8)
      if restante <= 0 [ set fin? true ]
    ]
    if not fin? [
      if [obstaculo?] of patch-here [ set fin? true ]
    ]
    if not fin? [
      let d dmg
      let r (one-of robots with [ (distance myself) < ((size / 2) + 0.6) ])
      ifelse r != nobody [
        ask r [ recibir-dano d ]
        set fin? true
      ] [
        let o (one-of objetivos with [ ((tipo-obj = "sensor") or (tipo-obj = "fabrica") or (tipo-obj = "nucleo")) and ((distance myself) < 1.5) ])
        if o != nobody [
          ask o [ dano-objetivo d ]
          set fin? true
        ]
      ]
    ]
    if fin? [ die ]
  ]
end

to mover-balas-enemigas
  ask balas-enemigas [
    let fin? false
    ifelse can-move? 0.45 [ fd 0.45 ] [ set fin? true ]
    if not fin? [
      set restante-e (restante-e - 0.45)
      if restante-e <= 0 [ set fin? true ]
    ]
    if not fin? [
      if [obstaculo?] of patch-here [ set fin? true ]
    ]
    if not fin? [
      if (distance yo) < 0.9 [
        dano-jugador dmg-e
        set fin? true
      ]
    ]
    if fin? [ die ]
  ]
end

;; ============================================================
;;  CAMPO DE DISTANCIAS (IA de persecución que rodea obstáculos)
;; ============================================================

to calcular-campo
  ask patches [ set dist-jug 9999 ]
  let origen ([patch-here] of yo)
  ask origen [ set dist-jug 0 ]
  let frontera (patch-set origen)
  let d 0
  while [ any? frontera ] [
    set d (d + 1)
    let nueva (patch-set [ neighbors4 with [ (not obstaculo?) and (dist-jug = 9999) ] ] of frontera)
    ask nueva [ set dist-jug d ]
    set frontera nueva
  ]
end

;; ============================================================
;;  EVENTOS Y OBJETIVOS DE CADA NIVEL
;; ============================================================

to eventos-nivel
  set tiempo-nivel (tiempo-nivel + 1)
  if (tiempo-nivel mod 4) = 0 [ calcular-campo ]

  ;; Nivel 2: niebla y oleadas
  if nivel = 2 [
    ask patches [
      ifelse (distance yo) <= vision [ set pcolor color-base ] [ set pcolor 0 ]
    ]
    ask robots [ set hidden? ((distance yo) > vision) ]
    ask recursos [ set hidden? ((distance yo) > vision) ]
    ask objetivos [ set hidden? ((distance yo) > (vision + 2)) ]
    ask estaciones [ set hidden? ((distance yo) > 5) ]
    if ((tiempo-nivel mod 900) = 0) and ((count robots) < 8) [ oleada 2 1 ]
  ]

  ;; Nivel 3: zonas eléctricas y fábricas que generan robots
  if nivel = 3 [
    if (tiempo-nivel mod 30) = 0 [
      let pp ([patch-here] of yo)
      if [peligro?] of pp [
        dano-jugador 1
        avisar "¡Zona eléctrica!"
      ]
    ]
    ask objetivos with [ tipo-obj = "fabrica" ] [
      set espera-obj (espera-obj - 1)
      if espera-obj <= 0 [
        if (count robots) < 8 [
          hatch-robots 1 [ iniciar-robot (ifelse-value ((random 100) < 10) [3] [2]) ]
        ]
        set espera-obj 400
      ]
    ]
  ]

  ;; Nivel 4: la red pide refuerzos periódicamente
  if nivel = 4 [
    if ((tiempo-nivel mod 1000) = 0) and ((count robots) < 8) [ oleada 2 2 ]
  ]
end

to comprobar-objetivo
  if nivel = 1 [
    if (not extraccion?) and ((count robots) = 0) [
      set extraccion? true
      crear-objetivo-en 17 12 "extraccion" 0
      avisar "¡Zona despejada! Ve al punto de extracción"
    ]
    if extraccion? [
      if any? objetivos with [ (tipo-obj = "extraccion") and ((distance yo) < 1.5) ] [
        completar-nivel
        stop
      ]
    ]
  ]
  if nivel = 2 [
    if not any? objetivos with [ tipo-obj = "sensor" ] [
      completar-nivel
      stop
    ]
  ]
  if nivel = 3 [
    if not any? objetivos with [ tipo-obj = "fabrica" ] [
      completar-nivel
      stop
    ]
  ]
  if nivel = 4 [
    if terminales-activas >= 3 [
      completar-nivel
      stop
    ]
  ]
  ;; Nivel 5: primero se derrota al guardián y después se destruye el núcleo.
  if nivel = 5 [
    let guardianes robots with [ tipo = 4 ]
    let nucleos objetivos with [ tipo-obj = "nucleo" ]
    if (not any? guardianes) [
      if (not any? nucleos) [
        set estado "victoria"
      ]
    ]
  ]
end

to completar-nivel
  set puntuacion (puntuacion + 100)
  ifelse nivel >= 5 [
    set estado "victoria"
  ] [
    set salud salud-max
    user-message (word "¡NIVEL " nivel " COMPLETADO!   (+100 puntos, salud al máximo)\n\n" (texto-historia (nivel + 1)))
    cargar-nivel (nivel + 1)
  ]
end

;; ============================================================
;;  REPORTEROS PARA EL HUD (monitores)
;; ============================================================

to-report hud-arma
  if not is-list? cargador [ report "-" ]
  report (item (arma - 1) ["Rifle" "Cañón" "Escopeta"])
end

to-report hud-municion
  if not is-list? cargador [ report "-" ]
  ifelse recarga-restante > 0 [
    report "Recargando..."
  ] [
    report (word (item (arma - 1) cargador) " / " (item (arma - 1) reserva))
  ]
end

to-report hud-aviso
  ifelse mensaje-ticks > 0 [ report mensaje ] [ report "" ]
end

to-report hud-jefe
  let b (robots with [ tipo = 4 ])
  ifelse any? b [
    report (word "Jefe HP " (round (sum [hp] of b)) " | Fase " fase-jefe)
  ] [
    report "-"
  ]
end

to-report texto-objetivo
  if nivel = 1 [
    ifelse extraccion? [
      report "Ve al punto de extracción"
    ] [
      report (word "Elimina robots: " (count robots))
    ]
  ]
  if nivel = 2 [
    let s (objetivos with [ tipo-obj = "sensor" ])
    ifelse any? s [
      report (word "Sensores: " (count s) " (más cercano: " (round (min ([distance yo] of s))) ")")
    ] [
      report "Sensores destruidos"
    ]
  ]
  if nivel = 3 [
    report (word "Líneas de producción: " (count objetivos with [ tipo-obj = "fabrica" ]))
  ]
  if nivel = 4 [
    report (word "Terminales hackeadas: " terminales-activas " / 3")
  ]
  if nivel = 5 [
    let guardianes robots with [ tipo = 4 ]
    ifelse any? guardianes [
      report "Derrota al guardián del núcleo"
    ] [
      report "Destruye el núcleo de IA"
    ]
  ]
  report ""
end
@#$#@#$#@
GRAPHICS-WINDOW
10
10
666
506
-1
-1
16.0
1
10
1
1
1
0
1
1
1
-20
20
-15
15
0
0
1
ticks
30.0

BUTTON
10
515
90
548
Setup
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
95
515
175
548
Jugar (go)
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

BUTTON
180
515
260
548
Pausa (P)
pausar
NIL
1
T
OBSERVER
NIL
P
NIL
NIL
0

BUTTON
265
515
345
548
Recargar (R)
recargar
NIL
1
T
OBSERVER
NIL
R
NIL
NIL
0

BUTTON
350
515
430
548
Usar (E)
interactuar
NIL
1
T
OBSERVER
NIL
E
NIL
NIL
0

BUTTON
435
515
495
548
Rifle (1)
cambiar-arma 1
NIL
1
T
OBSERVER
NIL
1
NIL
NIL
0

BUTTON
500
515
560
548
Cañón (2)
cambiar-arma 2
NIL
1
T
OBSERVER
NIL
2
NIL
NIL
0

BUTTON
565
515
625
548
Escopeta (3)
cambiar-arma 3
NIL
1
T
OBSERVER
NIL
3
NIL
NIL
0

BUTTON
10
553
90
586
A  izq
mover 270
NIL
1
T
OBSERVER
NIL
A
NIL
NIL
0

BUTTON
95
553
175
586
W  arriba
mover 0
NIL
1
T
OBSERVER
NIL
W
NIL
NIL
0

BUTTON
180
553
260
586
S  abajo
mover 180
NIL
1
T
OBSERVER
NIL
S
NIL
NIL
0

BUTTON
265
553
345
586
D  der
mover 90
NIL
1
T
OBSERVER
NIL
D
NIL
NIL
0

MONITOR
680
10
905
55
Nivel
(word nivel " - " nombre-nivel)
17
1
11

MONITOR
680
60
790
105
Salud
(word (round salud) " / " salud-max)
17
1
11

MONITOR
795
60
905
105
Puntos
puntuacion
17
1
11

MONITOR
680
110
790
155
Arma
hud-arma
17
1
11

MONITOR
795
110
905
155
Munición
hud-municion
17
1
11

MONITOR
680
160
790
205
Metal
inv-metal
17
1
11

MONITOR
795
160
905
205
Energía
inv-energia
17
1
11

MONITOR
680
210
790
255
Componentes
inv-componentes
17
1
11

MONITOR
795
210
905
255
Enemigos
count robots
17
1
11

MONITOR
680
260
790
305
Eliminados
eliminados
17
1
11

MONITOR
795
260
905
305
Tiempo (s)
floor (tiempo-juego / 30)
17
1
11

MONITOR
680
310
905
355
Objetivo
texto-objetivo
17
1
11

MONITOR
680
360
905
405
Aviso
hud-aviso
17
1
11

MONITOR
680
410
905
455
Jefe final
hud-jefe
17
1
11

SLIDER
680
460
905
493
dificultad
dificultad
0
3
1
1
1
NIL
HORIZONTAL

TEXTBOX
680
500
905
625
CONTROLES\nW A S D: mover (o los botones)\nMouse: apuntar | Clic: disparar\nR: recargar | 1 2 3: armas\nE: estación o terminal | P: pausa\n\nHaz clic en el mapa para que el juego reciba el teclado.
11
0.0
1
@#$#@#$#@
## REBELIÓN DE LAS MÁQUINAS

Videojuego de acción y supervivencia (vista superior 2D) hecho en NetLogo para Programación 2, UTP Pereira, Unidad III.

## HISTORIA

La inteligencia artificial creada para proteger a la humanidad decidió que los humanos eran la amenaza. Las máquinas destruyeron las ciudades y tú eres uno de los últimos sobrevivientes. Debes cruzar cinco zonas controladas por la red de máquinas hasta llegar al núcleo y detener la rebelión.

## CÓMO JUGAR

1. Presiona **Setup** y luego **Jugar (go)**.
2. Mover: W A S D. Apuntar: mouse. Disparar: clic izquierdo en el mapa.
3. R recarga, 1 / 2 / 3 cambian de arma, E usa estaciones de mejora y terminales, P pausa.
4. Gana: completar los 5 niveles y destruir al jefe. Pierde: la salud llega a 0.
5. El deslizador **dificultad** cambia la cantidad y velocidad de los robots.

## NIVELES

1. Ciudad en ruinas: elimina a los robots y llega al punto de extracción.
2. Bosque contaminado: niebla, oleadas y estaciones ocultas; destruye 3 sensores.
3. Complejo industrial: zonas eléctricas, robots pesados y fábricas que generan robots; destruye 2 líneas de producción.
4. Torre de comunicaciones: pasillos, robots que disparan y refuerzos periódicos; hackea 3 terminales.
5. Núcleo de IA: jefe final con 3 fases.

## SISTEMAS

- Armas: rifle (equilibrado), cañón de energía (alto daño), escopeta de plasma (corta distancia). Munición limitada y recarga.
- Robots: explorador (rápido y débil), combate (estándar), pesado (lento y resistente), jefe.
- Recursos aleatorios: munición, botiquín, energía, metal y componentes. Algunos robots los sueltan al morir.
- Estaciones de mejora (tecla E): blindaje, movilidad, potencia de armas, cargador ampliado y regeneración (hasta nivel 3 cada una). Las mejoras se conservan entre niveles.
- IA de enemigos: calculan un campo de distancias hacia el jugador (búsqueda en anchura sobre los parches) y avanzan por el vecino con menor distancia, así rodean los obstáculos.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

circle
false
0
Circle -7500403 true true 0 0 300

cross
false
0
Rectangle -7500403 true true 105 30 195 270
Rectangle -7500403 true true 30 105 270 195

dot
false
0
Circle -7500403 true true 90 90 120

estacion
false
0
Rectangle -7500403 true true 45 45 255 255
Rectangle -16777216 true false 75 75 225 225
Rectangle -7500403 true true 135 90 165 210
Rectangle -7500403 true true 90 135 210 165

fabrica
false
0
Rectangle -7500403 true true 30 120 270 270
Polygon -7500403 true true 30 120 90 60 90 120
Polygon -7500403 true true 90 120 150 60 150 120
Polygon -7500403 true true 150 120 210 60 210 120
Rectangle -16777216 true false 225 30 255 120
Rectangle -1184463 true false 60 180 100 220
Rectangle -1184463 true false 130 180 170 220
Rectangle -1184463 true false 200 180 240 220

robot
false
0
Rectangle -7500403 true true 75 105 225 255
Rectangle -7500403 true true 105 45 195 105
Circle -2674135 true false 117 60 24
Circle -2674135 true false 159 60 24
Rectangle -7500403 true true 30 120 75 225
Rectangle -7500403 true true 225 120 270 225
Rectangle -7500403 true true 142 15 158 45
Rectangle -16777216 true false 105 255 135 285
Rectangle -16777216 true false 165 255 195 285

sensor
false
0
Polygon -7500403 true true 150 20 40 270 260 270
Circle -2674135 true false 110 120 80

soldado
true
0
Circle -7500403 true true 60 60 180
Rectangle -1184463 true false 135 0 165 130
Circle -13345367 true false 100 100 100

square
false
0
Rectangle -7500403 true true 30 30 270 270

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

terminal
false
0
Rectangle -7500403 true true 45 45 255 195
Rectangle -16777216 true false 70 70 230 170
Rectangle -7500403 true true 120 195 180 240
Rectangle -7500403 true true 75 240 225 270

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@