
extends Area2D

@export var speed: float = 1600.0
@export var lifetime: float = 1.5

var direction: Vector2 = Vector2.RIGHT
var life_timer: float = 0.0


func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	# MOVE IN A STRAIGHT LINE
	global_position += direction * speed * delta

	# REMOVE BULLET AFTER A SHORT TIME
	life_timer += delta
	if life_timer >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		queue_free()
