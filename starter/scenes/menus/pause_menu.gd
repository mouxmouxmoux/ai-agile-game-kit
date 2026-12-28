extends Control
## 暂停菜单（process_mode = PROCESS_MODE_ALWAYS）。
## 按 Esc 切换暂停；离开时确保复位暂停状态。

const MAIN_MENU_PATH: String = "res://scenes/menus/main_menu.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_game_over:
		return
	if event.is_action_pressed("pause"):
		var next_paused := not get_tree().paused
		GameState.set_paused(next_paused)
		visible = next_paused
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.55)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(320, 0)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "游戏已暂停"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	vbox.add_child(title)

	var resume_btn := Button.new()
	resume_btn.text = "继续游戏"
	resume_btn.pressed.connect(_on_resume_pressed)
	vbox.add_child(resume_btn)

	var restart_btn := Button.new()
	restart_btn.text = "重新开始"
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)

	var menu_btn := Button.new()
	menu_btn.text = "返回主菜单"
	menu_btn.pressed.connect(_on_menu_pressed)
	vbox.add_child(menu_btn)


func _on_resume_pressed() -> void:
	visible = false
	GameState.set_paused(false)


func _on_restart_pressed() -> void:
	visible = false
	GameState.reset_run()
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	visible = false
	GameState.reset_run()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
