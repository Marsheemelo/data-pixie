extends Node

# Dados da RAM
@onready var refItems = [$Cenario/Fase/Memoria/RAM6,$Cenario/Fase/Memoria/RAM5,$Cenario/Fase/Memoria/RAM4,$Cenario/Fase/Memoria/RAM3,$Cenario/Fase/Memoria/RAM2,$Cenario/Fase/Memoria/RAM1]
var visibilidadeRAM = [false,false,false,false,false,false]
var estadoRAM = "Enchendo"
# Dados da barra de tempo
@export var tempo_da_task := 15.0
const alert_time := 5.0
var temItemNaMao

@onready var barra: ProgressBar = $CanvasLayer/barraTempo
@onready var timer: Timer = $TimerTask
@onready var label: Label = $CanvasLayer/Label
@onready var musica: AudioStreamPlayer = $soundtrack
@onready var alerta: AudioStreamPlayer = $alertSound

var alerta_tocando := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.one_shot = true
	timer.timeout.connect(_on_timer_task_timeout)
	global.item_coletado.connect(_on_item_coletado)


func nova_task() -> void:
	global.partida += 1
	alerta_tocando = false
	alerta.stop()
	musica.pitch_scale = 1.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = "Partida: " + str(global.partida) + "\nRawData: " + str(global.rawDATA) + "\nProcData: " + str(global.procDATA) + "\nVidas: " + str(global.vidas)
	temItemNaMao = (global.procDATA + global.rawDATA) != 0 
	print(temItemNaMao)
	
	for ram in range(len(visibilidadeRAM)):
		refItems[ram].visible = visibilidadeRAM[ram]
	barra.value = timer.time_left / timer.wait_time * 100.0
	if not timer.is_stopped() and timer.time_left <= alert_time and not alerta_tocando:
		alerta_tocando = true
		alerta.play()
		musica.pitch_scale = 1.15
	
	if temItemNaMao:
		timer.start()
	else:
		timer.stop()
		alerta_tocando = false
		alerta.stop()
		musica.pitch_scale = 1.0

func _areaqueentrou(area: Area2D) -> void:
	if area.name == "Extração":
		$"Cenario/Fase/Memoria/Extração/Timer".start()


func _on_timer_timeout() -> void:
	if estadoRAM == "Enchendo":
		if visibilidadeRAM.count(false) != 0:
			if global.rawDATA != 0:
				global.rawDATA -= 1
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
	
func _on_item_coletado() -> void:
	# por enquanto, coletar um item conta como "entrega feita"
	nova_task()

func _on_timer_task_timeout() -> void:
	global.vidas -= 1
	if global.vidas <= 0:
		# o global não reinicia sozinho com a cena, então zeramos aqui
		gameOver()
	else:
		nova_task()

func gameOver() -> void:
	get_tree().change_scene_to_file("res://entities/game_over.tscn")
