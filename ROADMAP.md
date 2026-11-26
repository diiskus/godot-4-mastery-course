# Roadmap: Всё, что должен знать уверенный Godot 4 разработчик

> Этот roadmap рассчитан на разработчика, который **уже прошёл базу синтаксиса GDScript** (*Learn GDScript From Zero*) и хочет перейти от «умею писать циклы и переменные» к созданию полноценных, архитектурно чистых и оптимизированных игр на **Godot 4.x**.

---

## Рекомендуемый путь изучения

```mermaid
flowchart LR
    A["Этап A: Фундамент<br/>Tier 1 → Tier 2 → Tier 4 → Tier 3"] --> B["Этап B: Уверенный 2D Indie<br/>Tier 5 → Tier 6 → Tier 9 (База)"]
    B --> C["Этап C: Специализация и 3D<br/>Tier 7 → Tier 8 → Tier 6 (Продв.) → Tier 9 (Продв.)"]
```

---

## Tier 1: Ядро движка, Scene Tree и Продвинутый GDScript

### 1. Дерево сцен (Scene Tree) и Жизненный цикл
- **Композиция через сцены:** переиспользуемые под-сцены, инстанцирование (`PackedScene.instantiate()`), `add_child()`, `queue_free()`, `Scene Unique Nodes` (`%NodeName`).
- **Жизненный цикл узла:** `_init()`, `_enter_tree()`, `_ready()`, `_exit_tree()`, разница `_process(delta)` и `_physics_process(delta)`, а также `_notification(what)` (например, `NOTIFICATION_WM_CLOSE_REQUEST`).
- **Управление игрой:** `get_tree()`, смена сцен (`change_scene_to_file`, `change_scene_to_packed`), пауза (`get_tree().paused` и `Node.process_mode`: `Inherit`, `Pausable`, `WhenPaused`, `Always`, `Disabled`), **Groups** (`add_to_group`, `call_group`, `get_nodes_in_group`).
- **CanvasLayer и Viewports:** разделение игрового мира, фона и HUD через `CanvasLayer`, работа с `SubViewport` / `SubViewportContainer`, режимы масштабирования (`canvas_items`, `viewport`) и `aspect` (`keep`, `expand`).

### 2. Продвинутый GDScript и API Godot
- **Строгая типизация:** аннотации типов, вывод типов (`:=`), типизированные `Array[T]` и `Dictionary[K, V]`, `Callable`, лямбды и `.bind()`.
- **Асинхронность и инспектор:** `await` (ожидание сигналов и таймеров), сеттеры/геттеры (`set`/`get`), `@onready`, `@tool` (выполнение скрипта прямо в редакторе), `@export` (`@export_range`, `@export_enum`, `@export_flags`, `@export_group`).
- **Сигналы и Ввод (Input):** кастомные сигналы с параметрами, `CONNECT_ONE_SHOT`, `CONNECT_DEFERRED`; иерархия ввода (`_input` → `_shortcut_input` → `_unhandled_input`), `InputMap`, `InputEvent` (клавиатура, мышь, геймпад), захват мыши (`Input.MOUSE_MODE_CAPTURED`).
- **Игровая математика:** независимость от FPS (`delta`), `Vector2` / `Vector3` (`normalized()`, `dot()`, `cross()`, `distance_to()`, `move_toward()`, `lerp()` / `slerp()`), `Transform2D` / `Transform3D`, `Basis`, углы Эйлера vs Кватернионы, `Path2D`/`PathFollow2D`, `RandomNumberGenerator` (сиды), битовые флаги.
- **Сохранения и I/O:** `user://` vs `res://`, `FileAccess`, `DirAccess`, `ConfigFile`, сохранение через кастомные `Resource` (`ResourceSaver`/`ResourceLoader`), асинхронная загрузка (`ResourceLoader.load_threaded_request()`).

---

## Tier 2: 2D Системы и Построение миров

