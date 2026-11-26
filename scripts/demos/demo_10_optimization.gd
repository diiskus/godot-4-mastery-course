extends Control

var _arena: Control
var _stats_lbl: Label
var _node_holder: Node2D
var _multimesh_inst: MultiMeshInstance2D
var _use_multimesh: bool = false
var _count: int = 300
var _positions: PackedVector2Array = []
var _vels: PackedVector2Array = []
var _tex: Texture2D

func _ready() -> void:
	_tex = load("res://assets/tiny_dungeon/Tiles/tile_0120.png")

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	var mode_btn := Button.new()
	mode_btn.text = "Режим: Sprite2D Узлы"
	UITheme.style_button(mode_btn, UITheme.ACCENT_RED)
	mode_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_use_multimesh = not _use_multimesh
		mode_btn.text = "Режим: MultiMeshInstance2D" if _use_multimesh else "Режим: Sprite2D Узлы"
		UITheme.style_button(mode_btn, UITheme.ACCENT_GREEN if _use_multimesh else UITheme.ACCENT_RED)
		_rebuild_swarm()
	)
	bar.add_child(mode_btn)

	for c in [300, 1200, 2500]:
		var btn := Button.new()
		btn.text = str(c) + " шт."
		UITheme.style_button(btn, UITheme.ACCENT_CYAN)
		var cnt: int = c
		btn.pressed.connect(func():
			CourseData.play_sfx("click")
			_count = cnt
			_rebuild_swarm()
		)
		bar.add_child(btn)

	_stats_lbl = Label.new()
	_stats_lbl.add_theme_font_size_override("font_size", 13)
	_stats_lbl.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
	vbox.add_child(_stats_lbl)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.clip_contents = true
	vbox.add_child(_arena)

	_node_holder = Node2D.new()
	_arena.add_child(_node_holder)

	_multimesh_inst = MultiMeshInstance2D.new()
	_multimesh_inst.texture = _tex
	_multimesh_inst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var qm := QuadMesh.new()
	qm.size = Vector2(24, 24)
	var mm := MultiMesh.new()
	mm.mesh = qm
	mm.transform_format = MultiMesh.TRANSFORM_2D
	_multimesh_inst.multimesh = mm
	_arena.add_child(_multimesh_inst)

	_rebuild_swarm()

func _rebuild_swarm() -> void:
	for c in _node_holder.get_children():
		_node_holder.remove_child(c)
		c.queue_free()

	_positions.resize(_count)
	_vels.resize(_count)
	for i in _count:
		_positions[i] = Vector2(randf_range(20, 620), randf_range(20, 380))
		_vels[i] = Vector2(randf_range(-90, 90), randf_range(-90, 90))

	if _use_multimesh:
		_multimesh_inst.visible = true
		_multimesh_inst.multimesh.instance_count = _count
	else:
		_multimesh_inst.visible = false
		_multimesh_inst.multimesh.instance_count = 0
		for i in _count:
			var s := Sprite2D.new()
			s.texture = _tex
			s.scale = Vector2(1.5, 1.5)
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			s.position = _positions[i]
			_node_holder.add_child(s)

func _process(delta: float) -> void:
	var w := maxf(_arena.size.x, 400.0)
	var h := maxf(_arena.size.y, 300.0)
	var nodes := _node_holder.get_children()

	for i in _count:
		var p := _positions[i] + _vels[i] * delta
		if p.x < 12 or p.x > w - 12:
			_vels[i].x *= -1
			p.x = clampf(p.x, 12, w - 12)
		if p.y < 12 or p.y > h - 12:
			_vels[i].y *= -1
			p.y = clampf(p.y, 12, h - 12)
		_positions[i] = p

		if _use_multimesh:
			_multimesh_inst.multimesh.set_instance_transform_2d(i, Transform2D(0.0, p))
		elif i < nodes.size():
			nodes[i].position = p

	var fps := Engine.get_frames_per_second()
	var total_nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_stats_lbl.text = "FPS: %d  |  Узлов в дереве: %d  |  Draw Calls: %d" % [fps, total_nodes, draw_calls]
