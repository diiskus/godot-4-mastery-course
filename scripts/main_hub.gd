extends Control

var _progress_bar: ProgressBar
var _progress_label: Label
var _xp_label: Label
var _tiers_grid: GridContainer
var _roadmap_modal: PanelContainer

func _ready() -> void:
	_build_ui()
	_refresh_stats()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UITheme.BG_DARK
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 24)
	root_margin.add_theme_constant_override("margin_right", 24)
	root_margin.add_theme_constant_override("margin_top", 18)
	root_margin.add_theme_constant_override("margin_bottom", 18)
	add_child(root_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 16)
	root_margin.add_child(root_vbox)

	# --- HEADER ---
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, UITheme.ACCENT_BLUE.darkened(0.25), 12, 2, 16))
	root_vbox.add_child(header_panel)

	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 16)
	header_panel.add_child(header_hbox)

	var logo_tex := TextureRect.new()
	logo_tex.texture = load("res://assets/tiny_dungeon/Tiles/tile_0096.png")
	logo_tex.custom_minimum_size = Vector2(48, 48)
	logo_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_hbox.add_child(logo_tex)

	var title_vbox := VBoxContainer.new()
	title_vbox.size_flags_horizontal = SIZE_EXPAND_FILL
	header_hbox.add_child(title_vbox)

	var title_lbl := Label.new()
	title_lbl.text = "GODOT 4 MASTERY — ИНТЕРАКТИВНЫЙ КУРС"
	title_lbl.add_theme_font_override("font", UITheme.get_title_font())
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_vbox.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "От Scene Tree, Векторов и Физики — до Шейдеров, 3D и Оптимизации (для тех, кто уже знает базу GDScript)"
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	title_vbox.add_child(sub_lbl)

	# Stats box
	var stats_vbox := VBoxContainer.new()
	stats_vbox.custom_minimum_size = Vector2(230, 0)
	stats_vbox.add_theme_constant_override("separation", 4)
	header_hbox.add_child(stats_vbox)

	var stats_top := HBoxContainer.new()
	stats_vbox.add_child(stats_top)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = SIZE_EXPAND_FILL
	_progress_label.add_theme_font_size_override("font_size", 13)
	_progress_label.add_theme_color_override("font_color", UITheme.TEXT_MAIN)
	stats_top.add_child(_progress_label)

	_xp_label = Label.new()
	_xp_label.add_theme_font_size_override("font_size", 13)
	_xp_label.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
	stats_top.add_child(_xp_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	_progress_bar.show_percentage = false
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = UITheme.BG_DARK
	pb_bg.set_corner_radius_all(6)
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = UITheme.ACCENT_GREEN
	pb_fill.set_corner_radius_all(6)
	_progress_bar.add_theme_stylebox_override("background", pb_bg)
	_progress_bar.add_theme_stylebox_override("fill", pb_fill)
	stats_vbox.add_child(_progress_bar)

	# Action buttons
	var roadmap_btn := Button.new()
	roadmap_btn.text = "Полный Roadmap"
	UITheme.style_button(roadmap_btn, UITheme.ACCENT_CYAN)
	roadmap_btn.pressed.connect(func():
		CourseData.play_sfx("click")
		_roadmap_modal.visible = true
	)
	header_hbox.add_child(roadmap_btn)

	var reset_btn := Button.new()
	reset_btn.text = "Сброс"
	UITheme.style_button(reset_btn, UITheme.ACCENT_RED)
	reset_btn.pressed.connect(func():
		if reset_btn.text == "Сброс":
			CourseData.play_sfx("click")
			reset_btn.text = "Точно сбросить?"
			get_tree().create_timer(3.0).timeout.connect(func():
				if is_instance_valid(reset_btn):
					reset_btn.text = "Сброс"
			)
			return
		CourseData.play_sfx("switch")
		CourseData.reset_progress()
		reset_btn.text = "Сброс"
		_rebuild_grid()
		_refresh_stats()
	)
	header_hbox.add_child(reset_btn)

	# --- SCROLLABLE TIER GRID ---
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)

	_tiers_grid = GridContainer.new()
	_tiers_grid.columns = 3
	_tiers_grid.size_flags_horizontal = SIZE_EXPAND_FILL
	_tiers_grid.add_theme_constant_override("h_separation", 14)
	_tiers_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_tiers_grid)

	_rebuild_grid()
	_build_roadmap_modal()

func _rebuild_grid() -> void:
	for child in _tiers_grid.get_children():
		child.queue_free()

	for tier_info in CourseData.tiers:
		var t_num: int = tier_info["tier"]
		var t_color := UITheme.get_tier_color(t_num)

		var card := PanelContainer.new()
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, t_color.darkened(0.45), 10, 2, 14))
		_tiers_grid.add_child(card)

		var card_vbox := VBoxContainer.new()
		card_vbox.add_theme_constant_override("separation", 8)
		card.add_child(card_vbox)

		var t_title := Label.new()
		t_title.text = tier_info["name"]
		t_title.add_theme_font_size_override("font_size", 16)
		t_title.add_theme_color_override("font_color", t_color)
		t_title.autowrap_mode = TextServer.AUTOWRAP_WORD
		card_vbox.add_child(t_title)

		var t_desc := Label.new()
		t_desc.text = tier_info["desc"]
		t_desc.add_theme_font_size_override("font_size", 13)
		t_desc.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		t_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		card_vbox.add_child(t_desc)

		var sep := HSeparator.new()
		card_vbox.add_child(sep)

		for mod in CourseData.modules:
			if int(mod["tier"]) != t_num:
				continue
			var mod_btn := _create_module_button(mod, t_color)
			card_vbox.add_child(mod_btn)

