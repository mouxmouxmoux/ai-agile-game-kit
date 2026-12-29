extends Control
## 主菜单（Step 3 接入）。
## 提供开始游戏、音量调整与退出功能。

const GAME_SCENE_PATH: String = "res://scenes/game/game_demo.tscn"

var _settings_panel: PanelContainer


func _ready() -> void:
	GameState.set_paused(false)
	_build_ui()
	if GameState.is_smoke_test:
		print("[SMOKE_OK] main_menu ready")
		_on_start_pressed.call_deferred()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.1, 0.16, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(320, 0)
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)

	var title := Label.new()
	title.text = ProjectSettings.get_setting("application/config/name", "我的小游戏")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	vbox.add_child(title)

	var best_label := Label.new()
	best_label.text = "最高分：%d" % GameState.best_score
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(best_label)

	var start_btn := Button.new()
	start_btn.text = "开始游戏"
	start_btn.pressed.connect(_on_start_pressed)
	vbox.add_child(start_btn)

	var settings_btn := Button.new()
	settings_btn.text = "音量设置"
	settings_btn.pressed.connect(_on_settings_pressed)
	vbox.add_child(settings_btn)

	var quit_btn := Button.new()
	quit_btn.text = "退出游戏"
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)

	_build_settings_panel()


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.visible = false
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.custom_minimum_size = Vector2(360, 220)
	_settings_panel.offset_left = -180
	_settings_panel.offset_top = -110
	_settings_panel.offset_right = 180
	_settings_panel.offset_bottom = 110
	add_child(_settings_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_settings_panel.add_child(vbox)

	var heading := Label.new()
	heading.text = "音量设置"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(heading)

	var bgm_label := Label.new()
	bgm_label.text = "背景音乐"
	vbox.add_child(bgm_label)

	var bgm_slider := HSlider.new()
	bgm_slider.min_value = 0.0
	bgm_slider.max_value = 1.0
	bgm_slider.step = 0.05
	bgm_slider.value = AudioManager.bgm_volume
	bgm_slider.value_changed.connect(AudioManager.set_bgm_volume)
	vbox.add_child(bgm_slider)

	var sfx_label := Label.new()
	sfx_label.text = "游戏音效"
	vbox.add_child(sfx_label)

	var sfx_slider := HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	sfx_slider.value = AudioManager.sfx_volume
	sfx_slider.value_changed.connect(AudioManager.set_sfx_volume)
	vbox.add_child(sfx_slider)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.pressed.connect(func() -> void: _settings_panel.visible = false)
	vbox.add_child(close_btn)


func _on_start_pressed() -> void:
	GameState.reset_run()
	get_tree().change_scene_to_file(GAME_SCENE_PATH)


func _on_settings_pressed() -> void:
	_settings_panel.visible = true


func _on_quit_pressed() -> void:
	get_tree().quit()
