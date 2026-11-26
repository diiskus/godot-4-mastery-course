extends Control

var _world: Node2D
var _ysort_group: Node2D
var _player: Sprite2D
var _cam: Camera2D
var _floor_layer: TileMapLayer
var _trauma: float = 0.0
var _nearest: bool = true

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	var filter_btn := Button.new()
	filter_btn.text = "Filter: Nearest"
	UITheme.style_button(filter_btn, UITheme.ACCENT_GREEN)
	filter_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_nearest = not _nearest
		var f := CanvasItem.TEXTURE_FILTER_NEAREST if _nearest else CanvasItem.TEXTURE_FILTER_LINEAR
		_world.texture_filter = f
		filter_btn.text = "Filter: Nearest" if _nearest else "Filter: Linear (Мыло)"
	)
	bar.add_child(filter_btn)

	var ysort_btn := Button.new()
	ysort_btn.text = "YSort: ВКЛ"
	UITheme.style_button(ysort_btn, UITheme.ACCENT_CYAN)
	ysort_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_ysort_group.y_sort_enabled = not _ysort_group.y_sort_enabled
		ysort_btn.text = "YSort: ВКЛ" if _ysort_group.y_sort_enabled else "YSort: ВЫКЛ"
	)
	bar.add_child(ysort_btn)

	var shake_btn := Button.new()
	shake_btn.text = "Screen Shake!"
	UITheme.style_button(shake_btn, UITheme.ACCENT_GOLD)
	shake_btn.pressed.connect(func():
		CourseData.play_sfx("tap")
		_trauma = 1.0
	)
	bar.add_child(shake_btn)

	var zoom_slider := HSlider.new()
	zoom_slider.min_value = 1.5
	zoom_slider.max_value = 4.5
	zoom_slider.step = 0.1
	zoom_slider.value = 3.0
	zoom_slider.custom_minimum_size = Vector2(110, 0)
	zoom_slider.value_changed.connect(func(v: float): _cam.zoom = Vector2(v, v))
	bar.add_child(zoom_slider)

	var host := Control.new()
	host.size_flags_vertical = SIZE_EXPAND_FILL
	host.clip_contents = true
	vbox.add_child(host)

	_world = Node2D.new()
	_world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.add_child(_world)

	# Build TileMapLayer with Kenney tilemap_packed.png
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tiny_dungeon/Tilemap/tilemap_packed.png")
	src.texture_region_size = Vector2i(16, 16)
	src.create_tile(Vector2i(0, 4)) # sandy floor
	src.create_tile(Vector2i(1, 4)) # speckled floor
	src.create_tile(Vector2i(4, 3)) # stone wall
	ts.add_source(src, 0)

	_floor_layer = TileMapLayer.new()
	_floor_layer.tile_set = ts
	for x in range(-10, 12):
		for y in range(-8, 10):
			var is_border := (x == -10 or x == 11 or y == -8 or y == 9)
			var atlas := Vector2i(4, 3) if is_border else (Vector2i(1, 4) if (x + y) % 3 == 0 else Vector2i(0, 4))
			_floor_layer.set_cell(Vector2i(x, y), 0, atlas)
	_world.add_child(_floor_layer)

	_ysort_group = Node2D.new()
	_ysort_group.y_sort_enabled = true
	_world.add_child(_ysort_group)

	for pos in [Vector2(-32, -16), Vector2(48, 16), Vector2(0, 48), Vector2(-64, 32)]:
		var crate := Sprite2D.new()
		crate.texture = load("res://assets/tiny_dungeon/Tiles/tile_0063.png")
		crate.position = pos
		_ysort_group.add_child(crate)

	_player = Sprite2D.new()
	_player.texture = load("res://assets/tiny_dungeon/Tiles/tile_0096.png")
	_player.position = Vector2(0, 0)
	_ysort_group.add_child(_player)

	_cam = Camera2D.new()
	_cam.zoom = Vector2(3, 3)
	_cam.position_smoothing_enabled = true
	_cam.position_smoothing_speed = 8.0
	_player.add_child(_cam)

func _process(delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A): dir.x -= 1
	if Input.is_key_pressed(KEY_D): dir.x += 1
	if Input.is_key_pressed(KEY_W): dir.y -= 1
	if Input.is_key_pressed(KEY_S): dir.y += 1
	dir = dir.normalized()
	_player.position += dir * 95.0 * delta
	_player.position = _player.position.clamp(Vector2(-140, -100), Vector2(150, 120))
	if dir.x != 0:
		_player.flip_h = dir.x < 0

	if _trauma > 0.0:
		_trauma = maxf(_trauma - 2.2 * delta, 0.0)
		var s := _trauma * _trauma
		_cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 14.0 * s
	else:
		_cam.offset = Vector2.ZERO
