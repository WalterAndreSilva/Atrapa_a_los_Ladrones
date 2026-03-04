extends Node2D

#variables numericas
var puntosConseguidos 
var puntosPerdidos
var cantidadTiosAtrapar
#vaiables boleanas
var tableroLleno 
var usarTiempoJuego
var contarTios
var TablaEnJuego
# variables de textura
var texturePuertaSana = load("res://img/juego/puertaES.png")
var texturePuertaFractura= load("res://img/juego/puertaEF.png")
var texturePuertaAbierta= load("res://img/juego/puertaEA.png")

var padArchivo="user://godotDatosGuardados.save"

#inicia cancion cuando se dibuja la esna
func _on_juego_draw():
	$sonidoFondo.play()

#inicio un retardo con botones desabilitados
func _ready():
	$retardoInicio.start()

#termina el retardo y habilito botones
func _on_retardoInicio_timeout():
	$panel/botonPlay.disabled=false
	$panel/botonSalir.disabled=false
	if $panel/botonPlay.is_hovered() || $panel/botonSalir.is_hovered():
		soundGlobal.play_hoverGota()

#iniciar
func _on_botonPlay_pressed():
	$click.play()
	$configuracion.visible = true
	$panel.visible = false

#salir
func _on_botonSalir_pressed():
	$click.play()
	get_tree().quit()

#aca apuntan los botones de configuracion
func configurar_juego(numBoton):
	$click.play()
	TablaEnJuego = false
	if numBoton == 1:
		$tiempoEscape.wait_time = 1
		usarTiempoJuego= true
		contarTios= false
		cantidadTiosAtrapar=0
	elif numBoton == 2:
		$tiempoEscape.wait_time = 0.7
		usarTiempoJuego = false
		contarTios=false
		cantidadTiosAtrapar = 0
	elif numBoton == 3:
		$tiempoEscape.wait_time =0.45
		usarTiempoJuego = true
		contarTios=true
		cantidadTiosAtrapar = 60
	elif numBoton == 4:
		$tiempoEscape.wait_time =0.4
		usarTiempoJuego = true
		contarTios=true
		cantidadTiosAtrapar = 70 
	elif numBoton == 5:
		$tiempoEscape.wait_time =0.35
		usarTiempoJuego = true
		contarTios=true
		cantidadTiosAtrapar = 80 
	eleguir_fondo()
	iniciar_juego_configurado()

#elijo uno de los 20 fondos disponibles
func eleguir_fondo():
	var randon = randi()% 20 + 1
	var padTextureFondo = "res://img/juego/fondos/fondo%s.png" %randon
	var textureFondo= load(padTextureFondo)
	$botonera/fondo.texture = textureFondo

# se inicia el juego con el modo configurado y el fondo eleguido
func iniciar_juego_configurado():
	disabled_all()
	change_texture_all(texturePuertaSana)
	tableroLleno = false
	puntosConseguidos=0
	puntosPerdidos=0
	$botonera.visible = true
	$configuracion.visible = false
	$botonera/spriteCont/contador.text = "0"
	$botonera/spriteTimer/temporizador.text = "30"
	$tiempoEspera.start()
	$botonera/spriteStop.visible = false
	if usarTiempoJuego:
		$botonera/spriteTabla.visible = false
		$botonera/spriteTimer.visible = true 
	else:
		var datos = leer_archivo()
		$botonera/spriteTabla/puntoMax.text ="Max:\n%s" %datos["primeroPuntos"]
		$botonera/spriteTabla.visible = true
		$botonera/spriteTimer.visible = false

#animacion del inicio
func _on_tiempoEspera_timeout():
	change_texture_all(texturePuertaFractura)
	$sonidoRuptura.play()
func _on_sonidoRuptura_finished():
	$tiempoEscape.start()
	change_texture_all(texturePuertaAbierta)
	if usarTiempoJuego: $tiempoJuego.start() 
	else:$botonera/spriteStop.visible = true

