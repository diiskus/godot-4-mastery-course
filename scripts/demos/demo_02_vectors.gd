extends Control

var _knight: Sprite2D
var _guard: Sprite2D
var _mode_lerp: bool = false
var _speed: float = 260.0
var _info_lbl: Label
var _guard_angle: float = 0.0
var _in_fov: bool = false
var _arena: Control

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	vbox.add_child(bar)

	var mode_btn := Button.new()
	mode_btn.text = "Режим: move_toward()"
	UITheme.style_button(mode_btn, UITheme.ACCENT_CYAN)
	mode_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_mode_lerp = not _mode_lerp
		mode_btn.text = "Режим: lerp(exp)" if _mode_lerp else "Режим: move_toward()"
	)
	bar.add_child(mode_btn)

	_info_lbl = Label.new()
	_info_lbl.size_flags_horizontal = SIZE_EXPAND_FILL
	_info_lbl.add_theme_font_size_override("font_size", 13)
	bar.add_child(_info_lbl)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.draw.connect(_on_arena_draw)
	vbox.add_child(_arena)

	_guard = Sprite2D.new()
	_guard.texture = load("res://assets/tiny_dungeon/Tiles/tile_0109.png")
	_guard.scale = Vector2(3.5, 3.5)
	_guard.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_guard.position = Vector2(330, 260)
	_arena.add_child(_guard)

	_knight = Sprite2D.new()
	_knight.texture = load("res://assets/tiny_dungeon/Tiles/tile_0096.png")
	_knight.scale = Vector2(3, 3)
	_knight.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_knight.position = Vector2(120, 120)
	_arena.add_child(_knight)

func _process(delta: float) -> void:
	var target := _arena.get_local_mouse_position()
	if _arena.size.x > 64.0 and _arena.size.y > 64.0:
		target = target.clamp(Vector2(24, 24), _arena.size - Vector2(24, 24))

	if _mode_lerp:
		_knight.position = _knight.position.lerp(target, 1.0 - exp(-6.0 * delta))
	else:
		_knight.position = _knight.position.move_toward(target, _speed * delta)

	_guard_angle += delta * 0.7
	var forward := Vector2.RIGHT.rotated(_guard_angle)
	var to_knight := (_knight.position - _guard.position).normalized()
	var dot_val := forward.dot(to_knight)
	_in_fov = dot_val > 0.7

	_guard.modulate = UITheme.ACCENT_RED if _in_fov else Color.WHITE
	_info_lbl.text = "dot = %.2f  |  %s" % [dot_val, "ОБНАРУЖЕН (dot > 0.7)!" if _in_fov else "Скрыт"]
	_info_lbl.add_theme_color_override("font_color", UITheme.ACCENT_RED if _in_fov else UITheme.ACCENT_GREEN)
	_arena.queue_redraw()

func _on_arena_draw() -> void:
	var gpos := _guard.position
	var col := Color(0.97, 0.44, 0.44, 0.25) if _in_fov else Color(0.98, 0.75, 0.14, 0.20)
	var radius := 190.0
	var half_fov := acos(0.7)
	var pts := PackedVector2Array([gpos])
	for i in range(17):
		var a := _guard_angle - half_fov + (2.0 * half_fov) * (float(i) / 16.0)
		pts.append(gpos + Vector2.RIGHT.rotated(a) * radius)
	_arena.draw_colored_polygon(pts, col)
	_arena.draw_line(gpos, gpos + Vector2.RIGHT.rotated(_guard_angle) * radius, UITheme.ACCENT_GOLD, 2.0)
	_arena.draw_line(_knight.position, gpos, Color(1, 1, 1, 0.25), 1.5)
