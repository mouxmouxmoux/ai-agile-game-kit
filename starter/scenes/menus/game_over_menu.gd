extends Control
## 结算弹窗（显示得分与最高分，支持再来一局或返回主菜单）。

const MAIN_MENU_PATH: String = "res://scenes/menus/main_menu.tscn"

var _score_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	GameState.game_over_triggered.connect(_on_game_over)


func _build_ui() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 0)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "本局结束！"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	vbox.add_child(title)

	_score_label = Label.new()
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_score_label)

	var replay_btn := Button.new()
	replay_btn.text = "再来一局"
	replay_btn.pressed.connect(_on_replay_pressed)
	vbox.add_child(replay_btn)

	var menu_btn := Button.new()
	menu_btn.text = "返回主菜单"
	menu_btn.pressed.connect(_on_menu_pressed)
	vbox.add_child(menu_btn)


func _on_game_over(final_score: int) -> void:
	_score_label.text = "本局得分：%d  |  最高分：%d" % [final_score, GameState.best_score]
	visible = true


func _on_replay_pressed() -> void:
	visible = false
	GameState.reset_run()
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	visible = false
	GameState.reset_run()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
