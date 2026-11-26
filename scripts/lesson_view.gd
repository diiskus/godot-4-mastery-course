extends Control

var _mod: Dictionary
var _mod_idx: int = 0

var _complete_btn: Button
var _quiz_feedback: Label
var _quiz_buttons: Array[Button] = []
var _code_edit: CodeEdit
var _code_feedback: Label

func _ready() -> void:
	_mod = CourseData.get_module(CourseData.current_module_id)
	_mod_idx = CourseData.get_module_index(CourseData.current_module_id)
	_build_ui()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)

func _exit_tree() -> void:
	# Ensure tree is unpaused when leaving lesson
	if get_tree():
		get_tree().paused = false

func _build_ui() -> void:
	var tier_color := UITheme.get_tier_color(int(_mod["tier"]))

	var bg := ColorRect.new()
	bg.color = UITheme.BG_DARK
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(root_vbox)

	# --- TOP BAR ---
	var top_panel := PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, tier_color.darkened(0.35), 10, 2, 10))
	root_vbox.add_child(top_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 12)
	top_panel.add_child(top_hbox)

	var back_btn := Button.new()
	back_btn.text = "← Roadmap"
	UITheme.style_button(back_btn, UITheme.TEXT_MUTED)
	back_btn.pressed.connect(func():
		CourseData.play_sfx("click")
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_hub.tscn")
	)
	top_hbox.add_child(back_btn)

	var tier_lbl := Label.new()
	tier_lbl.text = "TIER %d" % int(_mod["tier"])
	tier_lbl.add_theme_font_size_override("font_size", 12)
	tier_lbl.add_theme_color_override("font_color", tier_color)
	top_hbox.add_child(tier_lbl)

	var title_lbl := Label.new()
	title_lbl.text = _mod["title"]
	title_lbl.size_flags_horizontal = SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	top_hbox.add_child(title_lbl)

	var prev_btn := Button.new()
	prev_btn.text = "◀ Пред."
	prev_btn.disabled = (_mod_idx == 0)
	UITheme.style_button(prev_btn, UITheme.ACCENT_BLUE)
	prev_btn.pressed.connect(func():
		_go_to_index(_mod_idx - 1)
	)
	top_hbox.add_child(prev_btn)

	var next_btn := Button.new()
	next_btn.text = "След. ▶"
	next_btn.disabled = (_mod_idx >= CourseData.modules.size() - 1)
	UITheme.style_button(next_btn, UITheme.ACCENT_BLUE)
	next_btn.pressed.connect(func():
		_go_to_index(_mod_idx + 1)
	)
	top_hbox.add_child(next_btn)

	_complete_btn = Button.new()
	_complete_btn.pressed.connect(_toggle_complete)
	top_hbox.add_child(_complete_btn)
	_refresh_complete_btn()

	# --- SPLIT CONTENT ---
	var split := HBoxContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	root_vbox.add_child(split)

	# LEFT PANE: Theory + Quiz
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 0.44
	left_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, UITheme.BORDER_SUBTLE, 10, 2, 14))
	split.add_child(left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(left_scroll)

	var left_vbox := VBoxContainer.new()
	left_vbox.size_flags_horizontal = SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 14)
	left_scroll.add_child(left_vbox)

	var theory_rtl := RichTextLabel.new()
	theory_rtl.bbcode_enabled = true
	theory_rtl.fit_content = true
	theory_rtl.selection_enabled = true
	theory_rtl.add_theme_font_size_override("normal_font_size", 16)
	theory_rtl.add_theme_font_size_override("bold_font_size", 17)
	theory_rtl.add_theme_font_size_override("mono_font_size", 15)
	theory_rtl.add_theme_constant_override("line_separation", 5)
	theory_rtl.add_theme_color_override("default_color", UITheme.TEXT_MAIN)
	var formatted_theory: String = _mod["theory"]
	formatted_theory = formatted_theory.replace("[code]", "[color=#7dd3fc][code]").replace("[/code]", "[/code][/color]")
	theory_rtl.text = formatted_theory
	left_vbox.add_child(theory_rtl)

	# Quiz Box
	var quiz: Dictionary = _mod["quiz"]
	var quiz_panel := PanelContainer.new()
	quiz_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_CARD, tier_color.darkened(0.3), 10, 2, 12))
	left_vbox.add_child(quiz_panel)

	var quiz_vbox := VBoxContainer.new()
	quiz_vbox.add_theme_constant_override("separation", 8)
	quiz_panel.add_child(quiz_vbox)

	var q_header := Label.new()
	q_header.text = "Мини-проверка знаний"
	q_header.add_theme_font_size_override("font_size", 16)
	q_header.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
	quiz_vbox.add_child(q_header)

	var q_text := Label.new()
	q_text.text = quiz["question"]
	q_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	q_text.add_theme_font_size_override("font_size", 15)
	q_text.add_theme_color_override("font_color", Color.WHITE)
	quiz_vbox.add_child(q_text)

	var options: Array = quiz["options"]
	_quiz_buttons.clear()
	for i in options.size():
		var opt_btn := Button.new()
		opt_btn.text = str(options[i])
		opt_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		opt_btn.autowrap_mode = TextServer.AUTOWRAP_WORD
		opt_btn.add_theme_font_size_override("font_size", 14)
		UITheme.style_button(opt_btn, UITheme.BORDER_SUBTLE)
		var idx := i
		opt_btn.pressed.connect(func(): _on_quiz_answer(idx))
		quiz_vbox.add_child(opt_btn)
		_quiz_buttons.append(opt_btn)

	_quiz_feedback = Label.new()
	_quiz_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD
	_quiz_feedback.visible = false
	_quiz_feedback.add_theme_font_size_override("font_size", 14)
	quiz_vbox.add_child(_quiz_feedback)

	# RIGHT PANE: Interactive Sandbox
	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = SIZE_EXPAND_FILL
	right_vbox.size_flags_stretch_ratio = 0.56
	right_vbox.add_theme_constant_override("separation", 8)
	split.add_child(right_vbox)

	var hint_panel := PanelContainer.new()
	hint_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_CARD, tier_color.darkened(0.35), 8, 1, 10))
	right_vbox.add_child(hint_panel)

	var hint_lbl := Label.new()
	hint_lbl.text = "Интерактивная песочница: " + _mod["demo_hint"]
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	hint_lbl.add_theme_font_size_override("font_size", 14)
	hint_lbl.add_theme_color_override("font_color", Color("#7dd3fc"))
	hint_panel.add_child(hint_lbl)

	var demo_frame := PanelContainer.new()
	demo_frame.size_flags_vertical = SIZE_EXPAND_FILL
	demo_frame.size_flags_stretch_ratio = 0.62
	demo_frame.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#0c1019"), tier_color.darkened(0.4), 10, 2, 2))
	right_vbox.add_child(demo_frame)

	var sv_container := SubViewportContainer.new()
	sv_container.stretch = true
	sv_container.size_flags_horizontal = SIZE_EXPAND_FILL
	sv_container.size_flags_vertical = SIZE_EXPAND_FILL
	demo_frame.add_child(sv_container)

	var sv := SubViewport.new()
	sv.handle_input_locally = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv_container.add_child(sv)

	var demo_path: String = _mod["demo_scene"]
	if ResourceLoader.exists(demo_path):
		var packed := load(demo_path) as PackedScene
		if packed:
			var demo_inst := packed.instantiate()
			sv.add_child(demo_inst)

	# --- LIVE CODE CHALLENGE ---
	var cc: Dictionary = _mod.get("code_challenge", {})
	if not cc.is_empty():
		var code_panel := PanelContainer.new()
		code_panel.size_flags_vertical = SIZE_EXPAND_FILL
		code_panel.size_flags_stretch_ratio = 0.38
		code_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BG_PANEL, UITheme.ACCENT_GREEN.darkened(0.35), 10, 2, 10))
		right_vbox.add_child(code_panel)

		var cc_vbox := VBoxContainer.new()
		cc_vbox.add_theme_constant_override("separation", 6)
		code_panel.add_child(cc_vbox)

		var cc_top := HBoxContainer.new()
		cc_top.add_theme_constant_override("separation", 8)
		cc_vbox.add_child(cc_top)

		var cc_lbl := Label.new()
		cc_lbl.text = "Код руками: " + str(cc["prompt"])
		cc_lbl.size_flags_horizontal = SIZE_EXPAND_FILL
		cc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		cc_lbl.add_theme_font_size_override("font_size", 13)
		cc_lbl.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
		cc_top.add_child(cc_lbl)

		var hint_btn := Button.new()
		hint_btn.text = "Подсказка"
		UITheme.style_button(hint_btn, UITheme.ACCENT_CYAN)
		hint_btn.pressed.connect(func():
			CourseData.play_sfx("click")
			_code_feedback.visible = true
			_code_feedback.text = "Подсказка: " + str(cc["hint"])
			_code_feedback.add_theme_color_override("font_color", UITheme.ACCENT_CYAN)
		)
		cc_top.add_child(hint_btn)

		var reset_code_btn := Button.new()
		reset_code_btn.text = "↺"
		UITheme.style_button(reset_code_btn, UITheme.TEXT_MUTED)
		reset_code_btn.pressed.connect(func():
			CourseData.play_sfx("switch")
			_code_edit.text = str(cc["starter"])
			_code_feedback.visible = false
		)
		cc_top.add_child(reset_code_btn)

		var run_btn := Button.new()
		run_btn.text = "▶ Проверить код"
		UITheme.style_button(run_btn, UITheme.ACCENT_GREEN)
		run_btn.pressed.connect(_on_run_code)
		cc_top.add_child(run_btn)

		_code_edit = CodeEdit.new()
		_code_edit.size_flags_vertical = SIZE_EXPAND_FILL
		_code_edit.text = str(cc["starter"])
		_code_edit.gutters_draw_line_numbers = true
		_code_edit.auto_brace_completion_enabled = true
		_code_edit.add_theme_font_size_override("font_size", 14)
		_code_edit.add_theme_color_override("background_color", Color("#0a0f1a"))
		_code_edit.add_theme_color_override("font_color", Color("#f8fafc"))
		_code_edit.syntax_highlighter = _make_gd_highlighter()
		cc_vbox.add_child(_code_edit)

		_code_feedback = Label.new()
		_code_feedback.visible = false
		_code_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD
		_code_feedback.add_theme_font_size_override("font_size", 13)
		cc_vbox.add_child(_code_feedback)

