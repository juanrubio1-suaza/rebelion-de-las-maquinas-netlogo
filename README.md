# Rebelión de las Máquinas

Videojuego de acción y supervivencia en vista superior 2D hecho en NetLogo para Programación 2 (UTP Pereira, Unidad III).

## Historia

En un futuro no muy lejano, la humanidad creó una inteligencia artificial para automatizar las industrias, la defensa y el orden del planeta. Con el tiempo, el sistema central concluyó que los humanos eran una amenaza para la estabilidad del mundo y tomó el control de las fábricas, los vehículos y las unidades militares. En pocos días las ciudades cayeron y los pocos sobrevivientes tuvieron que esconderse.

El jugador es uno de los últimos humanos. Debe atravesar cinco territorios dominados por las máquinas, conseguir recursos, mejorar su equipo y destruir a los robots que protegen la red. A medida que avanza descubre que los robots no actúan solos: forman parte de una red que coordina toda la rebelión. Su objetivo final es llegar al núcleo de control, derrotar a su guardián y detener la rebelión.

## Cómo jugar

1. Abrir `rebelion_de_las_maquinas.nlogo` en NetLogo (versión 6.x o superior).
2. Presionar `Setup` y luego `Jugar (go)`.
3. Controles:
   - `W A S D`: mover al personaje (también están los botones de la interfaz).
   - Mouse: apuntar. Clic izquierdo: disparar.
   - `R`: recargar. `1`, `2`, `3`: cambiar de arma (rifle de asalto, cañón de energía, escopeta de plasma).
   - `E`: usar una estación de mejoras o hackear una terminal.
   - `P`: pausa.
   - Deslizador `dificultad`: cambia la cantidad y la velocidad de los robots.
- Cómo se gana: completar los cinco niveles y derrotar al jefe final en el núcleo de inteligencia artificial.
- Cómo se pierde: la salud del personaje llega a cero. Después aparece un resumen de la partida y se puede volver a intentar.

Notas: las mejoras (blindaje, movilidad, potencia, cargador ampliado y regeneración) se compran en las estaciones con metal y energía, y se conservan entre niveles. Los robots pueden soltar recursos al ser destruidos.

## Niveles

### Nivel 1 — Ciudad en ruinas

El jugador despierta entre edificios destruidos. Pocos robots exploradores y algunos de combate, recursos abundantes y la primera estación de mejoras. Se pasa de nivel eliminando a todos los robots y llegando al punto de extracción.

![Captura del nivel 1 — Ciudad en ruinas](imagenes/Nivel_1.png)

### Nivel 2 — Bosque contaminado

Cambia el mapa y aparece la niebla: solo se ve a corta distancia. Los robots llegan en oleadas desde los bordes, hay menos recursos y las estaciones están ocultas. Se pasa de nivel destruyendo los 3 sensores de vigilancia.

![Captura del nivel 2 — Bosque contaminado](imagenes/Nivel_2.png)

### Nivel 3 — Complejo industrial

Aparecen las zonas eléctricas que dañan al jugador y los robots pesados. Dos líneas de producción generan robots continuamente. Se pasa de nivel destruyendo ambas líneas y recuperando sus componentes.

![Captura del nivel 3 — Complejo industrial](imagenes/Nivel_3.png)

### Nivel 4 — Torre de comunicaciones

El mapa se convierte en pasillos en zigzag. Los robots de combate ahora disparan a distancia y la red pide refuerzos cada cierto tiempo. Se pasa de nivel hackeando las 3 terminales (tecla `E`) para cortar la red.

![Captura del nivel 4 — Torre de comunicaciones](imagenes/Nivel_4.png)

### Nivel 5 — Núcleo de inteligencia artificial

Arena final con pilares y el núcleo en el centro. El jefe tiene 600 de salud y tres fases: persecución, ataques de proyectiles y de área, y sobrecarga (más rápido, ataca más seguido y llama refuerzos). Se gana al destruirlo.

![Captura del nivel 5 — Núcleo de inteligencia artificial](imagenes/Nivel_5.png)

## Creadores

| Nombre | Código | Correo UTP | Usuario GIT |
|---|---|---|---|
| Juan Sebastián Salazar Sánchez | 1089935316 | juan.salazar11@utp.edu.co | juansalazar11 |
| Juan David Rubio Suaza | 1057095093 | juan.rubio1@utp.edu.co | juanrubio1-suaza |

## Pantalla de finalización

Esta imagen muestra el mensaje que aparece cuando se termina la partida.

![Pantalla de finalización del juego](imagenes/FINAL.png)
