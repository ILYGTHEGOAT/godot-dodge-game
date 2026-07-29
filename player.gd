extends CharacterBody2D

@export var speed: float = 280.0
@export var jump_vel: float = -420.0
@export var gravity: float = 1100.0

signal scored

var dead: bool = false
var start_pos: Vector2

func _ready():
	start_pos = position
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1 | 4

	var rect = ColorRect.new()
	rect.color = Color(0.1, 0.5, 0.9)
	rect.size = Vector2(30, 44)
	rect.position = Vector2(-15, -44)
	add_child(rect)

	var shape = RectangleShape2D.new()
	shape.size = Vector2(26, 42)
	var col = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -21)
	add_child(col)

func _physics_process(delta):
	if dead: return

	velocity.y += gravity * delta
	velocity.x = Input.get_axis("ui_left", "ui_right") * speed

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_vel
	if Input.is_action_just_released("ui_accept") and velocity.y < -100:
		velocity.y *= 0.45

	move_and_slide()

	for i in range(get_slide_collision_count()):
		var c = get_slide_collision(i)
		if c.get_collider().is_in_group("enemy"):
			if c.get_normal().y < -0.5:
				c.get_collider().queue_free()
				velocity.y = -350
				scored.emit()
			else:
				die()

	if global_position.y > 650:
		die()

func die():
	if dead: return
	dead = true
	velocity = Vector2.ZERO
	$"..".game_over = true
	$"..".show_game_over()

func reset():
	dead = false
	velocity = Vector2.ZERO
	position = start_pos
