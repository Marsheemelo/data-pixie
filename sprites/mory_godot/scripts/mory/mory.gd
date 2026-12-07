class_name Mory
extends CharacterBody2D
## Mory — a personagem "barramento de CPU" (Godot 4.x).
## Controla movimento, estados e animações do AnimatedSprite2D "Sprite".
## Os atalhos são registrados sozinhos em _ready() se ainda não existirem no Input Map.
## Dica: inimigos que devem sofrer dano precisam ter um método take_damage(amount: int).

signal state_changed(new_state: int)
signal damaged(amount: int, hp_left: int)
signal died
signal attack_hit(target: Node)
signal bus_pulse(origin: Vector2, radius: float)

enum State { IDLE, WALK, RUN, RISE, FALL, LAND, CROUCH, DASH, ATTACK, CAST, HURT, DEAD, VICTORY }

@export_group("Movimento")
@export var walk_speed := 90.0
@export var run_speed := 160.0
@export var acceleration := 900.0
@export var friction := 1100.0
@export_range(0.0, 1.0) var air_control := 0.7
@export var jump_velocity := -340.0
@export var coyote_time := 0.10
@export var jump_buffer_time := 0.12
@export var dash_speed := 380.0
@export var dash_time := 0.22
@export var dash_cooldown := 0.6

@export_group("Combate")
@export var max_hp := 5
@export var attack_cooldown := 0.25
@export var attack_damage := 1
@export var cast_cooldown := 1.2
@export var pulse_radius := 48.0
@export var pulse_damage := 2
@export var invincible_time := 0.9
@export var knockback := Vector2(140.0, -120.0)

const ACTIONS := {
	&"mory_left": [KEY_A, KEY_LEFT],
	&"mory_right": [KEY_D, KEY_RIGHT],
	&"mory_jump": [KEY_SPACE, KEY_W, KEY_UP],
	&"mory_crouch": [KEY_S, KEY_DOWN],
	&"mory_run": [KEY_SHIFT],
	&"mory_attack": [KEY_J],
	&"mory_cast": [KEY_K],
	&"mory_dash": [KEY_L],
}

var state: State = State.IDLE
var facing := 1                      # 1 = direita, -1 = esquerda
var hp := 5

var _coyote := 0.0
var _jump_buffer := 0.0
var _dash_left := 0.0
var _dash_cd := 0.0
var _attack_cd := 0.0
var _cast_cd := 0.0
var _invincible := 0.0
var _was_on_floor := true
var _pulse_done := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var attack_area: Area2D = $AttackArea
var _attack_offset_x := 26.0


func _ready() -> void:
	_ensure_actions()
	hp = max_hp
	_attack_offset_x = absf(attack_area.position.x)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	attack_area.body_entered.connect(_on_attack_contact)
	attack_area.area_entered.connect(_on_attack_contact)
	_play(&"idle")


static func _ensure_actions() -> void:
	for action in ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in ACTIONS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func _physics_process(delta: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	var on_floor := is_on_floor()

	_dash_cd = maxf(_dash_cd - delta, 0.0)
	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_cast_cd = maxf(_cast_cd - delta, 0.0)
	_invincible = maxf(_invincible - delta, 0.0)
	_coyote = coyote_time if on_floor else _coyote - delta
	if Input.is_action_just_pressed(&"mory_jump"):
		_jump_buffer = jump_buffer_time
	else:
		_jump_buffer -= delta

	match state:
		State.DEAD:
			velocity.y += gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		State.HURT:
			velocity.y += gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, friction * 0.3 * delta)
		State.DASH:
			_dash_left -= delta
			velocity = Vector2(facing * dash_speed, 0.0)
			if _dash_left <= 0.0:
				velocity.x = facing * run_speed
				_set_state(State.IDLE)
		State.ATTACK:
			velocity.y += gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, friction * 0.5 * delta)
		State.CAST, State.VICTORY:
			velocity.y += gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		_:
			_free_control(delta, gravity, on_floor)

	move_and_slide()

	var now_on_floor := is_on_floor()
	if now_on_floor and not _was_on_floor and state in [State.RISE, State.FALL]:
		_set_state(State.LAND)
	_was_on_floor = now_on_floor

	_update_animation(now_on_floor)