- **Спрайты и Pixel Art:** `Sprite2D`, `AnimatedSprite2D`, спрайтшиты (`hframes`/`vframes`), `Z-index` и `YSort` (`y_sort_enabled` для top-down глубины). Настройка Pixel Art: фильтр `Nearest`, целочисленное масштабирование, борьба с sub-pixel джиттером.
- **Кастомная 2D графика:** `_draw()` (`draw_line`, `draw_circle`, `draw_arc`, `queue_redraw()`), `Line2D`, `Polygon2D`, `MultiMeshInstance2D`.
- **Тайлмапы (`TileMapLayer`):** в Godot 4.3+ вместо единого `TileMap` используются отдельные слои `TileMapLayer`. Атласы, Scene Collection Tiles, физика на тайлах, навигация, окклюзия света, Terrains (автотайлинг) и `Custom Data Layers`.
- **Параллакс и оптимизация видимости:** `Parallax2D`, `VisibleOnScreenNotifier2D` / `VisibleOnScreenEnabler2D` для отключения логики за экраном.
- **Камера и 2D-свет:** `Camera2D` (smoothing, drag margins, limits, look-ahead, screen shake через trauma), `PointLight2D`, `DirectionalLight2D`, `LightOccluder2D`, `CanvasModulate`, 2D normal maps (`CanvasTexture`).
- **2D Движение и Навигация:** формулы прыжка (через желаемую высоту и время до пика), coyote time, jump buffering, variable jump height; `NavigationRegion2D` + `NavigationAgent2D`, `AStarGrid2D` для сеточных игр.

---

## Tier 3: UI и Интерфейсы (`Control`)

- **Адаптивная вёрстка:** Anchors (якоря), Offsets, `custom_minimum_size`, `size_flags` (`Fill`, `Expand`, `Shrink`).
- **Контейнеры:** `MarginContainer`, `CenterContainer`, `HBoxContainer`/`VBoxContainer`, `GridContainer`, `FlowContainer`, `PanelContainer`, `ScrollContainer`, `TabContainer`, `AspectRatioContainer`.
- **Виджеты:** `RichTextLabel` (BBCode, кастомные эффекты), `TextureProgressBar`, `Slider`, `OptionButton`, `Tree`, `ItemList`.
- **Стилизация и 9-Slice:** `Theme`, `Theme Type Variations`, `StyleBoxFlat`, `StyleBoxTexture` и `NinePatchRect` (растягивание без мыльных углов), MSDF-шрифты.
- **Навигация с геймпада/клавиатуры и UX:** `focus_mode`, `focus_neighbor_*`, `grab_focus()`, `mouse_filter` (`Stop` / `Pass` / `Ignore`), настройка ремаппинга клавиш, локализация (`tr()`, CSV / `.po` файлы).

---

## Tier 4: Физика и Коллизии

- **Физические тела (2D/3D):**
  - `StaticBody` / `AnimatableBody` (движущиеся платформы с `sync_to_physics`).
  - `CharacterBody` (`velocity`, `move_and_slide()`, `is_on_floor()`, углы наклона, `floor_snap`).
  - `RigidBody` (силы, импульсы, `PhysicsMaterial`, `_integrate_forces()`).
  - `Area2D/3D` (триггеры, зоны урона, переопределение гравитации).
- **Слои и Маски (Layers & Masks):** чёткое разделение битовых слоёв (World, Player, Enemy, Projectile, Hitbox, Hurtbox, Interactable).
- **Паттерн Hitbox / Hurtbox:** отдельные `Area2D/3D` узлы для боевой системы, не привязанные к физическому коллайдеру движения.
- **Рейкасты и пространственные запросы:** `RayCast2D/3D`, `ShapeCast2D/3D`, прямые запросы к `PhysicsDirectSpaceState2D/3D` (`intersect_ray`, `intersect_shape`).
- **Стабильность симуляции:** Continuous Collision Detection (CCD) против туннелирования, **Physics Interpolation** (плавность на 120/144 Гц мониторах), **Jolt Physics** для 3D.

---

## Tier 5: Game Feel («Сок»), Анимация и Аудио

- **Анимации:** `AnimationPlayer` (ключи свойств, кривые Безье, вызовы методов, аудио-дорожки), `AnimationTree` (`StateMachine`, `BlendSpace1D/2D`, `BlendTree` и маски костей), процедурный `Tween` (`create_tween()`, `set_ease()`, `set_trans()`, `parallel()`, `chain()`).
- **Game Feel («Juice»):** Hitstop (кратковременная заморозка кадра), вспышка урона (hit-flash), отдача/отбрасывание (knockback), тряска камеры, squash & stretch, всплывающие числа урона, телеграфирование атак врагов.
- **Аудио-инженерия:** `AudioStreamPlayer` vs `2D/3D`, `AudioStreamRandomizer` (рандомизация pitch/громкости), `AudioStreamInteractive` / `Synchronized` (адаптивная музыка), `AudioServer` и шины (Master / Music / SFX), эффекты (Reverb, Compressor, LowPass), перевод громкости `linear_to_db()` / `db_to_linear()`.

---

## Tier 6: Архитектура, Паттерны и Сетевые системы

