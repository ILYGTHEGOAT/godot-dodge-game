extends Node2D

const LEVEL_W = 3200
const LEVEL_H = 600

var score: int = 0
var game_over: bool = false
var won: bool = false

var player: CharacterBody2D
var score_label: Label
var overlay: Control
var msg_label: Label
var sub_label: Label

func _ready():
	build_level()
	create_player()
	create_camera()
	create_ui()
	start_game()

func start_game():
	score = 0
	game_over = false
	won = false
	player.reset()
	overlay.hide()
	update_score()
	build_enemies()
	build_coins()

func build_level():
	var ground = Color(0.25, 0.55, 0.2)
	var plat = Color(0.35, 0.3, 0.25)

	var bg = ColorRect.new()
	bg.color = Color(0.5, 0.7, 1.0)
	bg.size = Vector2(LEVEL_W, LEVEL_H)
	bg.position = Vector2(0, 0)
	bg.z_index = -10
	add_child(bg)

	for d in [
		[0, 560, 550, 40], [620, 560, 500, 40],
		[1190, 560, 700, 40], [1960, 560, 1240, 40]
	]:
		make_plat(d[0], d[1], d[2], d[3], ground)

	for d in [
		[200, 440, 120, 18], [450, 360, 100, 18],
		[680, 420, 100, 18], [900, 340, 120, 18],
		[1100, 440, 100, 18], [1350, 360, 120, 18],
		[1600, 420, 100, 18], [1800, 340, 120, 18],
		[2050, 440, 100, 18], [2300, 360, 120, 18],
		[2550, 420, 100, 18], [2800, 360, 120, 18]
	]:
		make_plat(d[0], d[1], d[2], d[3], plat)

	var flag = Area2D.new()
	flag.position = Vector2(3070, 520)
	flag.collision_layer = 0
	flag.collision_mask = 2
	flag.body_entered.connect(_on_goal)

	var fs = RectangleShape2D.new()
	fs.size = Vector2(40, 80)
	var fc = CollisionShape2D.new()
	fc.shape = fs
	flag.add_child(fc)

	var fv = ColorRect.new()
	fv.color = Color(0.1, 0.9, 0.2)
	fv.size = Vector2(20, 80)
	fv.position = Vector2(-10, -80)
	flag.add_child(fv)

	add_child(flag)

func make_plat(x, y, w, h, color):
	var body = StaticBody2D.new()
	body.position = Vector2(x + w/2, y + h/2)
	body.collision_layer = 1

	var rect = ColorRect.new()
	rect.color = color
	rect.size = Vector2(w, h)
	rect.position = Vector2(-w/2, -h/2)
	body.add_child(rect)

	var shape = RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var col = CollisionShape2D.new()
	col.shape = shape
	body.add_child(col)

	add_child(body)

func create_player():
	player = load("res://player.gd").new()
	player.position = Vector2(80, 500)
	add_child(player)
	player.scored.connect(_on_enemy_killed)

func create_camera():
	var cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_right = LEVEL_W
	cam.limit_top = -100
	cam.limit_bottom = LEVEL_H
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 4.0
	player.add_child(cam)

func create_ui():
	var canvas = CanvasLayer.new()
	canvas.layer = 1
	add_child(canvas)

	score_label = Label.new()
	score_label.text = "Score: 0"
	score_label.position = Vector2(16, 16)
	score_label.add_theme_color_override("font_color", Color(1, 1, 1))
	score_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(score_label)

	overlay = Control.new()
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(overlay)

	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.mouse_filter = Control.MOUSE_FILTER_PASS
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(bg)

	msg_label = Label.new()
	msg_label.position = Vector2(150, 180)
	msg_label.size = Vector2(500, 80)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg_label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	msg_label.add_theme_font_size_override("font_size", 52)
	overlay.add_child(msg_label)

	sub_label = Label.new()
	sub_label.position = Vector2(200, 280)
	sub_label.size = Vector2(400, 40)
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub_label.add_theme_color_override("font_color", Color(1, 1, 1))
	sub_label.add_theme_font_size_override("font_size", 28)
	overlay.add_child(sub_label)

func build_enemies():
	for p in [[300, 540], [750, 540], [1400, 540], [2200, 540], [2700, 540]]:
		var e = load("res://enemy.gd").new()
		e.position = Vector2(p[0], p[1])
		add_child(e)

func build_coins():
	var positions = [
		[260, 410], [300, 410], [500, 330], [730, 390],
		[950, 310], [1150, 410], [1400, 330], [1650, 390],
		[1850, 310], [2100, 410], [2350, 330], [2600, 390], [2850, 330]
	]
	for p in positions:
		var c = load("res://coin.gd").new()
		c.position = Vector2(p[0], p[1])
		c.collected.connect(_on_coin_collected)
		add_child(c)

func _on_coin_collected():
	score += 50
	update_score()

func _on_enemy_killed():
	score += 100
	update_score()

func show_game_over():
	game_over = true
	msg_label.text = "GAME OVER"
	sub_label.text = "Appuyez sur ESPACE pour rejouer"
	overlay.show()

func _on_goal(_body):
	if won or game_over: return
	won = true
	msg_label.text = "YOU WIN !"
	msg_label.add_theme_color_override("font_color", Color(0.2, 1, 0.3))
	sub_label.text = "Score final: " + str(score) + "\nAppuyez sur ESPACE"
	overlay.show()
	player.dead = true

func update_score():
	score_label.text = "Score: " + str(score)

func _input(event):
	if (game_over or won) and event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()
