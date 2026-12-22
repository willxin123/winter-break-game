
extends CharacterBody2D

# MOVEMENT SETTINGS
@export var speed: float = 400.0
@export var acceleration: float = 2500.0
@export var deceleration: float = 2500.0

# DASH SETTINGS
@export var dash_speed: float = 800.0
@export var dash_duration: float = 0.20
@export var roll_spin_rotations: float = 2.0
@export var roll_invincibility_duration: float = 0.2

# STAMINA SETTINGS
@export var max_stamina: float = 30.0
@export var roll_stamina_cost: float = 10.0
@export var stamina_regen_rate: float = 6.0
@export var stamina_regen_delay: float = 0.5

var current_stamina: float
var stamina_regen_timer: float = 0.0

# HEALTH SETTINGS
@export var max_health: int = 5
@export var invincibility_duration: float = 1.0

var current_health: int
var invincibility_timer: float = 0.0

# NODES
@onready var health_bar: ProgressBar = $CanvasLayer/HealthBar
@onready var stamina_bar: ProgressBar = $CanvasLayer/StaminaBar
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var gun: Node2D = $Gun

# DASH VARIABLES
var is_dashing: bool = false
var dash_timer: float = 0.0
var roll_spin_angle: float = 0.0

var last_direction: Vector2 = Vector2.RIGHT
var dash_direction: Vector2 = Vector2.RIGHT


func _ready() -> void:

	current_health = max_health
	current_stamina = max_stamina

	add_to_group("player")

	health_bar.max_value = max_health
	health_bar.value = current_health

	stamina_bar.max_value = max_stamina
	stamina_bar.value = current_stamina


func _physics_process(delta: float) -> void:

	# INVINCIBILITY TIMER
	if invincibility_timer > 0.0:
		invincibility_timer -= delta

	# STAMINA REGENERATION
	if not is_dashing:

		if stamina_regen_timer > 0.0:
			stamina_regen_timer -= delta

		elif current_stamina < max_stamina:

			current_stamina += stamina_regen_rate * delta
			current_stamina = minf(current_stamina, max_stamina)

	# UPDATE STAMINA BAR
	stamina_bar.value = current_stamina

	# GET MOVEMENT INPUT
	var input_direction := Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)

	# FLIP CHARACTER BASED ON MOUSE
	if not is_dashing:

		var mouse_direction = get_global_mouse_position().x - global_position.x

		if mouse_direction > 0:
			sprite.flip_h = false
		elif mouse_direction < 0:
			sprite.flip_h = true

	# REMEMBER LAST DIRECTION
	if input_direction != Vector2.ZERO:
		last_direction = input_direction

	# START ROLL
	if Input.is_action_just_pressed("dash"):
		if current_stamina >= roll_stamina_cost and not is_dashing:
			start_dash(input_direction)

	# DASH MOVEMENT
	if is_dashing:

		dash_timer -= delta

		velocity = dash_direction * dash_speed

		# SPIN SPRITE
		roll_spin_angle += (
			TAU * roll_spin_rotations * delta / dash_duration
		)

		sprite.rotation = dash_direction.angle() + roll_spin_angle

		# ROLL ANIMATION
		if sprite.animation != "roll":
			sprite.play("roll")

		# END ROLL
		if dash_timer <= 0.0:
			end_dash()

	# NORMAL MOVEMENT
	else:

		sprite.rotation = 0.0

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

		# NORMAL ANIMATIONS
		if input_direction != Vector2.ZERO or velocity.length() > 10.0:

			if sprite.animation != "run":
				sprite.play("run")

		else:

			if sprite.animation != "idle":
				sprite.play("idle")

	move_and_slide()


# START ROLL
func start_dash(input_direction: Vector2) -> void:

	is_dashing = true

	dash_timer = dash_duration
	roll_spin_angle = 0.0

	# CONSUME STAMINA
	current_stamina -= roll_stamina_cost
	current_stamina = maxf(current_stamina, 0.0)

	stamina_regen_timer = stamina_regen_delay
	stamina_bar.value = current_stamina

	# SET ROLL DIRECTION
	if input_direction != Vector2.ZERO:
		dash_direction = input_direction.normalized()
	else:
		dash_direction = last_direction.normalized()

	# TEMPORARY INVINCIBILITY
	invincibility_timer = maxf(
		invincibility_timer,
		roll_invincibility_duration
	)

	# HIDE AND DISABLE GUN
	gun.visible = false
	gun.set_process(false)
	gun.set_physics_process(false)
	gun.set_process_input(false)
	gun.set_process_unhandled_input(false)

	# START ROLL
	sprite.play("roll")
	sprite.rotation = dash_direction.angle()


# END ROLL
func end_dash() -> void:

	is_dashing = false

	sprite.rotation = 0.0
	roll_spin_angle = 0.0

	# SHOW AND RE-ENABLE GUN
	gun.visible = true
	gun.set_process(true)
	gun.set_physics_process(true)
	gun.set_process_input(true)
	gun.set_process_unhandled_input(true)


# TAKE DAMAGE
func take_damage(amount: int) -> void:

	if invincibility_timer > 0.0:
		return

	current_health -= amount
	current_health = clampi(current_health, 0, max_health)

	invincibility_timer = invincibility_duration

	update_health_bar()

	print("Player health: ", current_health)

	# HIT FLASH
	sprite.modulate = Color.BLACK

	var tween = create_tween()

	tween.tween_property(
		sprite,
		"modulate",
		Color.WHITE,
		0.2
	)

	# SCREEN SHAKE
	var camera = get_node_or_null("Camera2D")

	if camera != null and camera.has_method("shake"):
		camera.shake(8.0, 0.2)

	if current_health <= 0:
		die()


# UPDATE HEALTH BAR
func update_health_bar() -> void:

	health_bar.value = current_health


# DEATH
func die() -> void:

	print("PLAYER DIED")
	get_tree().reload_current_scene()
