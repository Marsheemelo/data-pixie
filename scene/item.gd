extends Area2D
var tipo

func _ready() -> void:
	if tipo == "raw":
		$Aparencia.play("idle")
	elif tipo == "proc":
		$Aparencia.play("default")

func _ColidindoCom(body: Node) -> void:
	if body.name == "player":
		if tipo == "raw":
			global.rawDATA += 1
		elif tipo == "proc":
			global.procDATA += 1
		global.item_coletado.emit()
		queue_free()
	pass # Replace with function body.
