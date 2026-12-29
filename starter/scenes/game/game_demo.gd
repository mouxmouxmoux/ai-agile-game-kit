extends Node2D
## 【默认 2D 灰盒示例】
## 打开 Godot 按 F5 即可游玩：方向键/WASD 移动蓝色方块碰黄色目标加分，Esc 暂停。
## Step 2 开发你的游戏时，AI 会在此基础上替换为你的核心玩法。

const TUNING: GameTuning = preload("res://data/game_tuning.tres")
const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/menus/pause_menu.tscn")
const GAME_OVER_SCENE: PackedScene = preload("res://scenes/menus/game_over_menu.tscn")

const PLAYER_SIZE: Vector2 = Vector2(44.0, 44.0)
const TARGET_SIZE: Vector2 = Vector2(30.0, 30.0)
const ARENA_SIZE: Vector2 = Vector2(1280.0, 720.0)

var _player: ColorRect
var _target: ColorRect
var _hud_label: Label
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	GameState.reset_run()
	if GameState.is_smoke_test:
		_rng.seed = 42
	else:
		_rng.randomize()

	_setup_stage()
	_setup_ui()
	_respawn_target()
	GameState.score_changed.connect(_on_score_changed)
	_on_score_changed(GameState.score)

	if GameState.is_smoke_test:
		print("[SMOKE_OK] game_demo ready | speed=", TUNING.player_speed, " target=", TUNING.target_score)


func _setup_stage() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.16, 1.0)
	bg.size = ARENA_SIZE
	add_child(bg)

	_target = ColorRect.new()
	_target.color = TUNING.target_color
	_target.size = TARGET_SIZE
	add_child(_target)

	_player = ColorRect.new()
	_player.color = TUNING.player_color
	_player.size = PLAYER_SIZE
	_player.position = (ARENA_SIZE - PLAYER_SIZE) * 0.5
	add_child(_player)


func _setup_ui() -> void:
	var ui_layer := CanvasLayer.new()
	add_child(ui_layer)

	_hud_label = Label.new()
	_hud_label.position = Vector2(24.0, 20.0)
	_hud_label.add_theme_font_size_override("font_size", 24)
	ui_layer.add_child(_hud_label)

	var hint := Label.new()
	hint.text = "WASD / 方向键移动  |  Esc 暂停"
	hint.position = Vector2(24.0, 54.0)
	hint.modulate = Color(0.75, 0.8, 0.9, 0.85)
	ui_layer.add_child(hint)

	ui_layer.add_child(PAUSE_MENU_SCENE.instantiate())
	ui_layer.add_child(GAME_OVER_SCENE.instantiate())


func _physics_process(delta: float) -> void:
	if GameState.is_game_over or get_tree().paused:
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		_player.position += dir * TUNING.player_speed * delta
		_player.position.x = clampf(_player.position.x, 0.0, ARENA_SIZE.x - PLAYER_SIZE.x)
		_player.position.y = clampf(_player.position.y, 0.0, ARENA_SIZE.y - PLAYER_SIZE.y)

	var player_rect := Rect2(_player.position, PLAYER_SIZE)
	var target_rect := Rect2(_target.position, TARGET_SIZE)
	if player_rect.intersects(target_rect):
		GameState.add_score(1)
		if GameState.score >= TUNING.target_score:
			GameState.trigger_game_over()
		else:
			_respawn_target()


func _respawn_target() -> void:
	var margin: float = 80.0
	var right_edge: float = ARENA_SIZE.x - margin - TARGET_SIZE.x
	var spawn: Vector2 = Vector2(
		_rng.randf_range(margin, right_edge),
		_rng.randf_range(margin, ARENA_SIZE.y - margin - TARGET_SIZE.y)
	)
	var player_rect: Rect2 = Rect2(_player.position, PLAYER_SIZE)
	if player_rect.intersects(Rect2(spawn, TARGET_SIZE)):
		# 放到离玩家更远的一侧，避免随机重试仍然重叠。
		spawn.x = right_edge if _player.position.x < ARENA_SIZE.x * 0.5 else margin
	_target.position = spawn


func _on_score_changed(new_score: int) -> void:
	if _hud_label:
		_hud_label.text = "得分：%d / %d" % [new_score, TUNING.target_score]
