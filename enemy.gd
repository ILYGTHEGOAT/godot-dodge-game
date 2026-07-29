extends CharacterBody2D

@export var speed: float = 60.0
var dir: int = -1

func _ready():
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1 | 2

	var rect = ColorRect.new()
	rect.color = Color(0.85, 0.15, 0.15)
	rect.size = Vector2(28, 24)
	rect.position = Vector2(-14, -24)
	add_child(rect)

	var shape = RectangleShape2D.new()
	shape.size = Vector2(24, 22)
	var col = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -12)
	add_child(col)

func _physics_process(delta):
	velocity.y += 1100 * delta
	velocity.x = dir * speed
	move_and_slide()

	if is_on_wall():
		dir *= -1

	if position.y > 700:
		queue_free()
