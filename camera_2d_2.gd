
extends Camera2D

# MOUSE LOOK-AHEAD
@export var mouse_influence: float = 0.2
@export var max_look_distance: float = 100.0
@export var camera_smoothness: float = 5.0

# SCREEN SHAKE
var shake_strength: float = 0.0
var shake_timer: float = 0.0
var shake_duration: float = 0.07

var target_offset: Vector2 = Vector2.ZERO


func _process(delta: float) -> void:

	# GET MOUSE POSITION
	var mouse_position = get_global_mouse_position()
	var player_position = get_parent().global_position

	# CALCULATE LOOK-AHEAD
	var mouse_direction = mouse_position - player_position

	var look_offset = mouse_direction * mouse_influence
	look_offset = look_offset.limit_length(max_look_distance)

	# SMOOTH CAMERA MOVEMENT
	target_offset = target_offset.lerp(
		look_offset,
		camera_smoothness * delta
	)

	# SCREEN SHAKE
	var shake_offset = Vector2.ZERO

	if shake_timer > 0.0:
		shake_timer -= delta

		var amount = shake_strength * clamp(
			shake_timer / shake_duration,
			0.0,
			1.0
		)

		shake_offset = Vector2(
			randf_range(-amount, amount),
			randf_range(-amount, amount)
		)

	# COMBINE CAMERA EFFECTS
	offset = target_offset + shake_offset


func shake(strength: float, duration: float) -> void:
	shake_strength = strength
	shake_duration = duration
	shake_timer = duration