func _create_module_button(mod: Dictionary, accent: Color) -> Button:
	var done := CourseData.is_completed(mod["id"])
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 62)
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	UITheme.style_button(btn, UITheme.ACCENT_GREEN if done else accent)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hbox)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 8)
	hbox.add_child(margin)

	var icon := TextureRect.new()
	icon.texture = load(mod["icon"])
	icon.custom_minimum_size = Vector2(32, 32)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(icon)

	var txt_vbox := VBoxContainer.new()
	txt_vbox.size_flags_horizontal = SIZE_EXPAND_FILL
	txt_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	txt_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(txt_vbox)

	var m_title := Label.new()
	m_title.text = mod["title"]
	m_title.add_theme_font_size_override("font_size", 15)
	m_title.add_theme_color_override("font_color", Color.WHITE)
	m_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	m_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_vbox.add_child(m_title)

	var m_sub := Label.new()
	m_sub.text = mod["subtitle"]
	m_sub.add_theme_font_size_override("font_size", 12)
	m_sub.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	m_sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	m_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_vbox.add_child(m_sub)

	var badge_margin := MarginContainer.new()
	badge_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_margin.add_theme_constant_override("margin_right", 10)
	hbox.add_child(badge_margin)

	var badge := Label.new()
	badge.text = ("✓ " if done else "") + str(mod["xp"]) + " XP"
	badge.add_theme_font_size_override("font_size", 12)
	badge.add_theme_color_override("font_color", UITheme.ACCENT_GREEN if done else UITheme.ACCENT_GOLD)
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_margin.add_child(badge)

	var mod_id: String = mod["id"]
	btn.pressed.connect(func():
		CourseData.play_sfx("click")
		CourseData.current_module_id = mod_id
		get_tree().change_scene_to_file("res://scenes/lesson_view.tscn")
	)
	return btn

func _refresh_stats() -> void:
	var done := CourseData.get_completed_count()
	var total := CourseData.modules.size()
	_progress_label.text = "Пройдено: %d / %d" % [done, total]
	_xp_label.text = "%d / %d XP" % [CourseData.get_total_xp(), CourseData.get_max_xp()]
	_progress_bar.max_value = total
	_progress_bar.value = done

func _build_roadmap_modal() -> void:
	_roadmap_modal = PanelContainer.new()
	_roadmap_modal.visible = false
	_roadmap_modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_roadmap_modal.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.05, 0.07, 0.12, 0.94), UITheme.ACCENT_CYAN, 0, 0, 48))
	add_child(_roadmap_modal)

	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, UITheme.ACCENT_CYAN, 12, 2, 20))
	_roadmap_modal.add_child(box)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	box.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)

	var lbl := Label.new()
	lbl.text = "ПОЛНЫЙ ROADMAP GODOT 4 РАЗРАБОТЧИКА"
	lbl.size_flags_horizontal = SIZE_EXPAND_FILL
	lbl.add_theme_font_override("font", UITheme.get_title_font())
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", UITheme.ACCENT_CYAN)
	top.add_child(lbl)

	var close_btn := Button.new()
	close_btn.text = "✕ Закрыть"
	UITheme.style_button(close_btn, UITheme.ACCENT_RED)
	close_btn.pressed.connect(func():
		CourseData.play_sfx("click")
		_roadmap_modal.visible = false
	)
	top.add_child(close_btn)

	var rtl := RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.size_flags_vertical = SIZE_EXPAND_FILL
	rtl.add_theme_font_size_override("normal_font_size", 14)
	rtl.text = """[b][color=#fbbf24]Рекомендуемый порядок прохождения:[/color][/b]
[b]Этап A (Фундамент):[/b] Tier 1 (Scene Tree, Сигналы, Векторы) → Tier 2 (2D, TileMapLayer, Camera2D) → Tier 4 (Физика, Слои/Маски) → Tier 3 (UI Control).
[b]Этап B (Уверенный 2D Indie):[/b] Tier 5 (Juice, Tween, Аудио) → Tier 6 (FSM, Композиция, Resources) → Tier 9 (Профилирование и Экспорт).
[b]Этап C (Специализация и 3D):[/b] Tier 7 (GDShader, Частицы) → Tier 8 (3D, PBR, Свет) → Tier 6+ (Мультиплеер RPC, Procgen) → Tier 9+ (MultiMesh, Потоки).

[b][color=#38bdf8]Что ещё важно знать сверх интерактивных уроков курса:[/color][/b]
• [b]Навигация:[/b] [code]NavigationRegion2D/3D[/code] + [code]NavigationAgent2D/3D[/code], [code]AStarGrid2D[/code] для пошаговых/тактических игр.
• [b]Анимации:[/b] [code]AnimationPlayer[/code] (вызов методов прямо из таймлайна) + [code]AnimationTree[/code] ([code]StateMachine[/code] и [code]BlendSpace2D[/code]).
• [b]Локализация (i18n):[/b] функция [code]tr("KEY")[/code], CSV-таблицы или [code].po[/code] файлы.
• [b]Сетевая игра:[/b] [code]ENetMultiplayerPeer[/code], [code]@rpc[/code], [code]MultiplayerSpawner[/code] и [code]MultiplayerSynchronizer[/code].
• [b]Инструменты редактора:[/b] [code]@tool[/code] скрипты для гизмо и предпросмотра прямо в редакторе, а также [code]EditorPlugin[/code]."""
	vbox.add_child(rtl)
