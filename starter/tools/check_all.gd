extends SceneTree
## 全量资源/脚本/场景检查脚本。
## 用法：godot --headless --path <starter> -s res://tools/check_all.gd

const SKIP_DIRS: PackedStringArray = [".godot", "tools", "addons", ".git", "build", "export"]


func _initialize() -> void:
	print("[CHECK_ALL] 开始全量脚本与场景检查...")
	var files: PackedStringArray = _collect_files("res://")
	var checked_count: int = 0
	var error_count: int = 0

	for path in files:
		if path.ends_with(".gd") or path.ends_with(".tscn") or path.ends_with(".tres"):
			checked_count += 1
			var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			if res == null:
				printerr("[CHECK_FAIL] 无法加载资源: ", path)
				error_count += 1

	print("[CHECK_ALL] 已检查文件数: ", checked_count, " | 失败数: ", error_count)
	if error_count > 0:
		quit(1)
	else:
		quit(0)


func _collect_files(dir_path: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		printerr("[CHECK_FAIL] 无法打开目录: ", dir_path)
		return result

	dir.list_dir_begin()
	var name: String = dir.get_next()
	while name != "":
		if not name.begins_with("."):
			var full_path: String = dir_path.path_join(name)
			if dir.current_is_dir():
				if not (name in SKIP_DIRS):
					result.append_array(_collect_files(full_path))
			else:
				result.append(full_path)
		name = dir.get_next()
	dir.list_dir_end()
	return result
