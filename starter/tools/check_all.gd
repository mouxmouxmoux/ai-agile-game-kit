extends SceneTree
## 全量资源/脚本/场景检查脚本。
## 用法：godot --headless --path <starter> -s res://tools/check_all.gd

const SKIP_DIRS: PackedStringArray = [".godot", "tools", "addons", ".git", "build", "export"]


func _initialize() -> void:
	print("[CHECK_ALL] 开始全量脚本与场景检查...")
	var files: PackedStringArray = []
	if not _collect_files("res://", files):
		quit(1)
		return
	var checked_count: int = 0
	var error_count: int = 0

	for path: String in files:
		if path.ends_with(".gd") or path.ends_with(".tscn") or path.ends_with(".tres"):
			checked_count += 1
			var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			if res == null:
				printerr("[CHECK_FAIL] 无法加载资源: ", path)
				error_count += 1
			elif path.ends_with(".tscn"):
				# 交给引擎加载场景依赖。脱离场景树实例化，不触发 _ready()。
				var scene: PackedScene = res as PackedScene
				var instance: Node = null
				if scene != null and scene.can_instantiate():
					instance = scene.instantiate()
				if instance == null:
					printerr("[CHECK_FAIL] 无法实例化场景: ", path)
					error_count += 1
				else:
					instance.free()

	if checked_count == 0:
		printerr("[CHECK_FAIL] 没有找到需要检查的脚本、场景或资源。")
		error_count += 1
	print("[CHECK_ALL] 已检查文件数: ", checked_count, " | 失败数: ", error_count)
	if error_count > 0:
		quit(1)
	else:
		quit(0)


func _collect_files(dir_path: String, files: PackedStringArray) -> bool:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		printerr("[CHECK_FAIL] 无法打开目录: ", dir_path)
		return false

	if dir.list_dir_begin() != OK:
		printerr("[CHECK_FAIL] 无法列出目录: ", dir_path)
		return false

	var complete: bool = true
	var name: String = dir.get_next()
	while name != "":
		if not name.begins_with("."):
			var full_path: String = dir_path.path_join(name)
			if dir.current_is_dir():
				if name not in SKIP_DIRS and not dir.is_link(name):
					if not _collect_files(full_path, files):
						complete = false
			else:
				files.append(full_path)
		name = dir.get_next()
	dir.list_dir_end()
	return complete
