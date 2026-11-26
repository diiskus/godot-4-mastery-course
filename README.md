# Godot 4 Mastery — интерактивный курс внутри движка

Этот проект сделан для тех, кто уже прошёл базу синтаксиса GDScript (например, *Learn GDScript From Zero*) и хочет понять, как в Godot 4 устроены настоящие игры.

Внутри нет уроков про `var`, `if` и циклы. Вместо этого курс даёт карту из 9 уровней (Tier 1–9) и 10 интерактивных уроков прямо в запущенной сцене Godot: с теорией, живой песочницей, мини-тестом и встроенным редактором кода, который компилирует ваш GDScript на лету и прогоняет на юнит-тестах.

Полный текстовый roadmap лежит рядом в [ROADMAP.md](ROADMAP.md).

## Как запустить

Нужен **Godot 4.3+** (проект собран и проверен на **Godot 4.7.2**).

```bash
git clone https://github.com/diiskus/godot-4-mastery-course.git
cd godot-4-mastery-course
godot --path .
```

Можно также просто открыть папку `godot_mastery_course` через Project Manager в редакторе Godot и нажать `F5`. Прогресс сохраняется локально в `user://course_progress.json`.

## Что внутри курса

Каждый урок разделён на три части: разбор механики с кодом, интерактивная сцена-песочница и практическая задача в `CodeEdit` с проверкой через `GDScript.new()`.

| Tier | Урок | Что можно потрогать в песочнице | Задача на код |
| --- | --- | --- | --- |
| 1 | Scene Tree и пауза | Спавн юнитов, лог `_enter_tree`/`_ready`/`_exit_tree`, `PROCESS_MODE_ALWAYS` | Фильтрация активных узлов |
| 1 | Векторы и `delta` | Движение `move_toward` vs `lerp`, конус зрения стражника | Проверка FOV через `dot()` |
| 2 | Pixel Art и `TileMapLayer` | Фильтр `Nearest` vs `Linear`, `YSort`, зум и тряска камеры | Расчёт `trauma²` для тряски |
| 3 | UI и 9-Slice | `HBox`/`VBox`/`Grid`, `SizeFlags`, сравнение `NinePatchRect` | Логика `MOUSE_FILTER_STOP` |
| 4 | Физика и Hitbox/Hurtbox | Переключение битов `Layer`/`Mask` у `RayCast2D` и пуль | Сборка битовой маски через `\|=` |
| 5 | Game Feel и аудио | Конструктор отклика: Hitstop, Flash, Squash, Knockback, частицы | Перевод слайдера в `dB` |
| 6 | FSM и `Custom Resource` | Граф состояний (`PATROL`/`CHASE`/`ATTACK`) и смена оружия | Функция переходов FSM |
| 7 | `GDShader` и частицы | Живые `uniform`-параметры: Flash, Dissolve, Outline, UV Wave | Передача `uniform` в шейдер |
| 8 | 3D, PBR и свет | 3D-сцена в `SubViewport`, `Metallic`/`Roughness`, тени, `Glow` | Вектор `-basis.z.normalized()` |
| 9 | Оптимизация | Сравнение 2500 узлов `Sprite2D` и `MultiMeshInstance2D` по FPS | Настройка `MultiMesh` в 2D |

## Структура проекта

```text
godot_mastery_course/
├── assets/
│   ├── tiny_dungeon/   # CC0 спрайты и тайлсет (Kenney)
│   └── ui_pack/        # CC0 панели и UI-звуки (Kenney)
├── scenes/
│   ├── main_hub.tscn       # Хаб с картой Tier 1–9 и прогрессом
│   ├── lesson_view.tscn    # Экран урока + песочница + CodeEdit
│   └── demos/              # 10 отдельных интерактивных сцен
├── scripts/
│   ├── course_data.gd      # Программа курса, сохранения, проверка кода
│   ├── ui_theme.gd         # Палитра и стили интерфейса
│   └── demos/              # Логика каждой песочницы
├── ROADMAP.md
└── project.godot
```

## Ассеты и лицензия

Спрайты, тайлы и звуки интерфейса взяты из бесплатных наборов [Kenney](https://kenney.nl/assets) (*Tiny Dungeon* и *UI Pack*), лицензия **CC0 1.0**.
