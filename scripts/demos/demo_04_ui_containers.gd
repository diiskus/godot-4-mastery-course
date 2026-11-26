extends Control

var _sim_window: PanelContainer
var _container_host: Control
var _active_container: Container
var _expand_fill: bool = true
var _mode: String = "hbox"

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	for m in [["HBox", "hbox"], ["VBox", "vbox"], ["Grid(2)", "grid"]]:
		var btn := Button.new()
		btn.text = m[0]
		UITheme.style_button(btn, UITheme.ACCENT_PURPLE)
		var mode_val: String = m[1]
		btn.pressed.connect(func():
			CourseData.play_sfx("click")
			_mode = mode_val
			_rebuild_cards()
		)
		bar.add_child(btn)

	var flag_btn := Button.new()
	flag_btn.text = "SizeFlag: EXPAND_FILL"
	UITheme.style_button(flag_btn, UITheme.ACCENT_CYAN)
	flag_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_expand_fill = not _expand_fill
		flag_btn.text = "SizeFlag: EXPAND_FILL" if _expand_fill else "SizeFlag: SHRINK_CENTER"
		_rebuild_cards()
	)
	bar.add_child(flag_btn)

	var width_lbl := Label.new()
	width_lbl.text = "Ширина:"
	bar.add_child(width_lbl)

	var w_slider := HSlider.new()
	w_slider.min_value = 260
	w_slider.max_value = 660
	w_slider.value = 540
	w_slider.custom_minimum_size = Vector2(140, 0)
	w_slider.value_changed.connect(func(v: float): _sim_window.custom_minimum_size.x = v)
	bar.add_child(w_slider)

	var center := CenterContainer.new()
	center.size_flags_vertical = SIZE_EXPAND_FILL
	vbox.add_child(center)

	_sim_window = PanelContainer.new()
	_sim_window.custom_minimum_size = Vector2(540, 260)
	_sim_window.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, UITheme.ACCENT_PURPLE, 10, 2, 12))
	center.add_child(_sim_window)

	_container_host = Control.new()
	_container_host.size_flags_horizontal = SIZE_EXPAND_FILL
	_container_host.size_flags_vertical = SIZE_EXPAND_FILL
	_sim_window.add_child(_container_host)

	_rebuild_cards()

	# 9-Slice comparison at bottom
	var cmp_box := HBoxContainer.new()
	cmp_box.add_theme_constant_override("separation", 16)
	cmp_box.custom_minimum_size = Vector2(0, 120)
	vbox.add_child(cmp_box)

	var tex := load(UITheme.PANEL_BLUE_TEX)
	var bad_panel := VBoxContainer.new()
	bad_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	cmp_box.add_child(bad_panel)
	var bad_lbl := Label.new()
	bad_lbl.text = "Обычный TextureRect (мыльные углы)"
	bad_lbl.add_theme_font_size_override("font_size", 12)
	bad_lbl.add_theme_color_override("font_color", UITheme.ACCENT_RED)
	bad_panel.add_child(bad_lbl)
	var bad_tr := TextureRect.new()
	bad_tr.texture = tex
	bad_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bad_tr.stretch_mode = TextureRect.STRETCH_SCALE
	bad_tr.size_flags_vertical = SIZE_EXPAND_FILL
	bad_panel.add_child(bad_tr)

	var good_panel := VBoxContainer.new()
	good_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	cmp_box.add_child(good_panel)
	var good_lbl := Label.new()
	good_lbl.text = "NinePatchRect 9-Slice (чёткие углы!)"
	good_lbl.add_theme_font_size_override("font_size", 12)
	good_lbl.add_theme_color_override("font_color", UITheme.ACCENT_GREEN)
	good_panel.add_child(good_lbl)
	var np := NinePatchRect.new()
	np.texture = tex
	np.patch_margin_left = 12
	np.patch_margin_right = 12
	np.patch_margin_top = 12
	np.patch_margin_bottom = 12
	np.size_flags_vertical = SIZE_EXPAND_FILL
	good_panel.add_child(np)

func _rebuild_cards() -> void:
	if is_instance_valid(_active_container):
		_active_container.queue_free()

	match _mode:
		"hbox": _active_container = HBoxContainer.new()
		"vbox": _active_container = VBoxContainer.new()
		"grid":
			var g := GridContainer.new()
			g.columns = 2
			_active_container = g

	_active_container.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_active_container.add_theme_constant_override("separation", 10)
	_container_host.add_child(_active_container)

	var items := [
		["Меч", "res://assets/tiny_dungeon/Tiles/tile_0104.png", UITheme.ACCENT_BLUE],
		["Зелье", "res://assets/tiny_dungeon/Tiles/tile_0115.png", UITheme.ACCENT_RED],
		["Сундук", "res://assets/tiny_dungeon/Tiles/tile_0089.png", UITheme.ACCENT_GOLD],
	]
	for it in items:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(90, 56)
		var f := SIZE_EXPAND_FILL if _expand_fill else SIZE_SHRINK_CENTER
		card.size_flags_horizontal = f
		card.size_flags_vertical = f
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_CARD, it[2], 8, 2, 8))
		_active_container.add_child(card)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 8)
		card.add_child(hb)

		var ic := TextureRect.new()
		ic.texture = load(it[1])
		ic.custom_minimum_size = Vector2(28, 28)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(ic)

		var lb := Label.new()
		lb.text = it[0]
		lb.add_theme_font_size_override("font_size", 13)
		hb.add_child(lb)
