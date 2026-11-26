extends Node

const SAVE_PATH := "user://course_progress.json"

var completed_modules: Dictionary = {}
var current_module_id: String = "01_lifecycle"
var _sfx_player: AudioStreamPlayer

var tiers: Array[Dictionary] = [
	{"tier": 1, "name": "Tier 1: Ядро движка и Scene Tree", "desc": "Жизненный цикл, сигналы, пауза, векторная математика и delta"},
	{"tier": 2, "name": "Tier 2: 2D Системы и Миры", "desc": "Pixel Art, TileMapLayer, YSort и продвинутая Camera2D"},
	{"tier": 3, "name": "Tier 3: UI и Интерфейсы (Control)", "desc": "Контейнеры, Anchors, SizeFlags и 9-Slice панели"},
	{"tier": 4, "name": "Tier 4: Физика и Коллизии", "desc": "CharacterBody2D, Слои/Маски, Hitbox/Hurtbox и RayCast2D"},
	{"tier": 5, "name": "Tier 5: Game Feel («Сок») и Аудио", "desc": "Tween, Hitstop, Screen Shake, частицы и AudioServer"},
	{"tier": 6, "name": "Tier 6: Архитектура и Паттерны", "desc": "Finite State Machine, Композиция и Custom Resources"},
	{"tier": 7, "name": "Tier 7: Шейдеры (GDShader) и VFX", "desc": "canvas_item шейдеры, uniforms, Dissolve, Outline и GPUParticles2D"},
	{"tier": 8, "name": "Tier 8: 3D Пространство и Свет", "desc": "Transform3D, Camera3D, PBR-материалы и WorldEnvironment"},
	{"tier": 9, "name": "Tier 9: Оптимизация и Экспорт", "desc": "MultiMeshInstance2D, Monitors, WorkerThreadPool и релиз"},
]

var modules: Array[Dictionary] = []

func _ready() -> void:
	_setup_centered_sfx_bus()
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	add_child(_sfx_player)
	_build_modules()
	load_progress()

func _setup_centered_sfx_bus() -> void:
	if AudioServer.get_bus_index("SFX") == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "SFX")
		AudioServer.set_bus_send(idx, "Master")
		# Collapse stereo Kenney UI sounds to true centered mono (L == R)
		var mono_fx := AudioEffectStereoEnhance.new()
		mono_fx.pan_pullout = 0.0
		AudioServer.add_bus_effect(idx, mono_fx)

func play_sfx(kind: String = "click") -> void:
	var path := "res://assets/ui_pack/Sounds/click-a.ogg"
	match kind:
		"switch": path = "res://assets/ui_pack/Sounds/switch-a.ogg"
		"tap": path = "res://assets/ui_pack/Sounds/tap-a.ogg"
		"success": path = "res://assets/ui_pack/Sounds/click-b.ogg"
	if ResourceLoader.exists(path):
		_sfx_player.stream = load(path)
		_sfx_player.pitch_scale = randf_range(0.95, 1.05)
		_sfx_player.volume_db = -8.0
		_sfx_player.play()

func is_completed(mod_id: String) -> bool:
	return completed_modules.get(mod_id, false)

func set_completed(mod_id: String, value: bool = true) -> void:
	if value:
		completed_modules[mod_id] = true
	else:
		completed_modules.erase(mod_id)
	save_progress()

func get_total_xp() -> int:
	var total := 0
	for m in modules:
		if is_completed(m["id"]):
			total += int(m["xp"])
	return total

func get_max_xp() -> int:
	var total := 0
	for m in modules:
		total += int(m["xp"])
	return total

func get_completed_count() -> int:
	var c := 0
	for m in modules:
		if is_completed(m["id"]):
			c += 1
	return c

func get_module(mod_id: String) -> Dictionary:
	for m in modules:
		if m["id"] == mod_id:
			return m
	return modules[0]

func get_module_index(mod_id: String) -> int:
	for i in modules.size():
		if modules[i]["id"] == mod_id:
			return i
	return 0

func save_progress() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(completed_modules))

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			completed_modules = parsed

func reset_progress() -> void:
	completed_modules.clear()
	save_progress()