#cambio de puertas aleatorias
func _on_tiempoEscape_timeout():
	var temporizador
	var boton
	var pedirVariable= true
	while pedirVariable:
		if hay_lugar():
			var randomBoton = randi()% 10 + 1
			boton = obtener_nodo(randomBoton)
			if boton.disabled:
				var randonNormal = randi()% 20 + 1
				var padTextureA = "res://img/juego/puertasA/puertaA%s.png" %randonNormal
				var textureHover= load(padTextureA)
				boton.texture_hover= textureHover
				var padTextureB = "res://img/juego/puertasB/puertaB%s.png" %randonNormal
				var textureNormal= load(padTextureB)
				boton.texture_normal= textureNormal
				print (padTextureA)
				boton.disabled = false
				if boton.is_hovered():
					$hoverBotonera.play()
				pedirVariable=false
		else:
			$sonidoFondo.volume_db = -30
			$campana.play()
			tableroLleno = true
			$tiempoJuego.stop()
			$tiempoEscape.stop()
			pedirVariable=false
			change_texture_all(texturePuertaSana)
			disabled_all()
	temporizador = int ($tiempoJuego.time_left)
	$botonera/spriteTimer/temporizador.text = "%s"%temporizador
#texturas A son los grandes (hover) y los B son pequeños (normal)

#esta funcion detiene el juego, el boton stop apunta aca
func _on_tiempoJuego_timeout():
	if !usarTiempoJuego:
		disabled_all() 
		change_texture_all(texturePuertaSana)
	$sonidoFondo.volume_db = -30
	$campana.play()
	$tiempoEscape.stop()

#cuando termina la cmpana el juego termina
func _on_campana_finished():
	$panel/botonPlay.disabled = true
	$panel/botonSalir.disabled = true 
	mostrar_resultado()

# los botones de las puertas apuntan aca
func contar_punto(numeroboton):
	$atrapado.play()
	puntosConseguidos += 1
	print(puntosConseguidos)
	var boton = obtener_nodo(numeroboton)
	boton.texture_disabled = texturePuertaAbierta
	boton.disabled = true
	$botonera/spriteCont/contador.text = "%s"%puntosConseguidos

#cuentan las puertas que quedan abiertas
func contar_puntos_perdidos():
	for i in range(1,11):
		var boton = obtener_nodo(i)
		if not boton.disabled:
			puntosPerdidos +=1

#elige el mensaje segun el resultado
func mostrar_resultado():
	contar_puntos_perdidos()
	var mensaje = ""
	var puntuacion = "" 
	if tableroLleno :
		mensaje = "Todos los ladrones escaparon."
		$finalTriste.play()
	else:
		if contarTios:
			if cantidadTiosAtrapar <= puntosConseguidos:
				mensaje = "¡Bien echo! Superaste el desafio."
				$finalFeliz.play()
			elif (cantidadTiosAtrapar -10) <= puntosConseguidos:
				mensaje = "¡Faltó poco! "
				$finalTriste.play()
		elif puntosPerdidos == 0:
			mensaje= "¡Atrapaste a todos los ladrones!"
			$finalFeliz.play()
		else:
			$finalFeliz.play()
		puntuacion= "Ladrones atrapados: %s"%puntosConseguidos + "."
	imprimir_resultados(mensaje,puntuacion)

#imprime el resultado en la hoja de reporte o en el pergamino
func imprimir_resultados(mensaje,puntuacion):
	if usarTiempoJuego:
		$panel/hojaReporte/mensaje.text= mensaje
		$panel/hojaReporte/puntuacion.text = puntuacion
		$panel/hojaReporte.visible=true
	else:
		$panel/hojaReporte.visible = false
		var datos = leer_archivo()
		print(datos["terceroPuntos"])
		if puntosConseguidos > datos["terceroPuntos"]:
			$posiciones/nuevaPosicion/nombre.text = ""
			$posiciones/nuevaPosicion.visible = true
			$posiciones/tablaPosion.visible = false
			print( "mostrar nueva posicion")
		else:
			mostrar_tabla()
		$posiciones/puntosConseguidos/puntosObtenidos.text = "Puntos obtenidos: %s" %puntosConseguidos + "."
		$posiciones.visible = true
	$panel.visible =true
	$botonera.visible=false

#realiza el cambio de posiciones y llama a la funcion para escribir el archivo
func _on_guardar_pressed():
	$chasquido.play()
	var nombre = $posiciones/nuevaPosicion/nombre.text
	_on_nombre_text_entered(nombre)
	
