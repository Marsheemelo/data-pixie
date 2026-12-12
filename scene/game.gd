extends Node

# Dados da RAM
@onready var refItems = [$Cenario/Fase/Memoria/RAM6,$Cenario/Fase/Memoria/RAM5,$Cenario/Fase/Memoria/RAM4,$Cenario/Fase/Memoria/RAM3,$Cenario/Fase/Memoria/RAM2,$Cenario/Fase/Memoria/RAM1]
var visibilidadeRAM = [false,false,false,false,false,false]
var estadoRAM = "Enchendo"
# Dados da barra de tempo
@export var tempo_da_task := 12.0
const alert_time := 4.0
var temItemNaMao

@onready var barra: ProgressBar = $CanvasLayer/barraTempo
@onready var timer: Timer = $TimerTask
@onready var label: Label = $CanvasLayer/Label
@onready var musica: AudioStreamPlayer = $soundtrack
@onready var alerta: AudioStreamPlayer = $alertSound

var alerta_tocando := false

func _ready() -> void:
	timer.one_shot = true
	timer.timeout.connect(_on_timer_task_timeout)
	global.item_coletado.connect(_on_item_coletado)

func _process(delta: float) -> void:
	label.text = "Partida: " + str(global.partida) + "\nRawData: " + str(global.rawDATA) + "\nProcData: " + str(global.procDATA) + "\nVidas: " + str(global.vidas)
	temItemNaMao = (global.procDATA + global.rawDATA) != 0 
	
	# Debug area
	#print(barra.value)
	#print(timer.time_left)
	
	for ram in range(len(visibilidadeRAM)):
		refItems[ram].visible = visibilidadeRAM[ram]
	
	barra.value = (timer.time_left / tempo_da_task) * 100
	if not timer.is_stopped() and timer.time_left <= alert_time and not alerta_tocando:
		alerta_tocando = true
		alerta.play()
		musica.pitch_scale = 1.15
	
	if temItemNaMao:
		if timer.is_stopped():
			timer.start()
			print("Timer começou")
	else:
		if not timer.is_stopped():
			print("Está sem item na mão")
			timer.stop()
			print("Timer parou")
			alerta_tocando = false
			alerta.stop()
			musica.pitch_scale = 1.0

func _areaqueentrou(area: Area2D) -> void:
	if area.name == "Extração":
		$"Cenario/Fase/Memoria/Extração/Timer".start()
	elif area.name == "Processador":
		if global.rawDATA > 0:
			$Cenario/Fase/Processador.PegarDataDoPlayer()
		else:
			$Cenario/Fase/Processador/sprProcessador.play("idle")
	elif area.name == "Armazenamento":
		$Cenario/Fase/Armazenamento.PegarDadosProc()

func _on_timer_timeout() -> void:
	if estadoRAM == "Enchendo":
		if visibilidadeRAM.count(false) != 0:
			if global.rawDATA != 0:
				global.rawDATA -= 1
				reiniciarBarra()
				visibilidadeRAM.reverse()
				var ramNaOrdem = visibilidadeRAM
				for item in ramNaOrdem:
					if item == false:
						var indice = ramNaOrdem.find(item)
						ramNaOrdem[indice] = true
						break
				visibilidadeRAM = ramNaOrdem
				visibilidadeRAM.reverse()
			else:
				$"Cenario/Fase/Memoria/Extração/Timer".stop()
				estadoRAM = "Esvaziando"
		else:
			$"Cenario/Fase/Memoria/Extração/Timer".stop()
			estadoRAM = "Esvaziando"
	else:
		if visibilidadeRAM.count(true) != 0:
			global.rawDATA += 1
			reiniciarBarra()
			var ramNaOrdem = visibilidadeRAM
			for item in ramNaOrdem:
				if item == true:
					var indice = ramNaOrdem.find(item)
					ramNaOrdem[indice] = false
					break
			visibilidadeRAM = ramNaOrdem
		else:
			$"Cenario/Fase/Memoria/Extração/Timer".stop()
			estadoRAM = "Enchendo"

func _areasaiu(area: Area2D) -> void:
	if area.name == "Extração":
		$"Cenario/Fase/Memoria/Extração/Timer".stop()
	elif area.name == "Processador":
		$Cenario/Fase/Processador/TimerPegar.stop()

func _on_item_coletado() -> void:
	reiniciarBarra()

func _on_timer_task_timeout() -> void:
	global.vidas -= 1
	if global.vidas <= 0:
		gameOver()
	else:
		reiniciarBarra()
		nova_task()

func nova_task() -> void:
	global.partida += 1
	global.rawDATA = 0
	global.procDATA = 0
	visibilidadeRAM = [false,false,false,false,false,false]
	estadoRAM = "Enchendo"
	alerta_tocando = false
	alerta.stop()
	musica.pitch_scale = 1.0
	$Cenario/Fase/Armazenamento.numeroDeData = randi_range(1,10)
	$Cenario/Fase/Armazenamento.dataProcessadaGuardada = 0
	$Cenario/Fase/Armazenamento.CriarDados()
	$Cenario/Fase/Processador.dataSendoProcessada = 0
	$Cenario/Fase/Processador/TimerCuspir.stop()
	for child in $Cenario/Itens.get_children():
		child.queue_free()
	for child in $Cenario/Fase/Processador/procData.get_children():
		child.queue_free()

func reiniciarBarra() -> void:
	timer.stop()
	timer.start()
	print("Timer reiniciou")
	alerta_tocando = false
	alerta.stop()
	musica.pitch_scale = 1.0

func gameOver() -> void:
	get_tree().change_scene_to_file("res://entities/game_over.tscn")
