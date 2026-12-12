extends Area2D

var dataSendoProcessada = 0
var dataCache = preload("res://scene/item.tscn")
const spawnRangeX = [-218.0,-106.0]
const spawnRangeY = [-55.0,47.0]

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass


func PegarDataDoPlayer():
	$TimerPegar.start()
	$sprProcessador.play("mastigando")
	print("to mastigando")

func _on_timer_pegar_timeout() -> void:
	if global.rawDATA > 0 and dataSendoProcessada < 4:
		global.rawDATA -= 1
		dataSendoProcessada += 1
		if global.rawDATA == 0:
			$TimerPegar.stop()
		if dataSendoProcessada != 0:
			print("parei o timer")
			print("to processando")
			$TempoDeProcessamento.start()

func _on_spr_processador_animation_finished() -> void:
	if $sprProcessador.animation == "mastigando" or $sprProcessador.animation == "cuspir":
		$sprProcessador.play("idle")

func _on_timer_cuspir_timeout() -> void:
	$sprProcessador.play("cuspir")
	print("botei pra cuspir")
	get_parent().get_node("Armazenamento").InstanciarData("proc",spawnRangeX,spawnRangeY)
	dataSendoProcessada -= 1
	print("Data sendo processada: " + str(dataSendoProcessada))
	if dataSendoProcessada == 0:
		$TimerCuspir.stop()
		$sprProcessador.play("idle")


func _on_tempo_de_processamento_timeout() -> void:
	$TimerCuspir.start()
