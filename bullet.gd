
extends Area2D

@export var speed: float = 1600.0
@export var lifetime: float = 1.5

# DAMAGE
@export var normal_damage: int = 1
@export var charged_damage: int = 3

var damage: int = 1
var is_charged: bool = false

var direction: Vector2 = Vector2.RIGHT
var life_timer: float = 0.0


func _ready() -> void:
	rotation = direction.angle()

	body_entered.connect(_on_body_entered)

	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)


func _physics_process(delta: float) -> void:

	global_position += direction * speed * delta

	life_timer += delta

	if life_timer >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:

	if body.is_in_group("enemies"):

		if body.has_method("take_damage"):

			body.take_damage(
				damage,
				direction,
				is_charged
			)

		queue_free()


func _on_screen_exited() -> void:
	queue_free()
