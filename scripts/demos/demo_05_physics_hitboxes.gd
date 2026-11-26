extends Control

var _arena: Control
var _ray: RayCast2D
var _enemy_area: Area2D
var _enemy_spr: Sprite2D
var _status_lbl: Label
var _mask_world: bool = true
var _mask_enemy: bool = true
var _projectiles: Array[Area2D] = []

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	vbox.add_child(bar)

	var cb_world := CheckBox.new()
	cb_world.text = "Mask Bit 1: Стена (Layer 1)"
	cb_world.button_pressed = true
	cb_world.toggled.connect(func(v: bool):
		CourseData.play_sfx("switch")
		_mask_world = v
		_update_ray_mask()
	)
	bar.add_child(cb_world)

	var cb_enemy := CheckBox.new()
	cb_enemy.text = "Mask Bit 2: Hurtbox (Layer 2)"
	cb_enemy.button_pressed = true
	cb_enemy.toggled.connect(func(v: bool):
		CourseData.play_sfx("switch")
		_mask_enemy = v
		_update_ray_mask()
	)
	bar.add_child(cb_enemy)

	var fire_btn := Button.new()
	fire_btn.text = "Выстрел (Hitbox)"
	UITheme.style_button(fire_btn, UITheme.ACCENT_RED)
	fire_btn.pressed.connect(_fire_projectile)
	bar.add_child(fire_btn)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
	vbox.add_child(_status_lbl)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.draw.connect(_on_arena_draw)
	vbox.add_child(_arena)

	# Player turret
	var player_spr := Sprite2D.new()
	player_spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0096.png")
	player_spr.scale = Vector2(3, 3)
	player_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_spr.position = Vector2(80, 220)
	_arena.add_child(player_spr)

	_ray = RayCast2D.new()
	_ray.position = Vector2(105, 220)
	_ray.target_position = Vector2(460, 0)
	_ray.collide_with_areas = true
	_ray.collide_with_bodies = true
	_arena.add_child(_ray)

	# Wall on Layer 1
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	wall.position = Vector2(280, 220)
	var wall_col := CollisionShape2D.new()
	var wall_rect := RectangleShape2D.new()
	wall_rect.size = Vector2(36, 140)
	wall_col.shape = wall_rect
	wall.add_child(wall_col)
	var wall_vis := ColorRect.new()
	wall_vis.color = UITheme.BORDER_SUBTLE
	wall_vis.size = Vector2(36, 140)
	wall_vis.position = Vector2(-18, -70)
	wall.add_child(wall_vis)
	var wall_lbl := Label.new()
	wall_lbl.text = "Layer 1\nСтена"
	wall_lbl.position = Vector2(-26, -110)
	wall_lbl.add_theme_font_size_override("font_size", 11)
	wall.add_child(wall_lbl)
	_arena.add_child(wall)

	# Enemy Hurtbox on Layer 2
	_enemy_area = Area2D.new()
	_enemy_area.collision_layer = 2
	_enemy_area.collision_mask = 0
	_enemy_area.position = Vector2(470, 220)
	var e_col := CollisionShape2D.new()
	var e_shape := CircleShape2D.new()
	e_shape.radius = 28
	e_col.shape = e_shape
	_enemy_area.add_child(e_col)
	_enemy_spr = Sprite2D.new()
	_enemy_spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0108.png")
	_enemy_spr.scale = Vector2(3.5, 3.5)
	_enemy_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_enemy_area.add_child(_enemy_spr)
	var e_lbl := Label.new()
	e_lbl.text = "Layer 2\nHurtbox"
	e_lbl.position = Vector2(-28, -68)
	e_lbl.add_theme_font_size_override("font_size", 11)
	_enemy_area.add_child(e_lbl)
	_arena.add_child(_enemy_area)

	_update_ray_mask()

func _update_ray_mask() -> void:
	var m := 0
	if _mask_world: m |= 1
	if _mask_enemy: m |= 2
	_ray.collision_mask = m

func _fire_projectile() -> void:
	CourseData.play_sfx("tap")
	var proj := Area2D.new()
	proj.position = Vector2(105, 220)
	proj.collision_layer = 4
	proj.collision_mask = _ray.collision_mask
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 10
	cs.shape = sh
	proj.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0103.png")
	spr.scale = Vector2(2.2, 2.2)
	spr.rotation = PI * 0.5
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	proj.add_child(spr)

	proj.body_entered.connect(func(_b):
		_status_lbl.text = "Пуля попала в СТЕНУ (Layer 1)!"
		proj.queue_free()
	)
	proj.area_entered.connect(func(_a):
		_status_lbl.text = "Прямое попадание в HURTBOX (Layer 2)!"
		CourseData.play_sfx("success")
		_enemy_spr.modulate = UITheme.ACCENT_RED
		create_tween().tween_property(_enemy_spr, "modulate", Color.WHITE, 0.25)
		proj.queue_free()
	)
	_arena.add_child(proj)
	_projectiles.append(proj)

func _physics_process(delta: float) -> void:
	for i in range(_projectiles.size() - 1, -1, -1):
		var p := _projectiles[i]
		if not is_instance_valid(p):
			_projectiles.remove_at(i)
			continue
		p.position.x += 360.0 * delta
		if p.position.x > 640:
			p.queue_free()
			_projectiles.remove_at(i)
	_arena.queue_redraw()

func _on_arena_draw() -> void:
	var start := _ray.position
	var end := start + _ray.target_position
	if _ray.is_colliding():
		end = _ray.get_collision_point() - _arena.global_position
	_arena.draw_line(start, end, UITheme.ACCENT_RED if _ray.is_colliding() else UITheme.ACCENT_GREEN, 3.0)
	if _ray.is_colliding():
		_arena.draw_circle(end, 6.0, UITheme.ACCENT_GOLD)
