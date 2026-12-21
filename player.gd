
extends CharacterBody2D

# MOVEMENT SETTINGS
@export var speed: float = 400.0
@export var acceleration: float = 2500.0
@export var deceleration: float = 2500.0

# DASH SETTINGS
@export var dash_speed: float = 700.0
@export var dash_duration: float = 0.10
@export var dash_cooldown: float = 0.6

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0

var last_direction: Vector2 = Vector2.RIGHT
var dash_direction: Vector2 = Vector2.RIGHT


func _physics_process(delta: float) -> void:

	# GET MOVEMENT INPUT
	var input_direction := Input.get_vector(
		"left",
		"right",
		"up",
        "down"
	)

	# FLIP CHARACTER BASED ON MOUSE
	var mouse_direction = get_global_mouse_position().x - global_position.x

	if mouse_direction > 0:
		$AnimatedSprite2D.flip_h = false
	elif mouse_direction < 0:
		$AnimatedSprite2D.flip_h = true

	# REMEMBER LAST DIRECTION
	if input_direction != Vector2.ZERO:
		last_direction = input_direction

	# DASH COOLDOWN
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	# START DASH
	if Input.is_action_just_pressed("dash"):
		if dash_cooldown_timer <= 0.0 and not is_dashing:
			start_dash(input_direction)

	# DASH MOVEMENT
	if is_dashing:

		dash_timer -= delta
		velocity = dash_direction * dash_speed

		if dash_timer <= 0.0:
			is_dashing = false

	# NORMAL MOVEMENT
	else:

		if input_direction != Vector2.ZERO:
			velocity = velocity.move_toward(
				input_direction * speed,
				acceleration * delta
			)
		else:
			velocity = velocity.move_toward(
				Vector2.ZERO,
				deceleration * delta
			)

	# PLAY ANIMATIONS
	if input_direction != Vector2.ZERO or velocity.length() > 10.0:
		$AnimatedSprite2D.play("run")
	else:
		$AnimatedSprite2D.play("idle")

	# MOVE PLAYER
	move_and_slide()


func start_dash(input_direction: Vector2) -> void:

	is_dashing = true
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown

	if input_direction != Vector2.ZERO:
		dash_direction = input_direction
	else:
		dash_direction = last_direction
