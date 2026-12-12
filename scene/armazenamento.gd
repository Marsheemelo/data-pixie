extends Area2D

var rawDataCache = preload("res://scene/item.tscn")
var numeroDeData = 0
const spawnRangeInit = Vector2(-201.0,78.0)
const spawnRangeFinal = Vector2(-126.0, 102.0)

func InstanciarData():
	var rawData = rawDataCache.instantiate()
	var nodeItens = get_parent().get_parent().get_node("Itens")
	
	rawData.position = Vector2(randf_range(-201.0,-126.0),randf_range(78.0,102.0))
	
	nodeItens.add_child(rawData)

func CriarDados():
	numeroDeData = randi_range(1,10)
	$Timer.start()

func _ready() -> void:
	CriarDados()
	pass

func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	if numeroDeData != 0:
		InstanciarData()
		numeroDeData -= 1
	else:
		$Timer.stop()
