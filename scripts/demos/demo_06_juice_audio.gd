extends Control

var _dummy: Sprite2D
var _arena: Control
var _cam: Camera2D
var _particles: CPUParticles2D
var _base_pos := Vector2(330, 220)

var _use_hitstop := true
var _use_flash := true
var _use_squash := true
var _use_knockback := true
var _use_shake := true
var _use_numbers := true
var _use_particles := true
var _use_audio := true

var _trauma := 0.0

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	vbox.add_child(grid)

	var toggles := [
		["Hitstop (Freeze)", "_use_hitstop"],
		["Hit Flash", "_use_flash"],
		["Squash & Stretch", "_use_squash"],
		["Knockback", "_use_knockback"],
		["Screen Shake", "_use_shake"],
		["Цифры урона", "_use_numbers"],
		["Частицы", "_use_particles"],
		["Аудио (Pitch)", "_use_audio"],
	]
	for t in toggles:
		var cb := CheckBox.new()
		cb.text = t[0]
		cb.button_pressed = true
		var prop: String = t[1]
		cb.toggled.connect(func(v: bool): set(prop, v))
		grid.add_child(cb)

	var hit_btn := Button.new()
	hit_btn.text = "УДАРИТЬ МИМИКА!"
	hit_btn.custom_minimum_size = Vector2(0, 44)
	UITheme.style_button(hit_btn, UITheme.ACCENT_GOLD)
	hit_btn.pressed.connect(_hit_dummy)
	vbox.add_child(hit_btn)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.clip_contents = true
	vbox.add_child(_arena)

	_cam = Camera2D.new()
	_cam.position = _base_pos
	_arena.add_child(_cam)

	_dummy = Sprite2D.new()
	_dummy.texture = load("res://assets/tiny_dungeon/Tiles/tile_0091.png")
	_dummy.scale = Vector2(5, 5)
	_dummy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dummy.position = _base_pos
	_arena.add_child(_dummy)

	_particles = CPUParticles2D.new()
	_particles.position = _base_pos
	_particles.emitting = false
	_particles.one_shot = true
	_particles.explosiveness = 1.0
	_particles.amount = 18
	_particles.lifetime = 0.45
	_particles.spread = 180.0
	_particles.initial_velocity_min = 90.0
	_particles.initial_velocity_max = 220.0
	_particles.scale_amount_min = 4.0
	_particles.scale_amount_max = 8.0
	_particles.color = UITheme.ACCENT_GOLD
	_arena.add_child(_particles)

func _hit_dummy() -> void:
	if _use_audio:
		CourseData.play_sfx("tap")
	if _use_hitstop:
		OS.delay_msec(45)
	if _use_flash:
		_dummy.modulate = Color(3.0, 3.0, 3.0)
		create_tween().tween_property(_dummy, "modulate", Color.WHITE, 0.14)
	if _use_squash:
		_dummy.scale = Vector2(6.5, 3.5)
		create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT).tween_property(_dummy, "scale", Vector2(5, 5), 0.35)
	if _use_knockback:
		_dummy.position = _base_pos + Vector2(randf_range(-18, 18), -14)
		create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_dummy, "position", _base_pos, 0.2)
	if _use_shake:
		_trauma = 0.85
	if _use_particles:
		_particles.restart()
	if _use_numbers:
		var dmg := Label.new()
		dmg.text = "-" + str(randi_range(18, 42))
		dmg.position = _base_pos + Vector2(randf_range(-20, 20), -55)
		dmg.add_theme_font_size_override("font_size", 22)
		dmg.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
		_arena.add_child(dmg)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(dmg, "position:y", dmg.position.y - 50.0, 0.55)
		tw.tween_property(dmg, "modulate:a", 0.0, 0.55)
		tw.chain().tween_callback(dmg.queue_free)

func _process(delta: float) -> void:
	if _trauma > 0.0:
		_trauma = maxf(_trauma - 2.8 * delta, 0.0)
		var s := _trauma * _trauma
		_cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 16.0 * s
	else:
		_cam.offset = Vector2.ZERO