func run_code_challenge(mod_id: String, user_source: String) -> Dictionary:
	var script := GDScript.new()
	script.source_code = "extends RefCounted\n\n" + user_source
	var err := script.reload()
	if err != OK:
		return {"ok": false, "msg": "Ошибка компиляции GDScript (код %d). Проверь синтаксис и отступы." % err}
	var inst: Variant = script.new()
	if inst == null:
		return {"ok": false, "msg": "Не удалось создать экземпляр скрипта."}

	match mod_id:
		"01_lifecycle":
			if not inst.has_method("count_active_units"):
				return {"ok": false, "msg": "Не найдена функция count_active_units(nodes: Array) -> int"}
			var n1 := Node.new(); n1.process_mode = Node.PROCESS_MODE_PAUSABLE
			var n2 := Node.new(); n2.process_mode = Node.PROCESS_MODE_DISABLED
			var n3 := Node.new(); n3.process_mode = Node.PROCESS_MODE_ALWAYS
			var res: Variant = inst.count_active_units([n1, n2, n3])
			n1.free(); n2.free(); n3.free()
			if res is int and res == 2:
				return {"ok": true, "msg": "✓ Отлично! Активных узлов: 2 (DISABLED отфильтрован)."}
			return {"ok": false, "msg": "Ожидалось 2 активных узла из 3 (один DISABLED), получено: %s" % str(res)}

		"02_vectors":
			if not inst.has_method("is_in_fov"):
				return {"ok": false, "msg": "Не найдена функция is_in_fov(forward: Vector2, from_pos: Vector2, target_pos: Vector2) -> bool"}
			var t1: Variant = inst.is_in_fov(Vector2.RIGHT, Vector2.ZERO, Vector2(100, 10))
			var t2: Variant = inst.is_in_fov(Vector2.RIGHT, Vector2.ZERO, Vector2(-100, 0))
			var t3: Variant = inst.is_in_fov(Vector2.RIGHT, Vector2.ZERO, Vector2(0, 100))
			if t1 is bool and t2 is bool and t3 is bool and t1 and not t2 and not t3:
				return {"ok": true, "msg": "✓ Верно! Конус зрения через normalized().dot() работает идеально."}
			return {"ok": false, "msg": "Проверь условие: для (100,10) должно быть true, для (-100,0) и (0,100) — false."}

		"03_tilemap_camera":
			if not inst.has_method("calc_shake_offset"):
				return {"ok": false, "msg": "Не найдена функция calc_shake_offset(trauma: float, max_offset: float) -> float"}
			var r1: Variant = inst.calc_shake_offset(0.5, 20.0)
			var r2: Variant = inst.calc_shake_offset(1.5, 20.0)
			if (r1 is float or r1 is int) and (r2 is float or r2 is int) and is_equal_approx(float(r1), 5.0) and is_equal_approx(float(r2), 20.0):
				return {"ok": true, "msg": "✓ Точно! 0.5² * 20 = 5.0, а trauma > 1.0 зажата через clampf."}
			return {"ok": false, "msg": "Для (0.5, 20.0) ожидалось 5.0, для (1.5, 20.0) — 20.0. Получено: %s и %s" % [str(r1), str(r2)]}

		"04_ui_containers":
			if not inst.has_method("should_block_click"):
				return {"ok": false, "msg": "Не найдена функция should_block_click(mouse_filter_mode: int) -> bool"}
			var a: Variant = inst.should_block_click(Control.MOUSE_FILTER_STOP)
			var b: Variant = inst.should_block_click(Control.MOUSE_FILTER_IGNORE)
			if a is bool and b is bool and a and not b:
				return {"ok": true, "msg": "✓ Верно! Только Control.MOUSE_FILTER_STOP блокирует клик."}
			return {"ok": false, "msg": "Для MOUSE_FILTER_STOP должно быть true, для MOUSE_FILTER_IGNORE — false."}

		"05_physics_hitboxes":
			if not inst.has_method("build_mask"):
				return {"ok": false, "msg": "Не найдена функция build_mask(hit_world: bool, hit_enemy: bool, hit_bullet: bool) -> int"}
			var m1: Variant = inst.build_mask(true, true, false)
			var m2: Variant = inst.build_mask(false, true, true)
			if m1 is int and m2 is int and m1 == 3 and m2 == 6:
				return {"ok": true, "msg": "✓ Супер! Битовые маски 3 (1|2) и 6 (2|4) собраны правильно."}
			return {"ok": false, "msg": "Ожидалось: (true,true,false) -> 3, (false,true,true) -> 6. Получено: %s и %s" % [str(m1), str(m2)]}

		"06_juice_audio":
			if not inst.has_method("slider_to_db"):
				return {"ok": false, "msg": "Не найдена функция slider_to_db(linear_val: float) -> float"}
			var d0: Variant = inst.slider_to_db(0.0)
			var d1: Variant = inst.slider_to_db(1.0)
			var d5: Variant = inst.slider_to_db(0.5)
			if (d0 is float or d0 is int) and (d1 is float or d1 is int) and (d5 is float or d5 is int) and float(d0) <= -79.0 and is_equal_approx(float(d1), 0.0) and is_equal_approx(float(d5), linear_to_db(0.5)):
				return {"ok": true, "msg": "✓ Отлично! 1.0 -> 0 dB, 0.5 -> %.1f dB, 0.0 -> -80 dB." % float(d5)}
			return {"ok": false, "msg": "Проверь: 0.0 -> -80.0, 1.0 -> 0.0, иначе linear_to_db(linear_val)."}

		"07_fsm_resources":
			if not inst.has_method("next_state"):
				return {"ok": false, "msg": "Не найдена функция next_state(dist: float, attack_range: float) -> String"}
			if str(inst.next_state(30.0, 50.0)) == "ATTACK" and str(inst.next_state(120.0, 50.0)) == "CHASE" and str(inst.next_state(300.0, 50.0)) == "PATROL":
				return {"ok": true, "msg": "✓ Верно! Переходы FSM работают без единого лишнего флага."}
			return {"ok": false, "msg": "Проверь пороги: <= attack_range -> ATTACK, < 220 -> CHASE, иначе PATROL."}

		"08_shaders_particles":
			if not inst.has_method("apply_dissolve"):
				return {"ok": false, "msg": "Не найдена функция apply_dissolve(mat: ShaderMaterial, progress: float) -> void"}
			var mat := ShaderMaterial.new()
			var sh := Shader.new()
			sh.code = "shader_type canvas_item;\nuniform float amount = 0.0;"
			mat.shader = sh
			inst.apply_dissolve(mat, 0.75)
			var val: Variant = mat.get_shader_parameter("amount")
			if (val is float or val is int) and is_equal_approx(float(val), 0.75):
				return {"ok": true, "msg": "✓ Точно! uniform amount обновлён через set_shader_parameter()."}
			return {"ok": false, "msg": "Параметр 'amount' не стал 0.75. Используй mat.set_shader_parameter(\"amount\", clampf(progress, 0.0, 1.0))."}

		"09_3d_basics":
			if not inst.has_method("get_forward_dir"):
				return {"ok": false, "msg": "Не найдена функция get_forward_dir(basis: Basis) -> Vector3"}
			var b := Basis(Vector3.UP, PI * 0.5)
			var res: Variant = inst.get_forward_dir(b)
			if res is Vector3 and res.is_equal_approx(-b.z.normalized()):
				return {"ok": true, "msg": "✓ Верно! В Godot вперёд в 3D — это -basis.z.normalized()."}
			return {"ok": false, "msg": "Ожидалось -basis.z.normalized(), получено: %s" % str(res)}

		"10_optimization":
			if not inst.has_method("update_multimesh_count"):
				return {"ok": false, "msg": "Не найдена функция update_multimesh_count(mm: MultiMesh, count: int) -> void"}
			var mm := MultiMesh.new()
			inst.update_multimesh_count(mm, 500)
			if mm.transform_format == MultiMesh.TRANSFORM_2D and mm.instance_count == 500:
				return {"ok": true, "msg": "✓ Готово! MultiMesh настроен на TRANSFORM_2D и 500 инстансов."}
			return {"ok": false, "msg": "Нужно задать mm.transform_format = MultiMesh.TRANSFORM_2D и mm.instance_count = maxi(count, 0)."}

	return {"ok": false, "msg": "Тест не найден."}

