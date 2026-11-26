extends Control

var _mat: StandardMaterial3D
var _light: DirectionalLight3D
var _env: Environment
var _mesh: MeshInstance3D
var _auto_rotate: bool = true

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	vbox.add_child(bar)

	var m_lbl := Label.new()
	m_lbl.text = "Metallic:"
	bar.add_child(m_lbl)

	var m_slider := HSlider.new()
	m_slider.min_value = 0.0
	m_slider.max_value = 1.0
	m_slider.step = 0.05
	m_slider.value = 0.8
	m_slider.custom_minimum_size = Vector2(90, 0)
	m_slider.value_changed.connect(func(v: float): _mat.metallic = v)
	bar.add_child(m_slider)

	var r_lbl := Label.new()
	r_lbl.text = "Roughness:"
	bar.add_child(r_lbl)

	var r_slider := HSlider.new()
	r_slider.min_value = 0.05
	r_slider.max_value = 1.0
	r_slider.step = 0.05
	r_slider.value = 0.25
	r_slider.custom_minimum_size = Vector2(90, 0)
	r_slider.value_changed.connect(func(v: float): _mat.roughness = v)
	bar.add_child(r_slider)

	var sh_btn := Button.new()
	sh_btn.text = "Тени: ВКЛ"
	UITheme.style_button(sh_btn, UITheme.ACCENT_CYAN)
	sh_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_light.shadow_enabled = not _light.shadow_enabled
		sh_btn.text = "Тени: ВКЛ" if _light.shadow_enabled else "Тени: ВЫКЛ"
	)
	bar.add_child(sh_btn)

	var glow_btn := Button.new()
	glow_btn.text = "Glow: ВКЛ"
	UITheme.style_button(glow_btn, UITheme.ACCENT_GOLD)
	glow_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_env.glow_enabled = not _env.glow_enabled
		glow_btn.text = "Glow: ВКЛ" if _env.glow_enabled else "Glow: ВЫКЛ"
	)
	bar.add_child(glow_btn)

	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.size_flags_vertical = SIZE_EXPAND_FILL
	vbox.add_child(svc)

	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(sv)

	var world := Node3D.new()
	sv.add_child(world)

	var we := WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	_env.sky = sky
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.glow_enabled = true
	_env.glow_intensity = 1.1
	we.environment = _env
	world.add_child(we)

	_light = DirectionalLight3D.new()
	_light.rotation_degrees = Vector3(-48, 35, 0)
	_light.shadow_enabled = true
	world.add_child(_light)

	var cam := Camera3D.new()
	world.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.8, 4.2), Vector3(0, 0.5, 0))

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(10, 10)
	floor_mesh.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("#1e293b")
	floor_mat.roughness = 0.85
	floor_mesh.material_override = floor_mat
	world.add_child(floor_mesh)

	_mesh = MeshInstance3D.new()
	_mesh.mesh = TorusMesh.new()
	_mesh.position = Vector3(0, 0.9, 0)
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color("#38bdf8")
	_mat.metallic = 0.8
	_mat.roughness = 0.25
	_mat.emission_enabled = true
	_mat.emission = Color("#0284c7")
	_mat.emission_energy_multiplier = 0.8
	_mesh.material_override = _mat
	world.add_child(_mesh)

func _process(delta: float) -> void:
	if _auto_rotate and is_instance_valid(_mesh):
		_mesh.rotate_y(delta * 1.1)
		_mesh.rotate_x(delta * 0.45)