func _process(_delta: float) -> void:
	# pisca enquanto está invencível
	if _invincible > 0.0 and state != State.DEAD and state != State.DASH:
		sprite.modulate.a = 0.45 if int(_invincible * 20.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0


# ------------------------------------------------------------------ controle livre
func _free_control(delta: float, gravity: float, on_floor: bool) -> void:
	var dir := Input.get_axis(&"mory_left", &"mory_right")
	var running := Input.is_action_pressed(&"mory_run")
	var crouching := on_floor and Input.is_action_pressed(&"mory_crouch")

	if not on_floor:
		velocity.y += gravity * delta

	if Input.is_action_just_pressed(&"mory_dash") and _dash_cd <= 0.0:
		_start_dash(dir)
		return
	if Input.is_action_just_pressed(&"mory_attack") and _attack_cd <= 0.0 and not crouching:
		_start_attack()
		return
	if Input.is_action_just_pressed(&"mory_cast") and _cast_cd <= 0.0 and on_floor:
		_start_cast()
		return

	# pulo (com coyote time + buffer) e altura variável
	if _jump_buffer > 0.0 and _coyote > 0.0 and not crouching:
		velocity.y = jump_velocity
		_jump_buffer = 0.0
		_coyote = 0.0
		_set_state(State.RISE)
		sprite.play(&"jump_start")
	if velocity.y < 0.0 and Input.is_action_just_released(&"mory_jump"):
		velocity.y *= 0.5

	var speed := run_speed if running else walk_speed
	if crouching:
		speed = 0.0
	var accel := acceleration if on_floor else acceleration * air_control
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		velocity.x = move_toward(velocity.x, dir * speed, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	if on_floor:
		if state == State.LAND and sprite.animation == &"land" and sprite.is_playing() and dir == 0.0:
			return
		if crouching:
			_set_state(State.CROUCH)
		elif absf(velocity.x) > 10.0:
			_set_state(State.RUN if running else State.WALK)
		else:
			_set_state(State.IDLE)
	else:
		_set_state(State.RISE if velocity.y < 0.0 else State.FALL)


# ------------------------------------------------------------------ ações
func _start_dash(dir: float) -> void:
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
	_dash_left = dash_time
	_dash_cd = dash_cooldown
	_invincible = maxf(_invincible, dash_time)
	_set_state(State.DASH)


func _start_attack() -> void:
	_attack_cd = attack_cooldown
	_set_state(State.ATTACK)
	sprite.play(&"attack")


func _start_cast() -> void:
	_cast_cd = cast_cooldown
	_pulse_done = false
	_set_state(State.CAST)
	sprite.play(&"cast")


## Chame para causar dano na Mory (ex.: espinho, inimigo). from_pos define o lado do knockback.
func take_damage(amount: int = 1, from_pos: Vector2 = Vector2.INF) -> void:
	if state == State.DEAD or _invincible > 0.0:
		return
	hp = maxi(hp - amount, 0)
	damaged.emit(amount, hp)
	if hp <= 0:
		die()
		return
	var away := -facing
	if from_pos != Vector2.INF:
		away = 1 if global_position.x >= from_pos.x else -1
	velocity = Vector2(knockback.x * away, knockback.y)
	_invincible = invincible_time
	attack_area.set_deferred("monitoring", false)
	_set_state(State.HURT)
	sprite.play(&"hurt")


func die() -> void:
	if state == State.DEAD:
		return
	hp = 0
	attack_area.set_deferred("monitoring", false)
	_set_state(State.DEAD)
	sprite.play(&"death")
	died.emit()


func revive() -> void:
	hp = max_hp
	_invincible = invincible_time
	_set_state(State.IDLE)


## Comemoração (fim de fase). Sai dela com stop_victory().
func victory() -> void:
	if state == State.DEAD:
		return
	velocity.x = 0.0
	_set_state(State.VICTORY)
	sprite.play(&"victory")


func stop_victory() -> void:
	if state == State.VICTORY:
		_set_state(State.IDLE)


func heal(amount: int = 1) -> void:
	hp = mini(hp + amount, max_hp)


# ------------------------------------------------------------------ animação
func _update_animation(on_floor: bool) -> void:
	sprite.flip_h = facing < 0
	attack_area.position.x = _attack_offset_x * facing
	match state:
		State.IDLE: _play(&"idle")
		State.WALK: _play(&"walk")
		State.RUN: _play(&"run")
		State.CROUCH: _play(&"crouch")
		State.DASH: _play(&"dash")
		State.RISE:
			if not (sprite.animation == &"jump_start" and sprite.is_playing()):
				_play(&"jump_rise")
		State.FALL: _play(&"jump_fall")
		State.LAND: _play(&"land")
		State.ATTACK: _play(&"attack")
		State.CAST: _play(&"cast")
		State.HURT: _play(&"hurt")
		State.DEAD: _play(&"death")
		State.VICTORY: _play(&"victory")


func _play(anim: StringName) -> void:
	if sprite.animation != anim or not sprite.is_playing():
		# animações de uma só vez não reiniciam sozinhas depois de terminadas
		if sprite.animation == anim and not sprite.sprite_frames.get_animation_loop(anim):
			return
		sprite.play(anim)


func _set_state(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(int(new_state))


func _on_animation_finished() -> void:
	match state:
		State.ATTACK, State.CAST, State.HURT, State.LAND:
			attack_area.set_deferred("monitoring", false)
			_set_state(State.IDLE)
		_:
			pass


func _on_frame_changed() -> void:
	if sprite.animation == &"attack":
		# frames 2 e 3 = as "linhas do barramento" saindo da mão
		attack_area.set_deferred("monitoring", sprite.frame in [2, 3])
	elif sprite.animation == &"cast" and sprite.frame == 4 and not _pulse_done:
		_pulse_done = true
		_emit_pulse()


func _emit_pulse() -> void:
	var origin := global_position + Vector2(0.0, -22.0)
	bus_pulse.emit(origin, pulse_radius)
	for e in get_tree().get_nodes_in_group(&"enemies"):
		if e is Node2D and e.global_position.distance_to(origin) <= pulse_radius and e.has_method("take_damage"):
			e.take_damage(pulse_damage)


func _on_attack_contact(target: Node) -> void:
	if target == self:
		return
	attack_hit.emit(target)
	if target.has_method("take_damage"):
		target.take_damage(attack_damage)