- **Принципы Godot:** **«Call Down, Signal Up»** (вызывай методы детей сверху вниз, отправляй сигналы родителям снизу вверх). Знание разницы между `Node`, `RefCounted` и `Resource`.
- **Event Bus и Autoloads:** как не превратить Autoload в «божественный объект» (God Object), когда использовать глобальную шину сигналов.
- **Модульная структура проекта:** организация папок по фичам (`entities/player/`, `systems/inventory/`), а не по типам файлов.
- **Ключевые паттерны:**
  - **Композиция (Entity-Component):** `HealthComponent`, `HitboxComponent`, `VelocityComponent` вместо глубокого наследования.
  - **Finite State Machine (FSM):** узловая или классовая машина состояний для игрока и ИИ.
  - **Custom `Resource` как данные:** предметы, характеристики оружия, диалоги, сохранения.
  - **Object Pooling:** переиспользование пуль, врагов и частиц без лагов от `instantiate()`/`queue_free()`.
- **Мультиплеер и Инструменты:** `MultiplayerAPI`, `ENetMultiplayerPeer`, `@rpc`, `MultiplayerSpawner` / `MultiplayerSynchronizer`, `HTTPRequest`, процедурная генерация (`FastNoiseLite`), `@tool` и `EditorPlugin`.

---

## Tier 7: Шейдеры (`GDShader`) и Визуальные эффекты (VFX)

- **Основы `GDShader`:** типы `canvas_item`, `spatial`, `particles`, `sky`; функции `vertex()`, `fragment()`, `light()`; `uniform` (с `source_color`, `hint_range`), `varying`, `TIME`.
- **UV и математика:** скроллинг, искажение (distortion), шум, `mix()`, `step()`, `smoothstep()`, Fresnel, SDF (Signed Distance Fields).
- **Практические шейдеры:** Hit-flash, растворение (dissolve), обводка (outline), вода, ветер на траве, экранные эффекты (`hint_screen_texture`, `hint_depth_texture`), постобработка через `CompositorEffect`, Compute Shaders (`RenderingDevice`).
- **Частицы:** `GPUParticles2D/3D` и `CPUParticles2D/3D`, `ParticleProcessMaterial` (кривые цвета/размера, турбулентность, sub-emitters, trails, коллизии частиц).

---

## Tier 8: 3D Разработка и Окружение

- **3D Пространство и Камера:** правосторонняя система координат (`Y` вверх, `-Z` вперёд), `Transform3D` и `Basis` (без gimbal lock), `Camera3D`, `SpringArm3D` (камера от третьего лица с коллизией), Mouse-look от первого лица.
- **Геометрия и PBR-материалы:** импорт `glTF 2.0` / `.blend`, `MeshInstance3D`, `StandardMaterial3D` / `ORMMaterial3D` (Albedo, Metallic, Roughness, Normal, Emission), `Decal`, `CSG` для быстрого прототипирования (greyboxing), `GridMap`.
- **Свет и Постобработка:** `DirectionalLight3D` (CSM-тени), `OmniLight3D`, `SpotLight3D`, `WorldEnvironment` (Tonemapping ACES/AgX, Glow/Bloom, SSAO, SDFGI, `VoxelGI`, `LightmapGI`, `VolumetricFog`, `ReflectionProbe`).
- **3D Навигация:** `NavigationRegion3D` + запекание `NavigationMesh` + `NavigationAgent3D`.

---

## Tier 9: Оптимизация, Профилирование и Экспорт

- **Отладка и Профилирование:** Breakpoints, Remote Scene Tree (просмотр живого дерева сцен во время игры), `Monitors` (FPS, Draw Calls, Orphan Nodes), `Profiler`, `Visual Profiler`, юнит-тесты (`GUT` / `gdUnit4`), `assert()`, `push_warning()`/`push_error()`.
- **Оптимизация производительности:** выбор рендерера (`Forward+` vs `Mobile` vs `Compatibility`), `MultiMeshInstance2D/3D` для тысяч однотипных объектов, `Mesh LOD` и `OccluderInstance3D`, многопоточность (`WorkerThreadPool`, `Mutex`, `call_deferred`), прямые API серверов (`RenderingServer`, `PhysicsServer2D/3D`).
- **Экспорт и Релиз:** Export Presets, Feature Tags (`pc`, `web`, `mobile`, `release`), `.pck` патчи и поддержка модов (`load_resource_pack()`), сборка под Windows/Linux/macOS/Android/Web (COOP/COEP для потоков), интеграция со Steam (`GodotSteam`).
