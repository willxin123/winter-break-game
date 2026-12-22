
extends CharacterBody2D

# ENEMY STATS
@export var max_health: int = 3
@export var damage: int = 1

# MOVEMENT
@export var speed: float = 250.0
@export var acceleration: float = 2000.0

# DETECTION
@export var detection_range: float = 350.0
@export var attack_range: float = 35.0

# ATTACK
@export var attack_cooldown: float = 1.0

# KNOCKBACK
@export var knockback_force: float = 400.0
@export var knockback_friction: float = 2500

var current_health: int
var attack_timer: float = 0.0

var player: CharacterBody2D = null
var alerted: bool = false

var knockback_velocity: Vector2 = Vector2.ZERO

@onready var sprite = get_node_or_null("AnimatedSprite2D")


func _ready():
	current_health = max_health
	add_to_group("enemies")


func _physics_process(delta):

	attack_timer -= delta

	# FIND PLAYER
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")

	if player == null:
		return

	var distance = global_position.distance_to(player.global_position)

	# DETECT PLAYER
	if distance <= detection_range:
		alerted = true

	# KNOCKBACK
	if knockback_velocity.length() > 10.0:

		velocity = knockback_velocity

		knockback_velocity = knockback_velocity.move_toward(
			Vector2.ZERO,
			knockback_friction * delta
		)

	else:

		# CHASE PLAYER
		if alerted:

			if distance <= attack_range:

				velocity = velocity.move_toward(
					Vector2.ZERO,
					acceleration * delta
				)

				if attack_timer <= 0:
					attack()
					attack_timer = attack_cooldown

			else:

				var direction = global_position.direction_to(
					player.global_position
				)

				velocity = velocity.move_toward(
					direction * speed,
					acceleration * delta
				)

				if sprite != null:
					sprite.flip_h = direction.x < 0

		else:

			velocity = velocity.move_toward(
				Vector2.ZERO,
				acceleration * delta
			)

	move_and_slide()


# ATTACK PLAYER
func attack():

	if player != null and is_instance_valid(player):
		if global_position.distance_to(player.global_position) <= attack_range:
			player.take_damage(damage)


# TAKE DAMAGE
func take_damage(
	amount: int,
	bullet_direction: Vector2 = Vector2.ZERO,
	is_charged: bool = false
):

	alerted = true
	current_health -= amount

	# KNOCKBACK
	var force = knockback_force

	if is_charged:
		force *= 2.5

	if bullet_direction != Vector2.ZERO:
		knockback_velocity = bullet_direction.normalized() * force

	# HIT FLASH
	if sprite != null:
		sprite.modulate = Color.BLACK

		var tween = create_tween()
		tween.tween_property(
			sprite,
			"modulate",
			Color.WHITE,
			0.15
		)

	print("Enemy health: ", current_health)

	if current_health <= 0:
		die()
func die():
	queue_free()
