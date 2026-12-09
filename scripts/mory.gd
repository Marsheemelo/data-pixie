extends CharacterBody2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D


@export var SPEED = 170.0

func get_input():
	var direction := Input.get_vector("left", "right", "up", "down")
	
	#Checar direções e tocar animações
	if direction != Vector2.ZERO:
		velocity.x = direction.x * SPEED
		velocity.y = direction.y * SPEED
		anim.play("walk")
	else:
		velocity = Vector2.ZERO
		anim.play("idle")

func _physics_process(delta: float) -> void:
	get_input()
	move_and_slide()
