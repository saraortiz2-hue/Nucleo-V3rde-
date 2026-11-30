<?xml version="1.0" encoding="utf-8"?><model version="NetLogo 7.0.4" nlw-version="2.16.2 (b307ada7)">
  <code><![CDATA[;; Sonidos con beep (sin extensiones): compatible con NetLogo Web.
globals [ nivel puntos-nivel puntos-totales umbral velocidad-animal velocidad-actual ecosistema mensaje meta-visible? juego-activo? rescatados-totales protegido enemigo-nombre cargas-baliza mision-1 mision-2 sonido-on? hay-sonido? ]
breed [ tecnicos tecnico ]
breed [ centinelas centinela ]
breed [ nodos nodo ]
breed [ salidas salida ]
patches-own [ bloqueado? peligro? corriente-x corriente-y color-base espora-t ]
centinelas-own [ estado temporizador aturdido color-orig choco? ]

;; =====================================================================
;;  NÚCLEO VERDE: PROTOCOLO LUMEN  (con sonidos y mensajes por nivel)
;;  - Mensaje de misión arriba de la pantalla en cada nivel.
;;  - Ventana emergente con la historia al empezar cada nivel.
;;  - Efectos de sonido (versión de escritorio): tecla M los activa o apaga.
;; =====================================================================

to startup
  set hay-sonido? true
  set sonido-on? true
  set juego-activo? false
  set meta-visible? false
  set mision-1 "Pulsa NUEVA PARTIDA y luego INICIAR MOVIMIENTO."
  set mision-2 "Mueve a Iara con W A S D. Pulso de baliza: E. Sonido: M."
  set mensaje mision-1
end

to setup
  clear-all
  set hay-sonido? true
  set sonido-on? true
  set nivel 1
  set puntos-totales 0
  set rescatados-totales 4
  set juego-activo? true
  preparar-nivel
  reset-ticks
end

to preparar-nivel
  set puntos-nivel 0
  set meta-visible? false
  set juego-activo? true
  set protegido 0
  set umbral item (nivel - 1) [4 5 6 7 8]
  set velocidad-animal item (nivel - 1) [0.10 0.14 0.19 0.25 0.31]
  set cargas-baliza item (nivel - 1) [1 1 1 2 2]
  set ecosistema item (nivel - 1) ["Invernadero de Arranque" "Archivo de Mareas" "Galería Micelial" "Cámara Geotérmica" "Dosel Exterior"]
  set enemigo-nombre item (nivel - 1) ["Vigía de riego" "Dron sumergido" "Recolector de esporas" "Centinela térmico" "Polilla centinela"]
  actualizar-velocidad

  ; Mensajes que se muestran arriba de la pantalla durante todo el nivel.
  set mision-1 item (nivel - 1) [
    "NIVEL 1 · Invernadero de Arranque: recoge 4 nodos y llega al portal verde. Un Vigía patrulla la zona."
    "NIVEL 2 · Archivo de Mareas: recoge 5 nodos y llega al portal verde. La corriente te empuja al este."
    "NIVEL 3 · Galería Micelial: recoge 6 nodos y llega al portal verde. Las esporas violeta son peligrosas."
    "NIVEL 4 · Cámara Geotérmica: recoge 7 nodos y llega al portal verde. El magma te devuelve al inicio."
    "NIVEL 5 · Dosel Exterior: recoge 8 nodos y llega al portal verde. La barrera de pulsos alterna."
  ]
  set mision-2 item (nivel - 1) [
    "Vigía de riego: te persigue de cerca. Cada nodo lo acelera; cada 3 nodos ganas un pulso (tecla E)."
    "Drones sumergidos: fijan tu posición y se lanzan en línea recta. Esquívalos de lado o usa el pulso (E)."
    "Recolectores de esporas: te persiguen y dejan manchas que tardan en disiparse. No te detengas."
    "Centinelas térmicos: parpadean (!) y embisten en línea recta. Cruza por los puentes verdes del magma."
    "Polillas centinela: veloces y erráticas. Usa los pasos verdes de la barrera y guarda tu pulso (E)."
  ]
  set mensaje (word mision-1 " " mision-2)

  ask turtles [ die ]
  pintar-zona
  create-tecnicos 1 [
    setxy (min-pxcor + 2) (min-pycor + 2)
    set shape "iara"
    set color [58 132 218]
    set size 2.5
    set heading 0
    set label "IARA"
    set label-color [255 238 201]
  ]
  crear-centinelas
  crear-nodos
  publicar-mensaje
  sonido-inicio
  display
  anunciar-nivel
end

; Ventana emergente con la historia y el objetivo del nivel.
to anunciar-nivel
  let relato item (nivel - 1) [
    "Iara entra al Invernadero de Arranque, el primer módulo del Arca. Los riegos automáticos ahora patrullan como vigías y los nodos de memoria quedaron esparcidos entre los bancales."
    "El Archivo de Mareas guarda los registros del Arca bajo el agua. Las compuertas abiertas crean una corriente constante y los drones sumergidos barren cada pasillo."
    "En la Galería Micelial los hongos del subsuelo crecieron sin control. Los recolectores de esporas confunden a Iara con una intrusa y siembran esporas por donde pasan."
    "La Cámara Geotérmica da energía a toda el Arca. El magma desbordado dejó solo dos puentes de basalto y los centinelas térmicos custodian cada columna."
    "En el Dosel Exterior está la cámara que controla toda el Arca. Cuatro polillas centinela vigilan la última barrera de pulsos: reiniciar el núcleo está a un portal de distancia."
  ]
  let prologo ""
  if nivel = 1 [
    set prologo "Bajo la cordillera, el Arca Lumen conserva semillas y especies en cinco biocúpulas. Una tormenta solar dañó su núcleo y los sistemas de mantenimiento sellaron las compuertas. Iara, técnica de campo, debe recuperar los nodos de memoria y reiniciar el núcleo.\n\n"
  ]
  user-message (word
    "NIVEL " nivel " DE 5 - " ecosistema "\n\n"
    prologo
    relato "\n\n"
    "OBJETIVO: reúne " umbral " nodos amarillos y entra al portal verde.\n"
    "AMENAZA: " enemigo-nombre ". Cada nodo que tomas acelera a los Vigías.\n\n"
    "W A S D mueven a Iara · E pulso de baliza · M sonido")
end

to actualizar-velocidad
  ; La velocidad crece con cada nodo recuperado y se dispara al aparecer el portal.
  let alerta 1 + 0.05 * puntos-nivel
  if meta-visible? [ set alerta alerta * 1.2 ]
  set velocidad-actual velocidad-animal * dificultad * alerta
end

to pintar-zona
  ask patches [
    set bloqueado? false
    set peligro? false
    set corriente-x 0
    set corriente-y 0
    set espora-t 0
  ]
  let tono item (nivel - 1) [55 97 25 27 53]
  ask patches [ set pcolor tono + random 3 - 1 ]
  if nivel = 1 [
    ; Bancales de cultivo y setos con pasos en zigzag.
    ask patches with [(pxcor = -8 or pxcor = 0 or pxcor = 8) and (pycor mod 6 != 0) and abs pycor < 12] [ set bloqueado? true set pcolor 65 ]
    ask patches with [abs (pycor - round (pxcor / 4)) < 1] [ set pcolor 37 ]
    ask patches with [((pxcor + 8) * (pxcor + 8) + (pycor - 7) * (pycor - 7)) < 5] [ set pcolor 45 ]
  ]
  if nivel = 2 [
    ; Agua en movimiento, plataformas de archivo y canales de corriente hacia el este.
    ask patches with [abs pycor <= 1] [ set corriente-x 1 set pcolor 98 ]
    ask patches with [((pxcor + 8) * (pxcor + 8) + (pycor + 7) * (pycor + 7)) < 26] [ set pcolor 57 ]
    ask patches with [((pxcor - 7) * (pxcor - 7) + (pycor - 7) * (pycor - 7)) < 22] [ set pcolor 57 ]
    ask patches with [((pxcor + 2) * (pxcor + 2) + (pycor - 8) * (pycor - 8)) < 15] [ set pcolor 57 ]
    ask patches with [pxcor = -4 and abs pycor > 3 and abs pycor < 12] [ set bloqueado? true set pcolor 5 ]
  ]
  if nivel = 3 [
    ; Galería oscura, paredes de roca y focos de esporas peligrosas.
    ask patches with [((pxcor + 8) * (pxcor + 8) + (pycor - 5) * (pycor - 5)) < 18] [ set pcolor 65 ]
    ask patches with [((pxcor - 7) * (pxcor - 7) + (pycor + 6) * (pycor + 6)) < 15] [ set pcolor 65 ]
    ask patches with [((pxcor + 1) * (pxcor + 1) + (pycor + 1) * (pycor + 1)) < 7] [ set peligro? true set pcolor 15 ]
    ask patches with [pxcor = 5 and abs pycor < 12 and pycor mod 5 != 0] [ set bloqueado? true set pcolor 5 ]
  ]
  if nivel = 4 [
    ; Canales de magma y respiraderos calientes entre columnas de basalto.
    ask patches with [abs (pycor - round (pxcor / 2)) <= 1] [ set peligro? true set pcolor 15 ]
    ; Dos pasos de basalto dejan cruzar el río sin quitarle el peligro al resto.
    ask patches with [pxcor >= -5 and pxcor <= -1 and abs (pycor - round (pxcor / 2)) <= 2] [ set peligro? false set pcolor 55 ]
    ask patches with [pxcor >= 4 and pxcor <= 8 and abs (pycor - round (pxcor / 2)) <= 2] [ set peligro? false set pcolor 55 ]
    ; Obstáculos compactos, separados de los accesos.
    ask patches with [((pxcor + 10) * (pxcor + 10) + (pycor + 9) * (pycor + 9)) < 5] [ set bloqueado? true set pcolor 5 ]
    ask patches with [((pxcor - 10) * (pxcor - 10) + (pycor - 10) * (pycor - 10)) < 5] [ set bloqueado? true set pcolor 5 ]
    ask patches with [pxcor = 0 and abs pycor > 4 and abs pycor < 13] [ set peligro? true set pcolor 25 ]
  ]
  if nivel = 5 [
    ; Enredaderas como muros y una barrera de pulsos que alterna entre activa e inactiva.
    ask patches with [(pxcor = -7 and abs (pycor + 5) <= 2) or (pxcor = 2 and abs (pycor - 7) <= 2) or (pxcor = 9 and abs (pycor + 1) <= 2)] [ set bloqueado? true set pcolor 65 ]
    ask patches with [pycor = 2 and abs pxcor < 12 and not ((pxcor >= -8 and pxcor <= -6) or (pxcor >= 6 and pxcor <= 8))] [ set peligro? true set pcolor 15 ]
    ask patches with [pycor = 2 and ((pxcor >= -8 and pxcor <= -6) or (pxcor >= 6 and pxcor <= 8))] [ set peligro? false set pcolor 55 ]
    ask patches with [((pxcor + 7) * (pxcor + 7) + (pycor + 7) * (pycor + 7)) < 13] [ set pcolor 55 ]
    ask patches with [((pxcor - 8) * (pxcor - 8) + (pycor - 8) * (pycor - 8)) < 16] [ set pcolor 57 ]
    ask patches with [pycor = 2 and ((pxcor >= -8 and pxcor <= -6) or (pxcor >= 6 and pxcor <= 8))] [ set peligro? false set pcolor 55 ]
  ]
  ask patches [ set color-base pcolor ]
end

to crear-centinelas
  create-centinelas item (nivel - 1) [1 2 2 3 4] [
    let sitio one-of patches with [not bloqueado? and not peligro? and distancexy (min-pxcor + 2) (min-pycor + 2) > 9]
    if sitio != nobody [ move-to sitio ]
    set shape item (nivel - 1) ["vigia" "dron" "esporas" "termico" "polilla"]
    set color item (nivel - 1) [[204 99 82] [93 126 138] [161 111 174] [221 107 75] [182 119 192]]
    set color-orig color
    set size 2.0
    set heading random 360
    set estado 0
    set temporizador 20 + random 40
    set aturdido 0
    set choco? false
    set label item (nivel - 1) ["V" "D" "M" "T" "P"]
    set label-color [255 242 218]
  ]
end

to crear-nodos
  create-nodos umbral [
    let sitio one-of patches with [not bloqueado? and not peligro? and distancexy (min-pxcor + 2) (min-pycor + 2) > 4 and distancexy (max-pxcor - 2) (max-pycor - 2) > 3]
    if sitio != nobody [ move-to sitio ]
    set shape "star"
    set color [255 213 106]
    set size 1.25
    set label ""
  ]
end

;; ---------------------------------------------------------------------
;;  CICLO PRINCIPAL
;; ---------------------------------------------------------------------

to go
  ; Permite iniciar desde GO aunque el usuario no haya pulsado SETUP primero.
  if nivel = 0 [ setup ]
  if not juego-activo? [ stop ]
  if protegido > 0 [ set protegido protegido - 1 ]
  actualizar-velocidad
  if nivel = 5 and ticks > 0 and ticks mod 30 = 0 [ alternar-pulso ]
  ask nodos [ set size 1.2 + 0.12 * sin (ticks * 15) ]
  ask salidas [ set size 2.4 + 0.2 * sin (ticks * 15) ]
  ask centinelas [ actuar-centinela ]
  ask patches with [espora-t > 0] [
    set espora-t espora-t - 1
    if espora-t = 0 [ set peligro? false set pcolor color-base ]
  ]
  if nivel = 2 and ticks mod 3 = 0 [ empuje-corriente ]
  ; Latido de alerta cuando un Vigía está muy cerca.
  if ticks mod 20 = 0 and any? tecnicos with [any? centinelas in-radius 4] [ sonido-latido ]
  ; Iara parpadea mientras está protegida.
  ask tecnicos [ set hidden? (protegido > 0 and (protegido mod 4) < 2) ]
  revisar-contactos
  if not juego-activo? [ stop ]
  recoger
  revisar-salida
  if not juego-activo? [ stop ]
  tick
end

to recoger
  ask tecnicos [
    let nodo-cercano one-of nodos in-radius 0.8
    if nodo-cercano != nobody [
      ask nodo-cercano [ die ]
      set puntos-nivel puntos-nivel + 1
      set puntos-totales puntos-totales + 1
      set mensaje (word "Nodo recuperado: " puntos-nivel " / " umbral ". ¡Los Vigías se aceleran!")
      sonido-nodo
      if puntos-nivel mod 3 = 0 [
        set cargas-baliza cargas-baliza + 1
        set mensaje (word mensaje " ¡+1 pulso de baliza!")
      ]
      publicar-mensaje
    ]
  ]
  if not meta-visible? and puntos-nivel >= umbral [
    set meta-visible? true
    set mensaje "¡Meta lista! Los Vigías entran en alerta máxima: corre al portal verde."
    set mision-2 "¡PORTAL ACTIVO! Corre al aro verde de la esquina superior derecha: los Vigías van más rápido."
    crear-salida
    sonido-portal
    publicar-mensaje
  ]
end

to revisar-salida
  if meta-visible? [
    if any? tecnicos with [any? salidas in-radius 1.2] [ avanzar-nivel ]
  ]
end

to avanzar-nivel
  ifelse nivel < 5 [
    sonido-nivel
    set nivel nivel + 1
    if rescatados-totales < 5 [ set rescatados-totales rescatados-totales + 1 ]
    preparar-nivel
    reset-ticks
  ] [
    set juego-activo? false
    set mensaje "¡Lumen reactivado! Las cinco biocúpulas están a salvo."
    set mision-1 "¡VICTORIA! Lumen reactivado: las cinco biocúpulas están a salvo."
    set mision-2 (word "Nodos recuperados en total: " puntos-totales ". Pulsa NUEVA PARTIDA para jugar otra vez.")
    publicar-mensaje
    ask tecnicos [ set label "¡LUMEN ACTIVO!" ]
    sonido-victoria
    display
    user-message (word "¡LUMEN REACTIVADO!\n\nIara recuperó los nodos de las cinco biocúpulas y el Arca vuelve a la vida. Las semillas y los animales están a salvo.\n\nNodos recuperados: " puntos-totales)
  ]
end

;; ---------------------------------------------------------------------
;;  COMPORTAMIENTO DE LOS VIGÍAS (uno distinto por nivel)
;; ---------------------------------------------------------------------

to actuar-centinela
  ifelse aturdido > 0 [
    set aturdido aturdido - 1
    if aturdido = 0 [
      set color color-orig
      set label item (nivel - 1) ["V" "D" "M" "T" "P"]
    ]
  ] [
    let t one-of tecnicos
    let d distance t
    let v velocidad-actual
    if nivel = 1 [ comp-vigia t d v ]
    if nivel = 2 [ comp-dron t d v ]
    if nivel = 3 [ comp-esporas t d v ]
    if nivel = 4 [ comp-termico t d v ]
    if nivel = 5 [ comp-polilla t d v ]
  ]
end

; Nivel 1: patrulla tranquila y persecución corta si te acercas.
to comp-vigia [ t d v ]
  ifelse d < 5 [
    apuntar t 0
    mover-vigia (v * 0.9)
  ] [
    rt (random 41) - 20
    mover-vigia (v * 0.65)
  ]
end

; Nivel 2: fija tu posición cada cierto tiempo y se lanza en línea recta.
to comp-dron [ t d v ]
  set temporizador temporizador - 1
  if temporizador <= 0 [
    apuntar t ((random 21) - 10)
    set temporizador 50 + random 30
  ]
  mover-vigia v
end

; Nivel 3: persigue y deja manchas de esporas que tardan en disiparse.
to comp-esporas [ t d v ]
  ifelse d < 7 [
    apuntar t ((random 31) - 15)
    mover-vigia (v * 0.8)
  ] [
    rt (random 31) - 15
    mover-vigia (v * 0.55)
  ]
  if ticks mod 4 = 0 [ dejar-espora ]
end

to dejar-espora
  ask patch-here [
    if (not bloqueado?) and (not peligro?) and (distancexy (min-pxcor + 2) (min-pycor + 2) > 4) [
      set peligro? true
      set espora-t 75
      set pcolor 117
    ]
  ]
end

; Nivel 4: apunta (parpadea con !), embiste en línea recta y se enfría.
to comp-termico [ t d v ]
  ifelse estado = 0 [
    rt (random 31) - 15
    mover-vigia (v * 0.6)
    if d < 9 [
      set estado 1
      set temporizador 20
      set label "!"
      sonido-alerta
    ]
  ] [
    ifelse estado = 1 [
      set temporizador temporizador - 1
      if temporizador > 7 [ apuntar t 0 ]
      ifelse (temporizador mod 4) < 2 [ set color yellow ] [ set color color-orig ]
      if temporizador <= 0 [
        set estado 2
        set temporizador 14
        set color color-orig
      ]
    ] [
      ifelse estado = 2 [
        mover-vigia (v * 2.6)
        set temporizador temporizador - 1
        if choco? or temporizador <= 0 [
          set estado 3
          set temporizador 50
          set label "T"
        ]
      ] [
        mover-vigia (v * 0.25)
        set temporizador temporizador - 1
        if temporizador <= 0 [ set estado 0 ]
      ]
    ]
  ]
end

; Nivel 5: vuelo errático y muy veloz, con persecución a corta distancia.
to comp-polilla [ t d v ]
  rt (random 91) - 45
  ifelse d < 8 [
    apuntar t ((random 61) - 30)
    mover-vigia (v * 0.95)
  ] [
    mover-vigia (v * 0.7)
  ]
end

to apuntar [ objetivo ruido ]
  if distance objetivo > 0.1 [ set heading (towards objetivo) + ruido ]
end

; Avanza respetando muros y bordes; si choca, gira.
to mover-vigia [ paso ]
  let nx xcor + paso * sin heading
  let ny ycor + paso * cos heading
  ifelse (nx > min-pxcor + 0.5) and (nx < max-pxcor - 0.5) and (ny > min-pycor + 0.5) and (ny < max-pycor - 0.5) and (not [bloqueado?] of patch nx ny) [
    setxy nx ny
    set choco? false
  ] [
    rt (120 + random 120)
    set choco? true
  ]
end

;; ---------------------------------------------------------------------
;;  BALIZA, DAÑO Y PELIGROS
;; ---------------------------------------------------------------------

to usar-baliza
  if juego-activo? [
    ifelse cargas-baliza > 0 [
      set cargas-baliza cargas-baliza - 1
      ask centinelas [
        set aturdido 80
        set color gray
        set label "z"
      ]
      set mensaje "¡Pulso de baliza! Los Vigías quedan aturdidos unos segundos."
      sonido-pulso
    ] [
      set mensaje "Sin cargas de baliza. Recupera 3 nodos para ganar otra."
      sonido-error
    ]
    publicar-mensaje
  ]
end

to revisar-contactos
  if protegido = 0 and any? tecnicos with [any? centinelas in-radius 1.0] [ recibir-dano ]
  if protegido = 0 and any? tecnicos with [[peligro?] of patch-here] [ recibir-dano ]
end

to recibir-dano
  if juego-activo? and protegido = 0 [
    set rescatados-totales rescatados-totales - 1
    set protegido 30
    sonido-golpe
    ask tecnicos [ setxy (min-pxcor + 2) (min-pycor + 2) ]
    ; Los Vigías que estaban cerca del inicio se reubican para no atrapar a Iara.
    ask centinelas with [distancexy (min-pxcor + 2) (min-pycor + 2) < 7] [
      let sitio one-of patches with [not bloqueado? and not peligro? and distancexy (min-pxcor + 2) (min-pycor + 2) > 10]
      if sitio != nobody [ move-to sitio ]
      set estado 0
      set color color-orig
    ]
    ifelse rescatados-totales <= 0 [
      set juego-activo? false
      set mensaje "Energía agotada. Pulsa NUEVA PARTIDA para reintentar."
      set mision-1 "ENERGÍA AGOTADA: los Vigías cerraron las compuertas."
      set mision-2 "Pulsa NUEVA PARTIDA para reintentar desde el nivel 1."
      publicar-mensaje
      sonido-derrota
      display
      user-message "Energía agotada. Los Vigías cerraron las compuertas.\n\nPulsa NUEVA PARTIDA para reintentar."
    ] [
      set mensaje (word "¡Impacto! Energía: " rescatados-totales " / 5. Tienes protección breve.")
      publicar-mensaje
    ]
  ]
end

to alternar-pulso
  ask patches with [pycor = 2 and abs pxcor < 12 and not ((pxcor >= -8 and pxcor <= -6) or (pxcor >= 6 and pxcor <= 8))] [
    set peligro? not peligro?
    ifelse peligro? [set pcolor 15] [set pcolor 55]
  ]
end

to empuje-corriente
  ask tecnicos [
    let paso-x [corriente-x] of patch-here
    let paso-y [corriente-y] of patch-here
    if paso-x != 0 or paso-y != 0 [
      if paso-x > 0 [ set heading 90 ]
      if paso-x < 0 [ set heading 270 ]
      if paso-y > 0 [ set heading 0 ]
      if paso-y < 0 [ set heading 180 ]
      let destino patch-at paso-x paso-y
      if destino != nobody and not [bloqueado?] of destino [ setxy xcor + paso-x ycor + paso-y ]
    ]
  ]
end

to crear-salida
  create-salidas 1 [
    setxy (max-pxcor - 2) (max-pycor - 2)
    set shape "portal"
    set color [75 196 111]
    set size 2.4
    set label "SALIDA"
    set label-color [255 238 201]
  ]
end

;; ---------------------------------------------------------------------
;;  CONTROL DE IARA
;; ---------------------------------------------------------------------

to mover-tecnico [paso-x paso-y]
  if juego-activo? [
    ask tecnicos [
      if paso-x > 0 [ set heading 90 ]
      if paso-x < 0 [ set heading 270 ]
      if paso-y > 0 [ set heading 0 ]
      if paso-y < 0 [ set heading 180 ]
      let destino patch-at paso-x paso-y
      if destino != nobody and not [bloqueado?] of destino [ setxy xcor + paso-x ycor + paso-y ]
    ]
    revisar-contactos
    if juego-activo? [
      recoger
      revisar-salida
    ]
  ]
end

to arriba
  mover-tecnico 0 1
end
to abajo
  mover-tecnico 0 -1
end
to izquierda
  mover-tecnico -1 0
end
to derecha
  mover-tecnico 1 0
end

to publicar-mensaje
  clear-output
  output-print mensaje
end

;; ---------------------------------------------------------------------
;;  SONIDOS
;; ---------------------------------------------------------------------

to alternar-sonido
  ifelse hay-sonido? [
    set sonido-on? not sonido-on?
    ifelse sonido-on?
      [ set mensaje "Sonido activado." sonido-nodo ]
      [ set mensaje "Sonido desactivado." ]
  ] [
    set mensaje "Esta versión (web) no tiene sonido. Usa la versión de escritorio."
  ]
  publicar-mensaje
end

; Sonidos con beep: funcionan en NetLogo Web y en NetLogo de escritorio.
to pitar [ veces ]
  if sonido-on? [
    repeat veces [
      beep
      wait 0.06
    ]
  ]
end

to sonido-nodo
  pitar 1
end

to sonido-portal
  pitar 3
end

to sonido-golpe
  pitar 2
end

to sonido-pulso
  pitar 2
end

to sonido-error
  pitar 1
end

to sonido-alerta
  pitar 1
end

to sonido-latido
  ; Sin sonido: evita pitidos continuos.
end

to sonido-inicio
  pitar 1
end

to sonido-nivel
  pitar 3
end

to sonido-victoria
  pitar 5
end

to sonido-derrota
  pitar 3
end]]></code>
  <widgets>
    <view x="20" wrappingAllowedX="false" y="105" frameRate="30" minPycor="-15" height="350" showTickCounter="true" patchSize="11" fontSize="10" wrappingAllowedY="false" width="349" tickCounterLabel="ticks" maxPycor="15" updateMode="1" maxPxcor="15" minPxcor="-15"/>
    <button x="390" y="105" height="40" disableUntilTicks="false" forever="false" kind="Observer" display="NUEVA PARTIDA" width="155" sizeVersion="0">setup</button>
    <button x="550" y="105" height="40" disableUntilTicks="false" forever="true" kind="Observer" display="INICIAR MOVIMIENTO" width="170" sizeVersion="0">go</button>
    <button x="485" actionKey="W" y="155" height="35" disableUntilTicks="false" forever="false" kind="Observer" display="↑  W" width="55" sizeVersion="0">arriba</button>
    <button x="425" actionKey="A" y="195" height="35" disableUntilTicks="false" forever="false" kind="Observer" display="←  A" width="55" sizeVersion="0">izquierda</button>
    <button x="485" actionKey="S" y="195" height="35" disableUntilTicks="false" forever="false" kind="Observer" display="↓  S" width="55" sizeVersion="0">abajo</button>
    <button x="545" actionKey="D" y="195" height="35" disableUntilTicks="false" forever="false" kind="Observer" display="→  D" width="55" sizeVersion="0">derecha</button>
    <button x="610" actionKey="E" y="155" height="75" disableUntilTicks="false" forever="false" kind="Observer" display="PULSO  E" width="110" sizeVersion="0">usar-baliza</button>
    <monitor x="390" precision="0" y="245" height="45" fontSize="11" display="Nivel" width="100" sizeVersion="0">nivel</monitor>
    <monitor x="495" precision="0" y="245" height="45" fontSize="11" display="Ecosistema" width="225" sizeVersion="0">ecosistema</monitor>
    <monitor x="390" precision="0" y="295" height="45" fontSize="11" display="Nodos recuperados / objetivo" width="160" sizeVersion="0">(word puntos-nivel " / " umbral)</monitor>
    <monitor x="555" precision="0" y="295" height="45" fontSize="11" display="Nodos del núcleo" width="165" sizeVersion="0">puntos-totales</monitor>
    <monitor x="390" precision="0" y="345" height="45" fontSize="11" display="Energía de Iara" width="160" sizeVersion="0">rescatados-totales</monitor>
    <monitor x="555" precision="2" y="345" height="45" fontSize="11" display="Velocidad de los Vigías" width="165" sizeVersion="0">velocidad-actual</monitor>
    <monitor x="390" precision="0" y="395" height="45" fontSize="11" display="Portal visible" width="330" sizeVersion="0">ifelse-value meta-visible? ["Sí"] ["Todavía no"]</monitor>
    <output x="390" y="445" height="95" fontSize="11" width="330"/>
    <note x="20" y="5" height="33" backgroundDark="0" fontSize="18" width="700" markdown="false" textColorLight="-6459832" backgroundLight="0">NÚCLEO VERDE: PROTOCOLO LUMEN</note>
    <monitor x="20" precision="0" y="42" height="30" fontSize="11" width="700" sizeVersion="0">mision-1</monitor>
    <monitor x="20" precision="0" y="74" height="30" fontSize="11" width="700" sizeVersion="0">mision-2</monitor>
    <monitor x="20" precision="0" y="465" height="45" fontSize="11" display="Amenaza del nivel" width="180" sizeVersion="0">enemigo-nombre</monitor>
    <monitor x="205" precision="0" y="465" height="45" fontSize="11" display="Pulsos de baliza (E)" width="165" sizeVersion="0">cargas-baliza</monitor>
    <slider x="20" step="0.1" y="520" max="1.5" display="dificultad" height="33" min="0.5" direction="Horizontal" default="1" variable="dificultad" width="350" sizeVersion="0"/>
    <button x="20" actionKey="M" y="560" height="32" disableUntilTicks="false" forever="false" kind="Observer" display="SONIDO  (M)" width="350" sizeVersion="0">alternar-sonido</button>
    <note x="20" y="600" height="50" backgroundDark="0" fontSize="11" width="350" markdown="false" textColorLight="-16777216" backgroundLight="0">Rojo/naranja: peligro. Violeta: esporas. Aro verde: salida. Más dificultad = Vigías más veloces (1.0 es normal).</note>
  </widgets>
  <info># Núcleo Verde: Protocolo Lumen

