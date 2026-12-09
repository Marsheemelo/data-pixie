extends Node

@export var tempo_da_task := 10.0
const alert_time := 3.0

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
	nova_task()


func nova_task() -> void:
	timer.start(tempo_da_task)
	alerta_tocando = false
	alerta.stop()
	musica.pitch_scale = 1.0
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$CanvasLayer/Label.text = "RAM: " + str(global.RAM)  + "   Vidas: " + str(global.vidas)
	barra.value = timer.time_left / timer.wait_time * 100.0
	if not timer.is_stopped() and timer.time_left <= alert_time and not alerta_tocando:
		alerta_tocando = true
		alerta.play()
		musica.pitch_scale = 1.15
	
func _on_item_coletado() -> void:
	# por enquanto, coletar um item conta como "entrega feita"
	nova_task()

func _on_timer_task_timeout() -> void:
	global.vidas -= 1
	if global.vidas <= 0:
		# o global não reinicia sozinho com a cena, então zeramos aqui
		global.RAM = 0
		global.vidas = 3
		get_tree().reload_current_scene()
	else:
		nova_task()