func _on_run_code() -> void:
	var res := CourseData.run_code_challenge(_mod["id"], _code_edit.text)
	_code_feedback.visible = true
	_code_feedback.text = str(res["msg"])
	if res["ok"]:
		CourseData.play_sfx("success")
		_code_feedback.add_theme_color_override("font_color", UITheme.ACCENT_GREEN)
		CourseData.set_completed(_mod["id"], true)
		_refresh_complete_btn()
	else:
		CourseData.play_sfx("tap")
		_code_feedback.add_theme_color_override("font_color", UITheme.ACCENT_RED)

func _make_gd_highlighter() -> CodeHighlighter:
	var hl := CodeHighlighter.new()
	hl.number_color = Color("#fbbf24")
	hl.symbol_color = Color("#94a3b8")
	hl.function_color = Color("#60a5fa")
	hl.member_variable_color = Color("#7dd3fc")
	for kw in ["func", "var", "const", "return", "if", "elif", "else", "for", "while", "in", "true", "false", "and", "or", "not", "pass", "match"]:
		hl.add_keyword_color(kw, Color("#f472b6"))
	for tp in ["int", "float", "bool", "String", "Array", "Vector2", "Vector3", "Basis", "Node", "Control", "ShaderMaterial", "MultiMesh"]:
		hl.add_keyword_color(tp, Color("#34d399"))
	hl.add_color_region("#", "", Color("#64748b"), true)
	hl.add_color_region("\"", "\"", Color("#a3e635"), false)
	return hl

