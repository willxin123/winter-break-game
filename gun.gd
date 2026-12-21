
extends Node2D

@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.1

# RECOIL SETTINGS
@export var recoil_distance: float = 10.0
@export var recoil_upward: float = 3.0
@export var recoil_recovery: float = 35.0

# MUZZLE FLASH
@export var flash_duration: float = 0.03

# CAMERA SHAKE
@export var shake_strength: float = 5
@export var shake_duration: float = 0.5

var can_shoot: bool = true
var recoil: float = 0.0

var original_gun_position: Vector2


func _ready() -> void:
	original_gun_position = $GunSprite.position
	$MuzzleFlash.visible = false


func _process(delta: float) -> void:

	# AIM AT MOUSE
	var mouse_position = get_global_mouse_position()
	look_at(mouse_position)

	# FLIP GUN
	if mouse_position.x < get_parent().global_position.x:
		scale.y = -1
	else:
		scale.y = 1

	# RECOVER RECOIL
	recoil = move_toward(
		recoil,
		0.0,
		recoil_recovery * delta
	)

	# APPLY BACKWARD AND UPWARD RECOIL
	$GunSprite.position = original_gun_position + Vector2(
		-recoil,
		-recoil * (recoil_upward / recoil_distance)
	)

	# SHOOT
	if Input.is_action_just_pressed("shoot") and can_shoot:
		shoot()


func shoot() -> void:

	if bullet_scene == null:
		return

	can_shoot = false

	# APPLY RECOIL
	recoil = recoil_distance

	# CAMERA SHAKE
	var camera = get_viewport().get_camera_2d()

	if camera:
		camera.shake(shake_strength, shake_duration)

	# SHOW MUZZLE FLASH
	$MuzzleFlash.visible = true

	# CREATE BULLET
	var bullet = bullet_scene.instantiate()

	var direction = (
		get_global_mouse_position() - $Muzzle.global_position
	).normalized()

	bullet.direction = direction
	bullet.global_position = $Muzzle.global_position

	get_tree().current_scene.add_child(bullet)

	# HIDE MUZZLE FLASH
	await get_tree().create_timer(flash_duration).timeout
	$MuzzleFlash.visible = false

	# FIRE RATE
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
