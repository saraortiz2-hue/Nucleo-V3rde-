;; Sonidos con beep (sin extensiones): compatible con NetLogo Web.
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
end
@#$#@#$#@
GRAPHICS-WINDOW
20
105
370
455
-1
-1
11.0
1
10
1
1
1
1
0
0
0
-15
15
-15
15
1
1
1
ticks
30.0

BUTTON
390
105
545
145
NUEVA PARTIDA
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
550
105
720
145
INICIAR MOVIMIENTO
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
485
155
540
190
↑  W
arriba
NIL
1
T
OBSERVER
NIL
W
NIL
NIL
1

BUTTON
425
195
480
230
←  A
izquierda
NIL
1
T
OBSERVER
NIL
A
NIL
NIL
1

BUTTON
485
195
540
230
↓  S
abajo
NIL
1
T
OBSERVER
NIL
S
NIL
NIL
1

BUTTON
545
195
600
230
→  D
derecha
NIL
1
T
OBSERVER
NIL
D
NIL
NIL
1

BUTTON
610
155
720
230
PULSO  E
usar-baliza
NIL
1
T
OBSERVER
NIL
E
NIL
NIL
1

MONITOR
390
245
490
290
Nivel
nivel
0
1
11

MONITOR
495
245
720
290
Ecosistema
ecosistema
0
1
11

MONITOR
390
295
550
340
Nodos recuperados / objetivo
(word puntos-nivel " / " umbral)
0
1
11

MONITOR
555
295
720
340
Nodos del núcleo
puntos-totales
0
1
11

MONITOR
390
345
550
390
Energía de Iara
rescatados-totales
0
1
11

MONITOR
555
345
720
390
Velocidad de los Vigías
velocidad-actual
2
1
11

MONITOR
390
395
720
440
Portal visible
ifelse-value meta-visible? ["Sí"] ["Todavía no"]
0
1
11

OUTPUT
390
445
720
540
11

TEXTBOX
20
5
720
38
NÚCLEO VERDE: PROTOCOLO LUMEN
18
35.0
1

MONITOR
20
42
720
72
NIL
mision-1
0
1
11

MONITOR
20
74
720
104
NIL
mision-2
0
1
11

MONITOR
20
465
200
510
Amenaza del nivel
enemigo-nombre
0
1
11

MONITOR
205
465
370
510
Pulsos de baliza (E)
cargas-baliza
0
1
11

SLIDER
20
520
370
553
dificultad
dificultad
0.5
1.5
1.0
0.1
1
NIL
HORIZONTAL

BUTTON
20
560
370
592
SONIDO  (M)
alternar-sonido
NIL
1
T
OBSERVER
NIL
M
NIL
NIL
1

TEXTBOX
20
600
370
650
Rojo/naranja: peligro. Violeta: esporas. Aro verde: salida. Más dificultad = Vigías más veloces (1.0 es normal).
11
0.0
1

@#$#@#$#@
# Núcleo Verde: Protocolo Lumen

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
| Sara Ortiz | 1137061331 | sara.ortiz2@utp.edu.co |
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

iara
true
0
Rectangle -2064490 true false 45 135 75 205
Rectangle -2064490 true false 225 135 255 205
Polygon -7500403 true true 70 130 230 130 215 255 85 255
Circle -2064490 true false 105 70 90
Polygon -16777216 true false 102 120 100 80 130 50 170 50 200 80 198 120 150 90
Circle -1184463 true false 125 165 50
Circle -16777216 false false 118 158 64

vigia
true
0
Polygon -7500403 true true 140 0 160 0 165 70 135 70
Rectangle -7500403 true true 10 140 60 160
Rectangle -7500403 true true 240 140 290 160
Circle -7500403 true true 60 60 180
Circle -16777216 false false 40 40 220
Circle -1 true false 100 100 100
Circle -16777216 true false 130 120 40

dron
true
0
Polygon -7500403 true true 105 160 40 220 55 250 105 215
Polygon -7500403 true true 195 160 260 220 245 250 195 215
Polygon -7500403 true true 150 5 195 70 205 210 175 285 125 285 95 210 105 70
Circle -1 true false 125 60 50
Circle -16777216 true false 138 74 24
Line -16777216 false 150 120 150 270

esporas
true
0
Polygon -7500403 true true 70 200 40 270 80 285 105 215
Polygon -7500403 true true 230 200 260 270 220 285 195 215
Polygon -7500403 true true 130 210 120 290 150 270 180 290 170 210
Circle -7500403 true true 50 20 200
Circle -1 true false 95 70 45
Circle -1 true false 170 100 35
Circle -1 true false 110 150 30
Circle -16777216 true false 120 38 22
Circle -16777216 true false 158 38 22

termico
true
0
Polygon -7500403 true true 150 0 180 80 255 40 220 120 300 150 220 180 255 260 180 220 150 300 120 220 45 260 80 180 0 150 80 120 45 40 120 80
Circle -1184463 true false 95 95 110
Circle -16777216 true false 135 110 30

polilla
true
0
Polygon -7500403 true true 150 190 90 270 140 290 150 250
Polygon -7500403 true true 150 190 210 270 160 290 150 250
Polygon -7500403 true true 150 140 40 20 5 120 60 200 150 190
Polygon -7500403 true true 150 140 260 20 295 120 240 200 150 190
Circle -1 true false 40 80 45
Circle -1 true false 215 80 45
Polygon -16777216 true false 140 70 160 70 165 230 150 260 135 230
Circle -2674135 true false 138 62 24
Line -16777216 false 145 72 110 5
Line -16777216 false 155 72 190 5

portal
false
0
Circle -7500403 true true 30 30 240
Circle -16777216 true false 70 70 160
Circle -7500403 true true 105 105 90
Circle -1 false false 15 15 270

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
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

