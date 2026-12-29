extends Node
## 全局游戏状态（Autoload）。
## 负责管理分数、最高分、暂停复位与体检模式隔离。

signal score_changed(new_score: int)
signal game_over_triggered(final_score: int)

const SAVE_PATH: String = "user://save_data.cfg"
const MAIN_MENU_PATH: String = "res://scenes/menus/main_menu.tscn"

var score: int = 0
var best_score: int = 0
var is_game_over: bool = false
var is_smoke_test: bool = false
var _load_failed: bool = false


func _ready() -> void:
	is_smoke_test = "--test-smoke" in OS.get_cmdline_user_args()
	if not is_smoke_test:
		load_best_score()


func reset_run() -> void:
	get_tree().paused = false
	score = 0
	is_game_over = false
	score_changed.emit(score)


func add_score(points: int = 1) -> void:
	if is_game_over:
		return
	score += points
	if score > best_score:
		best_score = score
	score_changed.emit(score)


func trigger_game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	if not is_smoke_test:
		save_best_score()
	game_over_triggered.emit(score)


func set_paused(paused: bool) -> void:
	get_tree().paused = paused


func has_main_menu() -> bool:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene", "")
	if main_scene.begins_with("uid://"):
		var scene_id: int = ResourceUID.text_to_id(main_scene)
		if ResourceUID.has_id(scene_id):
			main_scene = ResourceUID.get_id_path(scene_id)
	return main_scene == MAIN_MENU_PATH


func save_best_score() -> void:
	if is_smoke_test or _load_failed:
		return
	var config: ConfigFile = ConfigFile.new()
	config.set_value("progress", "best_score", best_score)
	var save_error: Error = config.save(SAVE_PATH)
	if save_error != OK:
		push_warning("无法保存最高分（%s）：%s" % [SAVE_PATH, error_string(save_error)])


func load_best_score() -> void:
	if is_smoke_test:
		return
	var config: ConfigFile = ConfigFile.new()
	var load_error: Error = config.load(SAVE_PATH)
	_load_failed = load_error != OK and load_error != ERR_FILE_NOT_FOUND
	if load_error == OK:
		best_score = int(config.get_value("progress", "best_score", 0))
	elif _load_failed:
		push_warning("无法读取最高分，本次运行将保留原存档（%s）：%s" % [SAVE_PATH, error_string(load_error)])
