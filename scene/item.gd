extends Area2D

func _ColidindoCom(body: Node) -> void:
	if body.name == "player":
		global.rawDATA += 1
		global.item_coletado.emit()
		queue_free()
	pass # Replace with function body.
