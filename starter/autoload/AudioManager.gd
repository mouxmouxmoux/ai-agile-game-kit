extends Node
## 极简全局音频管理器（Autoload）。
## 负责统一管理背景音乐与音效的音量及播放。

var bgm_volume: float = 0.8
var sfx_volume: float = 0.8

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_sfx_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	add_child(_sfx_player)
	apply_volumes()


func set_bgm_volume(value: float) -> void:
	bgm_volume = clampf(value, 0.0, 1.0)
	apply_volumes()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	apply_volumes()


func apply_volumes() -> void:
	if _bgm_player:
		_bgm_player.volume_db = -80.0 if bgm_volume <= 0.01 else linear_to_db(bgm_volume)
	if _sfx_player:
		_sfx_player.volume_db = -80.0 if sfx_volume <= 0.01 else linear_to_db(sfx_volume)


func play_bgm(stream: AudioStream) -> void:
	if stream == null:
		return
	if _bgm_player.stream == stream and _bgm_player.playing:
		return
	_bgm_player.stream = stream
	_bgm_player.play()


func stop_bgm() -> void:
	if _bgm_player:
		_bgm_player.stop()


func play_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	_sfx_player.stream = stream
	_sfx_player.play()
