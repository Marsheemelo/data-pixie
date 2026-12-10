extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for botao in [$Sprite2D/retry, $Sprite2D/sair]:
		var mascara := BitMap.new()
		mascara.create_from_image_alpha(botao.texture_normal.get_image())
		botao.texture_click_mask = mascara
		
		$Sprite2D/retry.pressed.connect(_on_botao_retry_pressed)
		$Sprite2D/sair.pressed.connect(_on_botao_sair_pressed)

func _on_botao_retry_pressed() -> void:
	global.rawDATA = 0
	global.procDATA = 0
	global.vidas = 3
	get_tree().change_scene_to_file("res://scene/game.tscn")
	
func _on_botao_sair_pressed() -> void:
	get_tree().quit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
