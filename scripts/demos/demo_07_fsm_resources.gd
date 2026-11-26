extends Control

class WeaponRes extends Resource:
	var title: String
	var damage: int
	var speed: float
	var range_px: float
	var icon_path: String
	func _init(t: String, d: int, s: float, r: float, p: String) -> void:
		title = t; damage = d; speed = s; range_px = r; icon_path = p

enum State { IDLE, PATROL, CHASE, ATTACK }

var _state: State = State.IDLE
var _weapons: Array[WeaponRes] = []
var _cur_weapon: WeaponRes
var _state_lbl: Label
var _weapon_lbl: Label
var _hero: Sprite2D
var _weapon_spr: Sprite2D
var _target_spr: Sprite2D
var _arena: Control
var _timer: float = 0.0
var _patrol_dir: float = 1.0

func _ready() -> void:
	_weapons = [
		WeaponRes.new("Короткий меч", 15, 190.0, 48.0, "res://assets/tiny_dungeon/Tiles/tile_0103.png"),
		WeaponRes.new("Боевой топор", 38, 120.0, 60.0, "res://assets/tiny_dungeon/Tiles/tile_0118.png"),
		WeaponRes.new("Посох мага", 24, 155.0, 150.0, "res://assets/tiny_dungeon/Tiles/tile_0127.png"),
	]
	_cur_weapon = _weapons[0]

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	vbox.add_child(bar)

	for i in _weapons.size():
		var w := _weapons[i]
		var btn := Button.new()
		btn.text = w.title
		UITheme.style_button(btn, UITheme.ACCENT_PURPLE)
		var idx := i
		btn.pressed.connect(func():
			CourseData.play_sfx("switch")
			_equip_weapon(_weapons[idx])
		)
		bar.add_child(btn)

	var state_bar := HBoxContainer.new()
	state_bar.add_theme_constant_override("separation", 12)
	vbox.add_child(state_bar)

	_state_lbl = Label.new()
	_state_lbl.add_theme_font_size_override("font_size", 14)
	_state_lbl.add_theme_color_override("font_color", UITheme.ACCENT_GOLD)
	state_bar.add_child(_state_lbl)

	_weapon_lbl = Label.new()
	_weapon_lbl.add_theme_font_size_override("font_size", 13)
	_weapon_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	state_bar.add_child(_weapon_lbl)

	_arena = Control.new()
	_arena.size_flags_vertical = SIZE_EXPAND_FILL
	_arena.draw.connect(_on_draw)
	vbox.add_child(_arena)

	_hero = Sprite2D.new()
	_hero.texture = load("res://assets/tiny_dungeon/Tiles/tile_0097.png")
	_hero.scale = Vector2(3.5, 3.5)
	_hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero.position = Vector2(180, 200)
	_arena.add_child(_hero)

	_weapon_spr = Sprite2D.new()
	_weapon_spr.scale = Vector2(2.5, 2.5)
	_weapon_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_weapon_spr.position = Vector2(12, 0)
	_hero.add_child(_weapon_spr)

	_target_spr = Sprite2D.new()
	_target_spr.texture = load("res://assets/tiny_dungeon/Tiles/tile_0110.png")
	_target_spr.scale = Vector2(3.5, 3.5)
	_target_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_target_spr.position = Vector2(460, 200)
	_arena.add_child(_target_spr)

	_equip_weapon(_cur_weapon)
	_change_state(State.PATROL)

func _equip_weapon(w: WeaponRes) -> void:
	_cur_weapon = w
	_weapon_spr.texture = load(w.icon_path)
	_weapon_lbl.text = "Resource → Урон: %d | Скор: %.0f | Дальность: %.0f" % [w.damage, w.speed, w.range_px]

func _change_state(s: State) -> void:
	_state = s
	_timer = 0.0
	_state_lbl.text = "FSM State: " + State.keys()[_state]

func _process(delta: float) -> void:
	_timer += delta
	var mouse_pos := _arena.get_local_mouse_position()
	if _arena.size.x > 100.0 and _arena.size.y > 100.0:
		mouse_pos = mouse_pos.clamp(Vector2(40, 40), _arena.size - Vector2(40, 40))
	_target_spr.position = mouse_pos
	var dist := _hero.position.distance_to(_target_spr.position)

	match _state:
		State.IDLE:
			if dist < 240.0:
				_change_state(State.CHASE)
			elif _timer > 1.2:
				_change_state(State.PATROL)
		State.PATROL:
			_hero.position.x += _patrol_dir * 70.0 * delta
			if _hero.position.x > 460 or _hero.position.x < 100:
				_patrol_dir *= -1.0
			if dist < 220.0:
				_change_state(State.CHASE)
		State.CHASE:
			_hero.position = _hero.position.move_toward(_target_spr.position, _cur_weapon.speed * delta)
			if dist <= _cur_weapon.range_px:
				_change_state(State.ATTACK)
			elif dist > 280.0:
				_change_state(State.IDLE)
		State.ATTACK:
			_weapon_spr.rotation = sin(_timer * 18.0) * 0.7
			if dist > _cur_weapon.range_px + 15.0:
				_weapon_spr.rotation = 0.0
				_change_state(State.CHASE)
	_arena.queue_redraw()

func _on_draw() -> void:
	_arena.draw_arc(_hero.position, _cur_weapon.range_px, 0, TAU, 36, Color(0.98, 0.75, 0.14, 0.35), 2.0)
	_arena.draw_arc(_hero.position, 220.0, 0, TAU, 48, Color(0.22, 0.74, 0.97, 0.18), 1.5)
