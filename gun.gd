
extends Node2D

@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.1

# AMMO
@export var magazine_size: int = 24
@export var reload_time: float = 1.5
@export var ammo_label: Label

var current_ammo: int = 0
var is_reloading: bool = false
var can_shoot: bool = true

# RECOIL
@export var recoil_distance: float = 10.0
@export var recoil_upward: float = 3.0
@export var recoil_recovery: float = 35.0

var recoil: float = 0.0
var original_gun_position: Vector2

# MUZZLE FLASH
@export var flash_duration: float = 0.03

# CAMERA SHAKE
@export var shake_strength: float = 5.0
@export var shake_duration: float = 0.5


func _ready() -> void:
	original_gun_position = $GunSprite.position
	$MuzzleFlash.visible = false

	current_ammo = magazine_size
	update_ammo_display()


func _process(delta: float) -> void:

	# AIM AT MOUSE
	var mouse_position = get_global_mouse_position()
	look_at(mouse_position)

	# FLIP GUN
	if mouse_position.x < get_parent().global_position.x:
		scale.y = -1
	else:
		scale.y = 1

	# RECOIL RECOVERY
	recoil = move_toward(recoil, 0.0, recoil_recovery * delta)

	$GunSprite.position = original_gun_position + Vector2(
		-recoil,
		-recoil * (recoil_upward / maxf(recoil_distance, 0.001))
	)

	# RELOAD
	if Input.is_action_just_pressed("reload"):
		reload()

	# SHOOT
	if Input.is_action_just_pressed("shoot"):
		if can_shoot and not is_reloading:
			shoot()


func shoot() -> void:

	if not can_shoot or is_reloading:
		return

	if current_ammo <= 0:
		reload()
		return

	if bullet_scene == null:
		print("ERROR: No bullet scene assigned!")
		return

	can_shoot = false

	# AMMO
	current_ammo -= 1
	update_ammo_display()

	# RECOIL
	recoil = recoil_distance

	# CAMERA SHAKE
	var camera = get_viewport().get_camera_2d()

	if camera and camera.has_method("shake"):
		camera.shake(shake_strength, shake_duration)

	# MUZZLE FLASH
	$MuzzleFlash.visible = true
	$MuzzleFlash.rotation = randf_range(-PI, PI)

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

	# FIRE COOLDOWN
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

	# AUTOMATIC RELOAD
	if current_ammo <= 0:
		reload()


func reload() -> void:

	if is_reloading or current_ammo >= magazine_size:
		return

	is_reloading = true
	can_shoot = false

	await get_tree().create_timer(reload_time).timeout

	current_ammo = magazine_size
	update_ammo_display()

	is_reloading = false
	can_shoot = true


func update_ammo_display() -> void:

	if ammo_label:
		ammo_label.text = str(current_ammo) + " / " + str(magazine_size)
