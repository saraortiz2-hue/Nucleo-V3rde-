# Núcleo Verde: Protocolo Lumen

Videojuego de cinco niveles hecho en **NetLogo**. Iara, una técnica de campo, debe recuperar los nodos de memoria de un Arca de conservación mientras los Vigías la persiguen cada vez más rápido.

- Archivo del juego: [`Nucleo_Verde.nlogo`](Nucleo_Verde.nlogo)
- Funciona en **NetLogo Web** y en **NetLogo de escritorio 6.4**.

---

## Historia

### El mundo
Bajo la cordillera, el **Arca Lumen** conserva semillas y especies en **cinco biocúpulas**, cada una con un ecosistema distinto: un invernadero, un archivo submarino, una galería de hongos, una cámara de magma y un dosel exterior. Una tormenta solar dañó el núcleo del Arca y sus sistemas de mantenimiento ahora confunden a todo lo que se mueve con un intruso y sellan las compuertas.

### Los personajes
- **Iara**: técnica de campo del Arca. Conserva una baliza analógica que todavía puede aturdir a las máquinas.
- **Los Vigías**: robots de mantenimiento que enloquecieron. Cada biocúpula tiene su propio tipo: Vigía de riego, Dron sumergido, Recolector de esporas, Centinela térmico y Polilla centinela. Cuanto más profundo avanza Iara, más rápidos son.

### El objetivo
Iara debe cruzar las cinco biocúpulas. En cada una tiene que **recuperar los nodos de memoria** (estrellas amarillas) para que se abra el **portal verde** que lleva a la siguiente. Al reiniciar la quinta biocúpula, el núcleo vuelve a la vida y todos los animales y semillas del Arca quedan a salvo.

---

## Cómo jugar

### Para empezar
1. Abre `Nucleo_Verde.nlogo` en NetLogo.
2. Pulsa **NUEVA PARTIDA**. Aparece la historia del nivel 1; pulsa OK.
3. Pulsa **INICIAR MOVIMIENTO** para activar a los Vigías.

### Controles

| Tecla | Acción |
|---|---|
| **W A S D** | Mover a Iara (arriba, izquierda, abajo, derecha) |
| **E** | Pulso de baliza: aturde a todos los Vigías unos segundos |
| **M** | Activar o apagar el sonido |

### Botones y elementos de la interfaz

| Elemento | Función |
|---|---|
| **NUEVA PARTIDA** | Reinicia el juego desde el nivel 1 |
| **INICIAR MOVIMIENTO** | Pone en marcha a los Vigías (botón permanente; púlsalo otra vez para pausar) |
| **↑ ← ↓ →** (W A S D) | Mueven a Iara también con el mouse |
| **PULSO E** | Usa una carga de baliza |
| **SONIDO (M)** | Activa o apaga el sonido |
| **dificultad** (deslizador) | Multiplica la velocidad de los Vigías (0.5 a 1.5; 1.0 es normal) |
| Monitores | Nivel, ecosistema, nodos recuperados y objetivo, nodos totales, energía, velocidad de los Vigías, portal visible, amenaza del nivel y pulsos de baliza |
| Mensajes de arriba | Dos líneas con la misión del nivel y un consejo sobre su enemigo |

### Reglas
- Reúne los **nodos amarillos** del nivel. Cuando alcanzas el objetivo aparece el **portal verde** en la esquina superior derecha.
- Si tocas a un Vigía o una **zona de peligro** (magma, esporas violeta o barrera de pulsos), pierdes **1 de energía** y vuelves al inicio con protección breve (Iara parpadea).
- Empiezas con **4 de energía**. Al superar un nivel recuperas 1 (máximo 5).
- Cada nodo que recoges **acelera** a los Vigías un 5 %. Cuando aparece el portal, los Vigías entran en alerta máxima y van un 20 % más rápido.
- Recibes cargas de baliza al empezar cada nivel y **una más por cada 3 nodos** recuperados.

### Cómo se gana
Pasa por el portal de los cinco niveles. Al reiniciar la quinta biocúpula aparece el mensaje **"¡LUMEN REACTIVADO!"**.

### Cómo se pierde
Si tu energía llega a **0**, los Vigías cierran las compuertas y aparece el mensaje de **"Energía agotada"**. Pulsa NUEVA PARTIDA para reintentar desde el nivel 1.

---

## Niveles

Los Vigías son más rápidos en cada nivel y cada nivel pide más nodos que el anterior.

| Nivel | Ecosistema | Nodos | Velocidad base | Enemigos |
|---|---|---:|---:|---|
| 1 | Invernadero de Arranque | 4 | 0.10 | 1 Vigía de riego |
| 2 | Archivo de Mareas | 5 | 0.14 | 2 Drones sumergidos |
| 3 | Galería Micelial | 6 | 0.19 | 2 Recolectores de esporas |
| 4 | Cámara Geotérmica | 7 | 0.25 | 3 Centinelas térmicos |
| 5 | Dosel Exterior | 8 | 0.31 | 4 Polillas centinela |

### Nivel 1: Invernadero de Arranque
El primer módulo del Arca. Los riegos automáticos ahora patrullan como vigías entre los bancales. El **Vigía de riego** te persigue de cerca si te acercas. Recoge 4 nodos.

![Nivel 1](img/nivel1.png)

### Nivel 2: Archivo de Mareas
Los registros del Arca están bajo el agua. Una **corriente empuja a Iara hacia el este** y los **Drones sumergidos** fijan tu posición y se lanzan en línea recta. Recoge 5 nodos.

![Nivel 2](img/nivel2.png)

### Nivel 3: Galería Micelial
Los hongos del subsuelo crecieron sin control. Los **Recolectores de esporas** te persiguen y dejan **manchas violeta peligrosas** que tardan en disiparse. Recoge 6 nodos.

![Nivel 3](img/nivel3.png)

### Nivel 4: Cámara Geotérmica
La cámara que da energía al Arca. El **magma** desbordado deja solo dos puentes de basalto para cruzar, y los **Centinelas térmicos** parpadean con un "!" antes de embestir en línea recta. Recoge 7 nodos.

![Nivel 4](img/nivel4.png)

### Nivel 5: Dosel Exterior
La cámara que controla todo el Arca. Cuatro **Polillas centinela** de vuelo errático y muy veloz vigilan una **barrera de pulsos** que alterna entre activa e inactiva. Recoge 8 nodos y llega al portal final.

![Nivel 5](img/nivel5.png)

---

## Creadores

| Nombre completo | Código estudiantil | Correo UTP |
|---|---:|---|
| Nicolas Osorio | 1004775024 | n.osorio1@utp.edu.co |
| Sara Ortiz | 1137061331 | sara.ortiz2@utp.edu.co |

Universidad Tecnológica de Pereira.