## Historia
Bajo la cordillera, el Arca Lumen conserva semillas y especies en cinco biocúpulas. Una tormenta solar dañó su núcleo: los sistemas de mantenimiento confunden a sus habitantes con intrusos y sellan las compuertas. Iara, técnica de campo, aún conserva una baliza analógica. Debe recuperar los nodos de memoria, atravesar cada ecosistema y reiniciar el núcleo antes de que se apague la red de conservación.

## Cómo jugar
- Pulsa **NUEVA PARTIDA** y luego **INICIAR MOVIMIENTO** para activar a los Vigías.
- Al empezar cada nivel aparece una ventana con la historia y el objetivo. Pulsa OK para continuar.
- Arriba de la pantalla hay siempre dos líneas: la misión del nivel y un consejo sobre su enemigo.
- Usa **W A S D** para mover a Iara. **E** lanza el pulso de baliza que aturde a los Vigías. **M** activa o apaga el sonido.
- Reúne los nodos amarillos. Al alcanzar el objetivo aparece el portal verde de salida.
- Evita a los Vigías y las zonas rojas. Un impacto cuesta una unidad de energía.
- Se gana al reiniciar las cinco biocúpulas y se pierde si la energía llega a cero.

## Sonidos
Pitidos (beep) al recoger un nodo, al activarse el portal, al recibir un golpe, al usar el pulso, al subir de nivel, al ganar y al perder, y un aviso cuando el Centinela térmico va a embestir. Funciona en NetLogo Web y en escritorio. La tecla M activa o apaga el sonido.