func _build_modules() -> void:
	modules = [
		{
			"id": "01_lifecycle",
			"tier": 1,
			"title": "Scene Tree, Жизненный цикл и Пауза",
			"subtitle": "instantiate(), queue_free(), %UniqueNodes, process_mode",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0096.png",
			"xp": 100,
			"demo_scene": "res://scenes/demos/demo_01_lifecycle.tscn",
			"demo_hint": "Спавни юнитов, нажимай «Пауза дерева» и смотри, как работает PROCESS_MODE_ALWAYS и лог коллбэков.",
			"theory": """[b][color=#38bdf8]1. Как живёт узел (Node Lifecycle)[/color][/b]
В Godot сцена — это дерево узлов. Понимание порядка вызовов спасает от [code]Null Reference[/code]:
• [code]_init()[/code] — конструктор объекта в памяти (до попадания в дерево).
• [code]_enter_tree()[/code] — узел добавлен в [code]SceneTree[/code] (срабатывает сверху вниз: от родителя к детям).
• [code]_ready()[/code] — узел И ВСЕ его дети уже в дереве (срабатывает снизу вверх: сначала дети, потом родитель).
• [code]_exit_tree()[/code] — перед удалением или перемещением из дерева.

[b][color=#38bdf8]2. Правило «Call Down, Signal Up»[/color][/b]
Родитель может напрямую вызывать методы своих детей (они гарантированно есть в [code]_ready()[/code]). Ребёнок НЕ должен лезть вверх через [code]get_parent().get_parent()[/code] — вместо этого он испускает [code]signal[/code], а родитель подписывается.

[b][color=#38bdf8]3. Уникальные имена %Node и Пауза[/color][/b]
Вместо хрупких путей [code]$Panel/VBox/HBox/Label[/code] отметь узел правой кнопкой → [i]Access as Unique Name[/i] и обращайся как [code]%Label[/code].
Для паузы игры используй [code]get_tree().paused = true[/code]. Чтобы UI меню паузы продолжало работать, поставь ему [code]process_mode = Node.PROCESS_MODE_ALWAYS[/code] (или [code]WHEN_PAUSED[/code]).

[b][color=#fbbf24]Пример чистого спавна и await:[/color][/b]
[code]const ENEMY_SCENE := preload("res://enemy.tscn")

func spawn_wave() -> void:
    for i in 3:
        var enemy := ENEMY_SCENE.instantiate()
        enemy.died.connect(_on_enemy_died)
        %Arena.add_child(enemy)
        await get_tree().create_timer(0.25).timeout[/code]""",
			"code_challenge": {
				"prompt": "Допиши count_active_units(nodes): верни количество узлов, у которых process_mode != Node.PROCESS_MODE_DISABLED.",
				"hint": "Пройди циклом for n in nodes: if n.process_mode != Node.PROCESS_MODE_DISABLED: count += 1",
				"starter": """func count_active_units(nodes: Array) -> int:
	var count := 0
	# TODO: посчитай узлы, где process_mode != Node.PROCESS_MODE_DISABLED
	return count"""
			},
			"quiz": {
				"question": "В каком порядке вызывается _ready() у родителя Player и его ребёнка Sprite2D?",
				"options": [
					"Сначала у Player, потом у Sprite2D",
					"Сначала у Sprite2D, потом у Player",
					"Одновременно в случайном порядке"
				],
				"correct": 1,
				"explanation": "Верно! _enter_tree() идёт сверху вниз, а _ready() — снизу вверх: когда _ready() родителя запускается, все его дети уже полностью готовы."
			}
		},
		{
			"id": "02_vectors",
			"tier": 1,
			"title": "Векторная математика, delta и Dot Product",
			"subtitle": "normalized(), move_toward(), lerp(), dot() для поля зрения",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0104.png",
			"xp": 120,
			"demo_scene": "res://scenes/demos/demo_02_vectors.tscn",
			"demo_hint": "Двигай мышкой по арене! Попробуй зайти в жёлтый конус зрения стражника и переключи режим движения.",
			"theory": """[b][color=#38bdf8]1. Почему move_toward() лучше lerp() для движения[/color][/b]
• [code]pos = pos.move_toward(target, speed * delta)[/code] — линейное движение с точной скоростью (пикс/сек). Никогда не перескакивает цель.
• [code]pos = pos.lerp(target, 1.0 - exp(-decay * delta))[/code] — плавное затухание (идеально для камеры!). Обычный [code]lerp(a, b, 5.0 * delta)[/code] зависит от FPS!

[b][color=#38bdf8]2. Нормализация и Диагональ[/color][/b]
При движении по диагонали вектор [code]Vector2(1, 1)[/code] имеет длину [code]1.414[/code]. Всегда используй [code]Input.get_vector("left", "right", "up", "down")[/code] — он автоматически нормализует длину до [code]1.0[/code] и учитывает deadzone стиков.

[b][color=#38bdf8]3. Скалярное произведение (Dot Product)[/color][/b]
[code]a.dot(b)[/code] для нормализованных векторов возвращает косинус угла между ними:
• [code]+1.0[/code] — смотрят ровно в одну сторону
• [code]0.0[/code] — угол 90° (перпендикулярно)
• [code]-1.0[/code] — смотрят в противоположные стороны
Идеально для [b]конуса зрения врага (FOV)[/b] и проверки удара в спину (backstab)!

[b][color=#fbbf24]Код проверки поля зрения врага:[/color][/b]
[code]var to_player := (player.global_position - global_position).normalized()
var forward := Vector2.RIGHT.rotated(rotation)
if forward.dot(to_player) > 0.7: # ~45° в каждую сторону
    alert_player_spotted()[/code]""",
			"code_challenge": {
				"prompt": "Реализуй проверку конуса зрения: верни true, если dot(forward.normalized(), dir_to_target) > 0.7.",
				"hint": "var dir := (target_pos - from_pos).normalized()\nreturn forward.normalized().dot(dir) > 0.7",
				"starter": """func is_in_fov(forward: Vector2, from_pos: Vector2, target_pos: Vector2) -> bool:
	# TODO: найди нормализованный вектор к цели и проверь dot() > 0.7
	return false"""
			},
			"quiz": {
				"question": "Что вернёт Vector2.RIGHT.dot(Vector2.UP)?",
				"options": [
					"1.0",
					"0.0",
					"-1.0"
				],
				"correct": 1,
				"explanation": "Верно! Векторы перпендикулярны (угол 90°), а cos(90°) = 0.0."
			}
		},
		{
			"id": "03_tilemap_camera",
			"tier": 2,
			"title": "Pixel Art, TileMapLayer, YSort и Camera2D",
			"subtitle": "Nearest filter, TileMapLayer (Godot 4.3+), Y-Sorting, Screen Shake",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0089.png",
			"xp": 130,
			"demo_scene": "res://scenes/demos/demo_03_tilemap_camera.tscn",
			"demo_hint": "Ходи рыцарем на WASD/Стрелках! Переключай Nearest/Linear, YSort и тестируй тряску камеры.",
			"theory": """[b][color=#38bdf8]1. Настройка Pixel Art без мыла[/color][/b]
В Godot 4 по умолчанию стоит фильтр текстур [code]Linear[/code], который размывает пиксель-арт. В [i]Project Settings → Rendering → Textures → Default Texture Filter[/i] ставь [code]Nearest[/code] (или меняй локально на узле через [code]texture_filter = TEXTURE_FILTER_NEAREST[/code]).

[b][color=#38bdf8]2. TileMapLayer вместо устаревшего TileMap[/color][/b]
Начиная с Godot 4.3, узел [code]TileMap[/code] признан устаревшим. Теперь каждый слой (пол, стены, декор) — это отдельный узел [code]TileMapLayer[/code]. Это проще для [code]YSort[/code], отдельных коллизий и отключения слоёв.

[b][color=#38bdf8]3. YSort (Псевдо-глубина в Top-Down)[/color][/b]
Включи [code]y_sort_enabled = true[/code] у родительского узла уровня (и у [code]TileMapLayer[/code] с объектами). Тогда объекты с меньшим [code]Y[/code] рисуются ЗА объектами с большим [code]Y[/code] — рыцарь сможет заходить за ящики и проходить перед ними!

[b][color=#fbbf24]4. Тряска камеры через Trauma:[/color][/b]
[code]var trauma := 0.0
func _process(delta: float) -> void:
    trauma = maxf(trauma - 2.0 * delta, 0.0)
    var shake := trauma * trauma # квадрат даёт сочное затухание
    camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 18.0 * shake[/code]""",
			"code_challenge": {
				"prompt": "Посчитай силу тряски камеры: зажми trauma в 0.0..1.0 и верни trauma * trauma * max_offset.",
				"hint": "var t := clampf(trauma, 0.0, 1.0)\nreturn t * t * max_offset",
				"starter": """func calc_shake_offset(trauma: float, max_offset: float) -> float:
	# TODO: clampf(trauma, 0.0, 1.0) и возведи в квадрат * max_offset
	return 0.0"""
			},
			"quiz": {
				"question": "Какой фильтр текстур нужен для чёткого Pixel Art в Godot 4?",
				"options": [
					"Linear Mipmap",
					"Nearest",
					"Anisotropic"
				],
				"correct": 1,
				"explanation": "Точно! Nearest (ближайший сосед) сохраняет жёсткие пиксельные границы без размытия."
			}
		},
		{
			"id": "04_ui_containers",
			"tier": 3,
			"title": "Адаптивный UI, Контейнеры и 9-Slice",
			"subtitle": "Control, Anchors, SizeFlags, NinePatchRect / StyleBoxTexture",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0116.png",
			"xp": 120,
			"demo_scene": "res://scenes/demos/demo_04_ui_containers.tscn",
			"demo_hint": "Двигай ползунок ширины окна, переключай HBox/Grid контейнеры и сравни 9-Slice с обычным растяжением.",
			"theory": """[b][color=#38bdf8]1. Золотое правило Control-узлов[/color][/b]
Никогда не расставляй UI-элементы вручную пикселями внутри контейнеров — контейнер сам перезапишет [code]position[/code] и [code]size[/code]! Управляй размером через [code]custom_minimum_size[/code] и [code]size_flags_horizontal / vertical[/code]:
• [code]SIZE_SHRINK_CENTER[/code] — занимает минимум места по центру.
• [code]SIZE_EXPAND_FILL[/code] — забирает всё доступное свободное место.

[b][color=#38bdf8]2. 9-Slice Scaling (NinePatchRect / StyleBoxTexture)[/color][/b]
Если растянуть обычную рамку кнопки на широкий экран, её углы и границы исказятся. Технология [b]9-Slice[/b] делит текстуру на 9 частей: 4 угла не масштабируются, края тянутся по одной оси, а центр — по двум. Это стандарт для любого игрового UI!

[b][color=#38bdf8]3. Mouse Filter (Почему клики «не доходят»)[/color][/b]
У каждого [code]Control[/code] есть [code]mouse_filter[/code]:
• [code]STOP[/code] — ловит клик и блокирует прохождение ниже (по умолчанию у Panel/Button).
• [code]PASS[/code] — ловит и пропускает родителю.
• [code]IGNORE[/code] — прозрачен для мыши (обязательно ставь для декоративных оверлеев и Label поверх кнопок!).""",
			"code_challenge": {
				"prompt": "Верни true только если mouse_filter_mode равен Control.MOUSE_FILTER_STOP.",
				"hint": "return mouse_filter_mode == Control.MOUSE_FILTER_STOP",
				"starter": """func should_block_click(mouse_filter_mode: int) -> bool:
	# TODO: проверь равенство Control.MOUSE_FILTER_STOP
	return false"""
			},
			"quiz": {
				"question": "Почему текстовый Label поверх TextureButton может блокировать нажатие на кнопку?",
				"options": [
					"У Label стоит mouse_filter = STOP вместо IGNORE",
					"Label не находится внутри HBoxContainer",
					"У Label отключён YSort"
				],
				"correct": 0,
				"explanation": "Верно! Если дочерний Control перекрывает кнопку и имеет mouse_filter = STOP, он перехватывает клик на себя. Ставь IGNORE для декоративных элементов."
			}
		},
		{
			"id": "05_physics_hitboxes",
			"tier": 4,
			"title": "Физика, Слои/Маски и Hitbox/Hurtbox",
			"subtitle": "CharacterBody2D, Collision Layer vs Mask, Area2D, RayCast2D",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0103.png",
			"xp": 140,
			"demo_scene": "res://scenes/demos/demo_05_physics_hitboxes.tscn",
			"demo_hint": "Кликай по битам Layer/Mask для пули и луча, стреляй кнопкой или пробелом и наблюдай фильтрацию коллизий!",
			"theory": """[b][color=#38bdf8]1. Collision Layer vs Collision Mask[/color][/b]
Самая частая путаница новичков:
• [b]Layer (Слой)[/b] — «КТО Я?» (на каком слое я существую).
• [b]Mask (Маска)[/b] — «С КЕМ Я СТАЛКИВАЮСЬ?» (какие слои я сканирую).
Пример: пуля игрока имеет Layer = [code]Projectile[/code], а Mask = [code]World | Enemy[/code]. Тогда пуля не попадёт в самого игрока!

[b][color=#38bdf8]2. Паттерн Hitbox / Hurtbox[/color][/b]
Никогда не вешай получение урона на основной [code]CollisionShape2D[/code] движения! Разделяй:
• Физический коллайдер — для стен и пола.
• [code]Hurtbox (Area2D)[/code] — зона уязвимости (может быть меньше или больше).
• [code]Hitbox (Area2D)[/code] — зона атаки мечом/пулей, хранящая [code]damage[/code] и [code]knockback[/code].

[b][color=#38bdf8]3. RayCast2D в _physics_process[/color][/b]
[code]RayCast2D[/code] проверяет видимость (Line of Sight), выстрелы hitscan и края платформ. Если меняешь [code]target_position[/code] в коде и хочешь результат в том же кадре — вызывай [code]force_raycast_update()[/code].""",
			"code_challenge": {
				"prompt": "Собери битовую маску столкновений: бит 1 (World), бит 2 (Enemy), бит 4 (Bullet) через оператор |.",
				"hint": "var m := 0\nif hit_world: m |= 1\nif hit_enemy: m |= 2\nif hit_bullet: m |= 4\nreturn m",
				"starter": """func build_mask(hit_world: bool, hit_enemy: bool, hit_bullet: bool) -> int:
	var mask := 0
	# TODO: добавь биты 1, 2, 4 через |=
	return mask"""
			},
			"quiz": {
				"question": "Враг стоит на Layer 2. Какую Mask нужно поставить пуле, чтобы она попадала во врага, но не в стены (Layer 1)?",
				"options": [
					"Layer = 2, Mask = 1",
					"Mask = 2 (только второй бит)",
					"Layer = 1, Mask = 1"
				],
				"correct": 1,
				"explanation": "Правильно! Mask определяет, кого объект ищет. Чтобы попадать только во врагов (Layer 2), включаем 2-й бит в Mask."
			}
		},
		{
			"id": "06_juice_audio",
			"tier": 5,
			"title": "Game Feel («Сок»), Tween и Аудио",
			"subtitle": "Hitstop, Squash & Stretch, Knockback, Audio Pitch Randomizer",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0115.png",
			"xp": 140,
			"demo_scene": "res://scenes/demos/demo_06_juice_audio.tscn",
			"demo_hint": "Сначала сними все галочки и ударь Мимика — удар будет «сухим». Затем включи всё и почувствуй разницу!",
			"theory": """[b][color=#38bdf8]1. Что превращает прототип в игру («Juice»)[/color][/b]
Один и тот же удар мечом ощущается совершенно по-разному, если добавить микро-отклик:
• [b]Hitstop (Freeze Frame):[/b] пауза на 40–70 мс при сильном попадании создаёт ощущение веса.
• [b]Squash & Stretch:[/b] мгновенное сжатие/растяжение спрайта через [code]create_tween()[/code].
• [b]Hit Flash + Knockback:[/b] белая вспышка на 0.08 сек + отбрасывание.
• [b]Floating Damage + Particles:[/b] визуальная обратная связь без чтения HUD.

[b][color=#38bdf8]2. Процедурный Tween в Godot 4[/color][/b]
[code]var tw := create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
sprite.scale = Vector2(1.4, 0.7)
tw.tween_property(sprite, "scale", Vector2.ONE, 0.35)[/code]

[b][color=#38bdf8]3. Аудио-шины и Рандомизация[/color][/b]
Одинаковый звук выстрела/шага бесит через 10 секунд. Используй [code]AudioStreamRandomizer[/code] или меняй [code]pitch_scale = randf_range(0.9, 1.1)[/code]. Для настроек громкости в меню переводи линейный слайдер [code]0..1[/code] в децибелы через [code]linear_to_db(val)[/code]!""",
			"code_challenge": {
				"prompt": "Переведи линейное значение слайдера (0..1) в децибелы: если <= 0.001, верни -80.0, иначе linear_to_db(linear_val).",
				"hint": "if linear_val <= 0.001: return -80.0\nreturn linear_to_db(linear_val)",
				"starter": """func slider_to_db(linear_val: float) -> float:
	# TODO: <= 0.001 -> -80.0, иначе linear_to_db()
	return 0.0"""
			},
			"quiz": {
				"question": "Зачем переводить значение слайдера громкости (0.0..1.0) через linear_to_db()?",
				"options": [
					"Человеческий слух воспринимает громкость логарифмически, а не линейно",
					"AudioServer принимает только положительные числа",
					"Чтобы звук не зависел от FPS"
				],
				"correct": 0,
				"explanation": "Да! Без linear_to_db() ползунок громкости будет почти не менять звук от 1.0 до 0.2, а потом резко замолчит."
			}
		},
		{
			"id": "07_fsm_resources",
			"tier": 6,
			"title": "Архитектура: FSM и Custom Resources",
			"subtitle": "Finite State Machine, Композиция, Resource как данные",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0117.png",
			"xp": 150,
			"demo_scene": "res://scenes/demos/demo_07_fsm_resources.tscn",
			"demo_hint": "Переключай Resource-оружие и наблюдай за живым графом состояний (IDLE → PATROL → CHASE → ATTACK).",
			"theory": """[b][color=#38bdf8]1. Спасение от спагетти-кода: FSM[/color][/b]
Когда у персонажа 10+ флагов ([code]is_jumping[/code], [code]is_dashing[/code], [code]is_hurt[/code]), условия [code]if/elif[/code] ломаются. [b]Finite State Machine (FSM)[/b] выносит каждое состояние в отдельный объект/узел с методами [code]enter()[/code], [code]exit()[/code], [code]physics_update(delta)[/code]. В один момент активно ровно одно состояние!

[b][color=#38bdf8]2. Custom Resource — суперсила Godot[/color][/b]
Наследуйся от [code]Resource[/code] с [code]class_name WeaponData[/code], чтобы создавать карточки предметов/врагов прямо в инспекторе как [code].tres[/code] файлы. Один скрипт героя может использовать десятки разных видов оружия без единого [code]if weapon_type == ...[/code]!

[b][color=#fbbf24]Пример Custom Resource:[/color][/b]
[code]class_name WeaponData
extends Resource

@export var title: String
@export var damage: int = 10
@export var attack_cooldown: float = 0.5
@export var icon: Texture2D[/code]""",
			"code_challenge": {
				"prompt": "Реализуй выбор следующего состояния FSM: если dist <= attack_range -> \"ATTACK\", если dist < 220.0 -> \"CHASE\", иначе \"PATROL\".",
				"hint": "if dist <= attack_range: return \"ATTACK\"\nif dist < 220.0: return \"CHASE\"\nreturn \"PATROL\"",
				"starter": """func next_state(dist: float, attack_range: float) -> String:
	# TODO: верни \"ATTACK\", \"CHASE\" или \"PATROL\"
	return \"PATROL\""""
			},
			"quiz": {
				"question": "В чём главное преимущество хранения характеристик оружия в Custom Resource (.tres)?",
				"options": [
					"Resource автоматически рисует спрайт на экране",
					"Данные отделены от логики, их легко редактировать в инспекторе и переиспользовать",
					"Resource работает в отдельном потоке CPU"
				],
				"correct": 1,
				"explanation": "Верно! Custom Resource — это идеальный Data-Driven подход в Godot: один код, множество конфигураций."
			}
		},
		{
			"id": "08_shaders_particles",
			"tier": 7,
			"title": "Шейдеры (GDShader) и GPUParticles2D",
			"subtitle": "shader_type canvas_item, fragment(), uniform, UV, Dissolve",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0084.png",
			"xp": 150,
			"demo_scene": "res://scenes/demos/demo_08_shaders_particles.tscn",
			"demo_hint": "Выбирай шейдер (Hit Flash, Dissolve, Outline, UV Wave), крути слайдеры uniforms и запускай частицы!",
			"theory": """[b][color=#38bdf8]1. Как устроен GDShader[/color][/b]
Шейдер выполняется параллельно на GPU для каждого пикселя (в [code]fragment()[/code]) или вершины (в [code]vertex()[/code]).
• [code]shader_type canvas_item;[/code] — для 2D спрайтов и UI.
• [code]uniform float amount : hint_range(0.0, 1.0);[/code] — параметр, который можно крутить из GDScript через [code]material.set_shader_parameter("amount", 1.0)[/code] или в Tween!
• [code]TEXTURE[/code] и [code]UV[/code] — исходная текстура спрайта и координаты пикселя от [code](0,0)[/code] до [code](1,1)[/code].

[b][color=#38bdf8]2. Популярные эффекты за 5 строк[/color][/b]
• [b]Hit Flash:[/b] [code]COLOR.rgb = mix(tex.rgb, vec3(1.0), flash_amount);[/code]
• [b]Dissolve:[/b] сравниваем шум с порогом [code]progress[/code] и делаем [code]discard;[/code] или [code]COLOR.a = 0.0;[/code]
• [b]Outline:[/b] проверяем альфу соседних пикселей на [code]TEXTURE_PIXEL_SIZE[/code].

[b][color=#38bdf8]3. GPUParticles2D[/color][/b]
Считает тысячи частиц на видеокарте через [code]ParticleProcessMaterial[/code]. Для одноразовых взрывов включай [code]one_shot = true[/code] и [code]emitting = true[/code].""",
			"code_challenge": {
				"prompt": "Передай в ShaderMaterial параметр \"amount\", зажатый в 0.0..1.0 через clampf().",
				"hint": "mat.set_shader_parameter(\"amount\", clampf(progress, 0.0, 1.0))",
				"starter": """func apply_dissolve(mat: ShaderMaterial, progress: float) -> void:
	# TODO: установи shader parameter \"amount\"
	pass"""
			},
			"quiz": {
				"question": "Как из GDScript изменить значение uniform-переменной 'dissolve' у ShaderMaterial?",
				"options": [
					"sprite.material.dissolve = 0.5",
					"sprite.material.set_shader_parameter(\"dissolve\", 0.5)",
					"ShaderServer.set_param(\"dissolve\", 0.5)"
				],
				"correct": 1,
				"explanation": "Точно! Для обращения к uniform-переменным из кода используется set_shader_parameter()."
			}
		},
		{
			"id": "09_3d_basics",
			"tier": 8,
			"title": "3D Пространство, PBR-материалы и Свет",
			"subtitle": "Node3D, Basis, Camera3D, StandardMaterial3D, WorldEnvironment",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0121.png",
			"xp": 150,
			"demo_scene": "res://scenes/demos/demo_09_3d_basics.tscn",
			"demo_hint": "Крути 3D сцену, меняй Metallic/Roughness PBR-материала, угол DirectionalLight3D и свечение Glow!",
			"theory": """[b][color=#38bdf8]1. Координаты в 3D Godot[/color][/b]
Godot использует правостороннюю систему: [b]+Y вверх[/b], [b]+X вправо[/b], а направление «вперёд» объекта — это [b]-Z[/b] ([code]-transform.basis.z[/code]). Никогда не вращай объект через отдельные углы если можно использовать [code]Basis[/code] или [code]rotate_y()[/code], чтобы избежать Gimbal Lock.

[b][color=#38bdf8]2. PBR (Physically Based Rendering)[/color][/b]
[code]StandardMaterial3D[/code] моделирует реальный свет через три главных параметра:
• [code]Albedo[/code] — базовый цвет поверхности.
• [code]Metallic[/code] (0..1) — диэлектрик (пластик/камень) или металл.
• [code]Roughness[/code] (0..1) — шероховатость (0 = зеркало, 1 = матовый).

[b][color=#38bdf8]3. Свет и WorldEnvironment[/color][/b]
Для красивой 3D-картинки одного [code]DirectionalLight3D[/code] мало: нужен узел [code]WorldEnvironment[/code] с небом (Ambient Light), Tonemapping ([code]ACES[/code] или [code]AgX[/code] чтобы яркие цвета не выгорали) и [code]Glow[/code] для эмиссивных материалов.""",
			"code_challenge": {
				"prompt": "Верни нормализованный вектор «вперёд» в 3D-пространстве Godot из матрицы Basis.",
				"hint": "return -basis.z.normalized()",
				"starter": """func get_forward_dir(basis: Basis) -> Vector3:
	# TODO: в Godot вперёд это -Z
	return Vector3.ZERO"""
			},
			"quiz": {
				"question": "Какой вектор в локальном пространстве Node3D в Godot 4 считается направлением «ВПЕРЁД»?",
				"options": [
					"+Z (Vector3.BACK)",
					"-Z (Vector3.FORWARD)",
					"+X (Vector3.RIGHT)"
				],
				"correct": 1,
				"explanation": "Верно! В Godot вперёд — это -Z (-transform.basis.z), так как +Z направлен на камеру/назад."
			}
		},
		{
			"id": "10_optimization",
			"tier": 9,
			"title": "Оптимизация, Профилирование и Экспорт",
			"subtitle": "MultiMeshInstance2D, Performance Monitors, WorkerThreadPool, Export",
			"icon": "res://assets/tiny_dungeon/Tiles/tile_0120.png",
			"xp": 160,
			"demo_scene": "res://scenes/demos/demo_10_optimization.tscn",
			"demo_hint": "Заспавни 2000 спрайтов обычными Sprite2D и через MultiMeshInstance2D — сравни FPS, Draw Calls и время кадра!",
			"theory": """[b][color=#38bdf8]1. Где искать тормоза (Debugger → Monitors & Profiler)[/color][/b]
Никогда не оптимизируй вслепую! В отладчике Godot смотри:
• [code]Draw Calls[/code] — количество обращений к GPU. Тысячи отдельных [code]Sprite2D[/code] нагружают CPU на обход дерева и батчинг.
• [code]Orphan Nodes[/code] — утечка узлов, созданных через [code]new()[/code]/[code]instantiate()[/code], но не добавленных в дерево и не удалённых [code]free()[/code].

[b][color=#38bdf8]2. MultiMeshInstance2D / 3D[/color][/b]
Если нужно нарисовать 5000 пуль, травинок или частиц-монеток, используй [code]MultiMeshInstance2D[/code]: вся толпа рисуется за [b]1 Draw Call[/b] и без лишних узлов в SceneTree!

[b][color=#38bdf8]3. Потоки и Чек-лист Экспорта[/color][/b]
Тяжёлую генерацию карты выноси в [code]WorkerThreadPool.add_task()[/code], а изменения в SceneTree возвращай через [code]call_deferred()[/code].
Перед экспортом: используй Feature Tags ([code]pc[/code], [code]web[/code], [code]release[/code]), проверяй пути с учётом регистра букв (Linux/Android чувствительны к регистру, Windows — нет!).""",
			"code_challenge": {
				"prompt": "Настрой MultiMesh: задай transform_format = MultiMesh.TRANSFORM_2D и instance_count = maxi(count, 0).",
				"hint": "mm.transform_format = MultiMesh.TRANSFORM_2D\nmm.instance_count = maxi(count, 0)",
				"starter": """func update_multimesh_count(mm: MultiMesh, count: int) -> void:
	# TODO: установи TRANSFORM_2D и instance_count
	pass"""
			},
			"quiz": {
				"question": "Что такое Orphan Nodes в мониторе производительности Godot?",
				"options": [
					"Узлы, у которых отключён visible",
					"Созданные в памяти узлы, не прикреплённые к SceneTree (потенциальная утечка памяти)",
					"Узлы без скрипта"
				],
				"correct": 1,
				"explanation": "Верно! Orphan Nodes — это узлы, которые висят в памяти вне SceneTree. Если забывать делать queue_free() или free(), они утекают."
			}
		}
	]