func _on_nombre_text_entered(nombre):
	print(nombre)
	$chasquido.play()
	var datos = leer_archivo()
	if puntosConseguidos > datos["primeroPuntos"]:
		datos["terceroNombre"] = datos["segundoNombre"] 
		datos["terceroPuntos"] = datos["segundoPuntos"] 
		datos["segundoNombre"] = datos["primeroNombre"]  
		datos["segundoPuntos"] = datos["primeroPuntos"]  
		datos["primeroNombre"] = nombre
		datos["primeroPuntos"] = puntosConseguidos
	elif puntosConseguidos > datos["segundoPuntos"]:
		datos["terceroNombre"] = datos["segundoNombre"] 
		datos["terceroPuntos"] = datos["segundoPuntos"] 
		datos["segundoNombre"] = nombre
		datos["segundoPuntos"] = puntosConseguidos
	else:
		datos["terceroNombre"] = nombre
		datos["terceroPuntos"] = puntosConseguidos
	escribir_archivo(datos)
	mostrar_tabla()

#lee el archivo y lo convierte en un diccionario para poder acceder mas facil
func leer_archivo():
	var datosGuardado = File.new()
	print("path del archivo de guardado:"+ datosGuardado.get_path_absolute())
	if !datosGuardado.file_exists(padArchivo):
		print("no se encuentra el archivo, se procede a escribir un nuevo archivo ")
		var datos={"primeroNombre":"Andre","primeroPuntos":3,"segundoNombre":"Ale","segundoPuntos":2,"terceroNombre":"Ariel","terceroPuntos":1}
		escribir_archivo(datos)
		return datos
	datosGuardado.open(padArchivo,File.READ)
	var data = datosGuardado.get_var()
	datosGuardado.close()
	print(data)
	return data

#muestra la tabla con los datos guardados
func mostrar_tabla():
	var datos = leer_archivo()
	$posiciones/tablaPosion/primerPuesto.text = "1° "+datos["primeroNombre"] +" : %s" %datos["primeroPuntos"] 
	$posiciones/tablaPosion/segundoPuesto.text = "2° "+datos["segundoNombre"] +" : %s" %datos["segundoPuntos"] 
	$posiciones/tablaPosion/tercerPuesto.text = "3° "+datos["terceroNombre"] +" : %s" %datos["terceroPuntos"] 
	$posiciones/nuevaPosicion.visible = false
	$posiciones/tablaPosion.visible = true
	$posiciones.visible = true

#toma un diccionario y lo guarda en un archivo como variable
func escribir_archivo(datos):
	var datosGuardar = File.new()
	datosGuardar.open(padArchivo,File.WRITE)
	datosGuardar.store_var(datos)
	datosGuardar.close()

# al finalizar las canciones, se habilitan los botones play y salir
func final_musica():
	$panel/botonPlay.disabled = false
	$panel/botonSalir.disabled = false
	if $panel/botonPlay.is_hovered() || $panel/botonSalir.is_hovered():
		soundGlobal.play_hoverGota()
	$sonidoFondo.volume_db = -5

#funciones auxiliares

# desabilito todos los botones de froma recursiva
func disabled_all():
	for i in range(1,11):
		var boton = obtener_nodo(i)
		boton.disabled = true

#obtencion de nodo de forma dinamica
func obtener_nodo(numero):
	var padNodo = "botonera/boton%s" %numero
	print("obtener nodo:"+ padNodo)
	var nuevoNodo = get_node(padNodo)
	return nuevoNodo

# cambio todas las texturas de los botones
func change_texture_all(texture):
	for i in range(1,11):
		var boton = obtener_nodo(i)
		boton.texture_disabled = texture

#reviso si todos los botones de las puertas estan habilitados
func hay_lugar():
	var valorBotones = false
	for i in range(1,11):
		var boton = obtener_nodo(i)
		valorBotones = (valorBotones || boton.disabled)
	return valorBotones

#hover para la botonera
func hover(num):
	var boton = obtener_nodo(num)
	if !boton.disabled:
		$hoverBotonera.play()

#para boton salir y play
func hover_play_salir():
	if !($panel/botonPlay.disabled || $panel/botonSalir.disabled) :
		soundGlobal.play_hoverGota()

#hover para botones sin desabilitacion
func hover_simple():
	soundGlobal.play_hoverGota()

#boton de cerrar en la hoja de reportes
func _on_ocultar_pressed():
	$chasquido.play()
	$panel/hojaReporte.visible = false

#boton de cerrar en el pergamino
func _on_cerrar_pressed():
	$chasquido.play()
	$posiciones.visible = false
	if TablaEnJuego:
		$tiempoEscape.paused = false
		TablaEnJuego = false

func _on_verTabla_pressed():
	$tong.play()
	$tiempoEscape.paused = true
	$posiciones/puntosConseguidos/puntosObtenidos.text=""
	mostrar_tabla()
	TablaEnJuego = true



