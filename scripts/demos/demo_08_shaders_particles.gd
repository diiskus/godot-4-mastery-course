extends Control

const SHADER_CODE := """shader_type canvas_item;
uniform int mode = 0; // 0: None, 1: HitFlash, 2: Dissolve, 3: Outline, 4: UV Wave
uniform float amount : hint_range(0.0, 1.0) = 0.5;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = UV;
	if (mode == 4) {
		uv.x += sin(uv.y * 18.0 + TIME * 6.0) * 0.06 * amount;
	}
	vec4 tex = texture(TEXTURE, uv);
	if (mode == 1) {
		tex.rgb = mix(tex.rgb, vec3(1.0, 1.0, 1.0), amount);
	} else if (mode == 2) {
		float n = hash(floor(uv * 16.0));
		if (n < amount) {
			tex.a = 0.0;
		}
	} else if (mode == 3) {
		float a = tex.a;
		float px = TEXTURE_PIXEL_SIZE.x;
		float py = TEXTURE_PIXEL_SIZE.y;
		float nb = texture(TEXTURE, uv + vec2(px, 0.0)).a
			+ texture(TEXTURE, uv - vec2(px, 0.0)).a
			+ texture(TEXTURE, uv + vec2(0.0, py)).a
			+ texture(TEXTURE, uv - vec2(0.0, py)).a;
		if (a < 0.1 && nb > 0.1) {
			tex = vec4(0.22, 0.85, 0.98, amount);
		}
	}
	COLOR = tex;
}
"""

var _mat: ShaderMaterial
var _particles: GPUParticles2D

func _ready() -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	var modes := [["Нет", 0], ["Hit Flash", 1], ["Dissolve", 2], ["Outline", 3], ["UV Wave", 4]]
	for m in modes:
		var btn := Button.new()
		btn.text = m[0]
		UITheme.style_button(btn, UITheme.ACCENT_GOLD)
		var m_idx: int = m[1]
		btn.pressed.connect(func():
			CourseData.play_sfx("click")
			_mat.set_shader_parameter("mode", m_idx)
		)
		bar.add_child(btn)

	var param_bar := HBoxContainer.new()
	param_bar.add_theme_constant_override("separation", 12)
	vbox.add_child(param_bar)

	var lbl := Label.new()
	lbl.text = "uniform amount:"
	param_bar.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.02
	slider.value = 0.5
	slider.size_flags_horizontal = SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float): _mat.set_shader_parameter("amount", v))
	param_bar.add_child(slider)

	var p_btn := Button.new()
	p_btn.text = "GPUParticles2D: ВКЛ"
	UITheme.style_button(p_btn, UITheme.ACCENT_CYAN)
	p_btn.pressed.connect(func():
		CourseData.play_sfx("switch")
		_particles.emitting = not _particles.emitting
		p_btn.text = "GPUParticles2D: ВКЛ" if _particles.emitting else "GPUParticles2D: ВЫКЛ"
	)
	param_bar.add_child(p_btn)

	var center := CenterContainer.new()
	center.size_flags_vertical = SIZE_EXPAND_FILL
	vbox.add_child(center)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(200, 200)
	center.add_child(holder)

	var sh := Shader.new()
	sh.code = SHADER_CODE
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("mode", 3)
	_mat.set_shader_parameter("amount", 0.85)

	var spr := Sprite2D.new()
	spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0084.png")
	spr.scale = Vector2(10, 10)
	spr.position = Vector2(100, 100)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.material = _mat
	holder.add_child(spr)

	_particles = GPUParticles2D.new()
	_particles.position = Vector2(100, 100)
	_particles.amount = 36
	_particles.lifetime = 1.2
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 42.0
	pm.gravity = Vector3(0, -60, 0)
	pm.scale_min = 3.0
	pm.scale_max = 6.0
	pm.color = UITheme.ACCENT_CYAN
	_particles.process_material = pm
	holder.add_child(_particles)
