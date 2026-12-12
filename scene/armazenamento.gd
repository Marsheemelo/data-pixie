extends Area2D

var dataCache = preload("res://scene/item.tscn")
var numeroDeDataRestante = 0
var numeroDeData = randi_range(1,10)
var dataProcessadaGuardada = 0
const spawnRangeX = [-201.0,-126.0]
const spawnRangeY = [78.0, 102.0]

func _ready() -> void:
	CriarDados()
	pass

func _process(delta: float) -> void:
	pass

func InstanciarData(tipo, range1, range2):
	var data = dataCache.instantiate()
	var nodeItens = get_parent().get_parent().get_node("Itens")
	
	data.tipo = tipo
	data.position = Vector2(randf_range(range1[0],range1[1]),randf_range(range2[0],range2[1]))
	
	nodeItens.add_child(data)

func CriarDados():
	numeroDeDataRestante = numeroDeData
	$Timer.start()

func PegarDadosProc():
	while global.procDATA != 0:
		global.procDATA -= 1
		dataProcessadaGuardada += 1
		print("Data já entregue: " + str(dataProcessadaGuardada))
		print("Data restante: " + str(numeroDeData - dataProcessadaGuardada))
		if dataProcessadaGuardada == numeroDeData:
			get_parent().get_parent().get_parent().nova_task()
			print("Você Ganhou!")

func _on_timer_timeout() -> void:
	if numeroDeDataRestante != 0:
		InstanciarData("raw",spawnRangeX,spawnRangeY)
		numeroDeDataRestante -= 1
	else:
		$Timer.stop()
