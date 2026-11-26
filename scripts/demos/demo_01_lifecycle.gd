extends Control

var _arena: Control
var _log: RichTextLabel
var _pause_btn: Button
var _count: int = 0

class DemoUnit extends Node2D:
	signal unit_removed(unit_name: String)
	var label_name: String = ""
	var phase: float = 0.0
	var is_always: bool = false
	var log_fn: Callable

	func _init(p_name: String, p_always: bool, p_log: Callable) -> void:
		label_name = p_name
		is_always = p_always
		log_fn = p_log
		process_mode = Node.PROCESS_MODE_ALWAYS if p_always else Node.PROCESS_MODE_PAUSABLE
		phase = randf() * TAU

	func _enter_tree() -> void:
		if log_fn.is_valid():
			log_fn.call("[color=#38bdf8]_enter_tree()[/color] → " + label_name)

	func _ready() -> void:
		if log_fn.is_valid():
			log_fn.call("[color=#34d399]_ready()[/color] → " + label_name + (" [ALWAYS]" if is_always else " [PAUSABLE]"))
		var spr := Sprite2D.new()
		spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0121.png" if is_always else "res://assets/tiny_dungeon/Tiles/tile_0096.png")
		spr.scale = Vector2(3, 3)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(spr)

		var lbl := Label.new()
		lbl.text = label_name + ("\n(Always)" if is_always else "\n(Pausable)")
		lbl.position = Vector2(-36, 26)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UITheme.ACCENT_PURPLE if is_always else Color.WHITE)
		add_child(lbl)

	func _process(delta: float) -> void:
		phase += delta * 2.5
		position.y += sin(phase) * 18.0 * delta
		rotation = sin(phase * 0.7) * 0.12

	func _exit_tree() -> void:
		if log_fn.is_valid():
			log_fn.call("[color=#f87171]_exit_tree()[/color] → " + label_name + " (queue_free)")

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	var b1 := Button.new()
	b1.text = "+ Рыцарь (Pausable)"
	UITheme.style_button(b1, UITheme.ACCENT_BLUE)
	b1.pressed.connect(func(): _spawn_unit(false))
	bar.add_child(b1)

	var b2 := Button.new()
	b2.text = "+ Призрак (Always)"
	UITheme.style_button(b2, UITheme.ACCENT_PURPLE)
	b2.pressed.connect(func(): _spawn_unit(true))
	bar.add_child(b2)

	_pause_btn = Button.new()
	_pause_btn.text = "Пауза дерева: ВЫКЛ"
	UITheme.style_button(_pause_btn, UITheme.ACCENT_GOLD)
	_pause_btn.pressed.connect(_toggle_pause)
	bar.add_child(_pause_btn)

	var b_clear := Button.new()
	b_clear.text = "Удалить старый"
	UITheme.style_button(b_clear, UITheme.ACCENT_RED)
	b_clear.pressed.connect(_remove_oldest)
	bar.add_child(b_clear)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.size_flags_stretch_ratio = 0.6
	vbox.add_child(_arena)

	var arena_bg := ColorRect.new()
	arena_bg.color = Color("#121826")
	arena_bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_arena.add_child(arena_bg)

	var log_panel := PanelContainer.new()
	log_panel.size_flags_vertical = SIZE_EXPAND_FILL
	log_panel.size_flags_stretch_ratio = 0.4
	log_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#0b0f19"), UITheme.BORDER_SUBTLE, 6, 1, 8))
	vbox.add_child(log_panel)

	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.add_theme_font_size_override("normal_font_size", 12)
	log_panel.add_child(_log)

	_spawn_unit(false)
	_spawn_unit(true)

func _spawn_unit(always: bool) -> void:
	CourseData.play_sfx("click")
	_count += 1
	var u := DemoUnit.new(("Ghost_" if always else "Knight_") + str(_count), always, _append_log)
	u.position = Vector2(randf_range(70, 560), randf_range(60, 260))
	u.unit_removed.connect(func(n: String): _append_log("[color=#fbbf24]signal unit_removed[/color](" + n + ")"))
	_arena.add_child(u)

func _remove_oldest() -> void:
	CourseData.play_sfx("tap")
	for c in _arena.get_children():
		if c is DemoUnit:
			c.unit_removed.emit(c.label_name)
			c.queue_free()
			return

func _toggle_pause() -> void:
	CourseData.play_sfx("switch")
	get_tree().paused = not get_tree().paused
	var p := get_tree().paused
	_pause_btn.text = "Пауза дерева: ВКЛ" if p else "Пауза дерева: ВЫКЛ"
	_append_log("[color=#fbbf24]get_tree().paused = " + str(p) + "[/color]")

func _append_log(msg: String) -> void:
	if is_instance_valid(_log):
		_log.append_text(msg + "\n")
