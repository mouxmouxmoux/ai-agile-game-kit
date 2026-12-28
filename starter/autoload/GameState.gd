extends Node
## 全局游戏状态（Autoload）。
## 负责管理分数、最高分、暂停复位与体检模式隔离。

signal score_changed(new_score: int)
signal game_over_triggered(final_score: int)

const SAVE_PATH: String = "user://save_data.cfg"

var score: int = 0
var best_score: int = 0
var is_game_over: bool = false
var is_smoke_test: bool = false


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


func save_best_score() -> void:
	if is_smoke_test:
		return
	var config := ConfigFile.new()
	config.set_value("progress", "best_score", best_score)
	config.save(SAVE_PATH)


func load_best_score() -> void:
	if is_smoke_test:
		return
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_score = int(config.get_value("progress", "best_score", 0))