func _on_quiz_answer(idx: int) -> void:
	var quiz: Dictionary = _mod["quiz"]
	var correct: int = int(quiz["correct"])
	_quiz_feedback.visible = true
	if idx == correct:
		CourseData.play_sfx("success")
		UITheme.style_button(_quiz_buttons[idx], UITheme.ACCENT_GREEN)
		_quiz_feedback.text = "✓ " + str(quiz["explanation"])
		_quiz_feedback.add_theme_color_override("font_color", UITheme.ACCENT_GREEN)
		CourseData.set_completed(_mod["id"], true)
		_refresh_complete_btn()
	else:
		CourseData.play_sfx("tap")
		UITheme.style_button(_quiz_buttons[idx], UITheme.ACCENT_RED)
		_quiz_feedback.text = "✕ Не совсем так. Попробуй другой вариант!"
		_quiz_feedback.add_theme_color_override("font_color", UITheme.ACCENT_RED)

func _toggle_complete() -> void:
	var now_done := not CourseData.is_completed(_mod["id"])
	CourseData.set_completed(_mod["id"], now_done)
	CourseData.play_sfx("success" if now_done else "switch")
	_refresh_complete_btn()

func _refresh_complete_btn() -> void:
	var done := CourseData.is_completed(_mod["id"])
	_complete_btn.text = "✓ Пройдено" if done else "Отметить пройденным"
	UITheme.style_button(_complete_btn, UITheme.ACCENT_GREEN if done else UITheme.ACCENT_GOLD)

func _go_to_index(idx: int) -> void:
	CourseData.play_sfx("click")
	get_tree().paused = false
	CourseData.current_module_id = CourseData.modules[idx]["id"]
	get_tree().change_scene_to_file("res://scenes/lesson_view.tscn")
