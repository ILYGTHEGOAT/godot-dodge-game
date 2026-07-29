extends Area2D

signal collected

func _ready():
	add_to_group("coins")
	collision_layer = 0
	collision_mask = 2

	var rect = ColorRect.new()
	rect.color = Color(1, 0.85, 0)
	rect.size = Vector2(14, 14)
	rect.position = Vector2(-7, -7)
	add_child(rect)

	var shape = RectangleShape2D.new()
	shape.size = Vector2(14, 14)
	var col = CollisionShape2D.new()
	col.shape = shape
	add_child(col)

	body_entered.connect(_on_touch)

func _on_touch(body):
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