## Niveles
| Nivel | Ecosistema | Nodos | Velocidad base | Enemigos |
|---|---|---:|---:|---|
| 1 | Invernadero de Arranque | 4 | 0,10 | 1 Vigía de riego |
| 2 | Archivo de Mareas | 5 | 0,14 | 2 Drones sumergidos |
| 3 | Galería Micelial | 6 | 0,19 | 2 Recolectores de esporas |
| 4 | Cámara Geotérmica | 7 | 0,25 | 3 Centinelas térmicos |
| 5 | Dosel Exterior | 8 | 0,31 | 4 Polillas centinela |

## Creadores

| Nombre completo | Código estudiantil | Correo UTP |
|---|---:|---|
| Nicolas Osorio | 1004775024 | n.osorio1@utp.edu.co |
| Sara Ortiz | 1137061331 | sara.ortiz2@utp.edu.co |</info>
  <turtleShapes>
    <shape name="default" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="5"/>
        <point x="40" y="250"/>
        <point x="150" y="205"/>
        <point x="260" y="250"/>
      </polygon>
    </shape>
    <shape name="dron" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="105" y="160"/>
        <point x="40" y="220"/>
        <point x="55" y="250"/>
        <point x="105" y="215"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="195" y="160"/>
        <point x="260" y="220"/>
        <point x="245" y="250"/>
        <point x="195" y="215"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="5"/>
        <point x="195" y="70"/>
        <point x="205" y="210"/>
        <point x="175" y="285"/>
        <point x="125" y="285"/>
        <point x="95" y="210"/>
        <point x="105" y="70"/>
      </polygon>
      <circle x="125" y="60" marked="false" color="-1" diameter="50" filled="true"/>
      <circle x="138" y="74" marked="false" color="255" diameter="24" filled="true"/>
      <line endX="150" startY="120" marked="false" color="255" endY="270" startX="150"/>
    </shape>
    <shape name="esporas" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="70" y="200"/>
        <point x="40" y="270"/>
        <point x="80" y="285"/>
        <point x="105" y="215"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="230" y="200"/>
        <point x="260" y="270"/>
        <point x="220" y="285"/>
        <point x="195" y="215"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="130" y="210"/>
        <point x="120" y="290"/>
        <point x="150" y="270"/>
        <point x="180" y="290"/>
        <point x="170" y="210"/>
      </polygon>
      <circle x="50" y="20" marked="true" color="-1920102913" diameter="200" filled="true"/>
      <circle x="95" y="70" marked="false" color="-1" diameter="45" filled="true"/>
      <circle x="170" y="100" marked="false" color="-1" diameter="35" filled="true"/>
      <circle x="110" y="150" marked="false" color="-1" diameter="30" filled="true"/>
      <circle x="120" y="38" marked="false" color="255" diameter="22" filled="true"/>
      <circle x="158" y="38" marked="false" color="255" diameter="22" filled="true"/>
    </shape>
    <shape name="iara" rotatable="true" editableColorIndex="0">
      <rectangle endX="75" startY="135" marked="false" color="-528509185" endY="205" startX="45" filled="true"/>
      <rectangle endX="255" startY="135" marked="false" color="-528509185" endY="205" startX="225" filled="true"/>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="70" y="130"/>
        <point x="230" y="130"/>
        <point x="215" y="255"/>
        <point x="85" y="255"/>
      </polygon>
      <circle x="105" y="70" marked="false" color="-528509185" diameter="90" filled="true"/>
      <polygon color="255" filled="true" marked="false">
        <point x="102" y="120"/>
        <point x="100" y="80"/>
        <point x="130" y="50"/>
        <point x="170" y="50"/>
        <point x="200" y="80"/>
        <point x="198" y="120"/>
        <point x="150" y="90"/>
      </polygon>
      <circle x="125" y="165" marked="false" color="-303222273" diameter="50" filled="true"/>
      <circle x="118" y="158" marked="false" color="255" diameter="64" filled="false"/>
    </shape>
    <shape name="polilla" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="190"/>
        <point x="90" y="270"/>
        <point x="140" y="290"/>
        <point x="150" y="250"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="190"/>
        <point x="210" y="270"/>
        <point x="160" y="290"/>
        <point x="150" y="250"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="140"/>
        <point x="40" y="20"/>
        <point x="5" y="120"/>
        <point x="60" y="200"/>
        <point x="150" y="190"/>
      </polygon>
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="140"/>
        <point x="260" y="20"/>
        <point x="295" y="120"/>
        <point x="240" y="200"/>
        <point x="150" y="190"/>
      </polygon>
      <circle x="40" y="80" marked="false" color="-1" diameter="45" filled="true"/>
      <circle x="215" y="80" marked="false" color="-1" diameter="45" filled="true"/>
      <polygon color="255" filled="true" marked="false">
        <point x="140" y="70"/>
        <point x="160" y="70"/>
        <point x="165" y="230"/>
        <point x="150" y="260"/>
        <point x="135" y="230"/>
      </polygon>
      <circle x="138" y="62" marked="false" color="-684578305" diameter="24" filled="true"/>
      <line endX="110" startY="72" marked="false" color="255" endY="5" startX="145"/>
      <line endX="190" startY="72" marked="false" color="255" endY="5" startX="155"/>
    </shape>
    <shape name="portal" rotatable="false" editableColorIndex="0">
      <circle x="30" y="30" marked="true" color="-1920102913" diameter="240" filled="true"/>
      <circle x="70" y="70" marked="false" color="255" diameter="160" filled="true"/>
      <circle x="105" y="105" marked="true" color="-1920102913" diameter="90" filled="true"/>
      <circle x="15" y="15" marked="false" color="-1" diameter="270" filled="false"/>
    </shape>
    <shape name="termico" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="150" y="0"/>
        <point x="180" y="80"/>
        <point x="255" y="40"/>
        <point x="220" y="120"/>
        <point x="300" y="150"/>
        <point x="220" y="180"/>
        <point x="255" y="260"/>
        <point x="180" y="220"/>
        <point x="150" y="300"/>
        <point x="120" y="220"/>
        <point x="45" y="260"/>
        <point x="80" y="180"/>
        <point x="0" y="150"/>
        <point x="80" y="120"/>
        <point x="45" y="40"/>
        <point x="120" y="80"/>
      </polygon>
      <circle x="95" y="95" marked="false" color="-303222273" diameter="110" filled="true"/>
      <circle x="135" y="110" marked="false" color="255" diameter="30" filled="true"/>
    </shape>
    <shape name="vigia" rotatable="true" editableColorIndex="0">
      <polygon color="-1920102913" filled="true" marked="true">
        <point x="140" y="0"/>
        <point x="160" y="0"/>
        <point x="165" y="70"/>
        <point x="135" y="70"/>
      </polygon>
      <rectangle endX="60" startY="140" marked="true" color="-1920102913" endY="160" startX="10" filled="true"/>
      <rectangle endX="290" startY="140" marked="true" color="-1920102913" endY="160" startX="240" filled="true"/>
      <circle x="60" y="60" marked="true" color="-1920102913" diameter="180" filled="true"/>
      <circle x="40" y="40" marked="false" color="255" diameter="220" filled="false"/>
      <circle x="100" y="100" marked="false" color="-1" diameter="100" filled="true"/>
      <circle x="130" y="120" marked="false" color="255" diameter="40" filled="true"/>
    </shape>
  </turtleShapes>
  <linkShapes>
    <shape name="default" curviness="0">
      <lines>
        <line x="-0.2" visible="false">
          <dash value="0"/>
          <dash value="1"/>
        </line>
        <line x="0" visible="true">
          <dash value="1"/>
          <dash value="0"/>
        </line>
        <line x="0.2" visible="false">
          <dash value="0"/>
          <dash value="1"/>
        </line>
      </lines>
      <indicator>
        <shape name="link direction" rotatable="true" editableColorIndex="0">
          <line endX="90" startY="150" marked="true" color="-1920102913" endY="180" startX="150"/>
          <line endX="210" startY="150" marked="true" color="-1920102913" endY="180" startX="150"/>
        </shape>
      </indicator>
    </shape>
  </linkShapes>
</model>
