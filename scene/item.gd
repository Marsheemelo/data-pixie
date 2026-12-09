extends Area2D

func _ColidindoCom(body: Node) -> void:
	if body.name == "player":
		global.rawDATA += 1
		queue_free()
	pass # Replace with function body.
