# Godot 4 工程避坑指南（GODOT.md）

> **阅读对象**：本文件主要给 AI 编码助手读取，用于防止 Godot 3 语法幻觉、`.tscn` 场景损坏和导出踩坑；业余爱好者用户无需阅读。

---

## 一、 Godot 版本与核心红线

1. **只用 GDScript（Godot 4.x）**：最低与推荐基线统一为 **Godot 4.3+**（与 `starter/project.godot` 的 `config/features` 对齐，完整支持 `--quit-after` 冒烟与单线程 Web 导出；不可假设 4.0/4.1 具备相同 CLI 参数）。
2. **严禁 Godot 3 旧语法（禁用清单）**：

| Godot 3 禁用写法 | Godot 4 正确写法 |
| :--- | :--- |
| `yield(node, "signal")` / `yield(get_tree().create_timer(1.0), "timeout")` | `await node.signal` / `await get_tree().create_timer(1.0).timeout` |
| `export var speed = 100` / `onready var sprite = $Sprite` | `@export var speed: float = 100.0` / `@onready var sprite: Sprite2D = $Sprite2D` |
| `var hp setget set_hp, get_hp` | `var hp: int: set(v): ... get: ...` |
| `emit_signal("died", score)` | `died.emit(score)` |
| `btn.connect("pressed", self, "_on_btn_pressed")` | `btn.pressed.connect(_on_btn_pressed)` |
| `KinematicBody2D` / `KinematicBody` | `CharacterBody2D` / `CharacterBody3D` |
| `move_and_slide(vel, Vector2.UP)` | 先赋值 `velocity = ...`，再无参调用 `move_and_slide()` |
| `TileMap`（4.3+ 已弃用） | `TileMapLayer` |
| `File` / `Directory` / `OS.window_size` | `FileAccess` / `DirAccess` / `DisplayServer.window_get_size()` |
| `rand_range(a, b)` / `randomize()` | `randf_range(a, b)` / `randi_range(a, b)`（或独立 `RandomNumberGenerator` 实例） |

3. **强制静态类型**：所有变量、函数参数与返回值均写明类型（如 `func take_damage(amount: int) -> void:`），配合 `project.godot` 的类型告警配置提前暴露拼写与接口错误。

---

## 二、 `.tscn` 场景文件与 `uid://` 安全红线

1. **绝不凭空编造 `uid://`**：只有从仓库已有文件中原样复制时才写 `uid://`；AI 新建 `.gd` 或 `.tscn` 时不要手编假 UID。
2. **动态物体用代码生成，固定骨架留在 `.tscn`**：
   - 玩家、敌人、子弹、掉落物、道具网格等动态或重复节点，优先在 GDScript 中用 `Node.new()` 或 `PackedScene.instantiate()` 动态组装（`add_child()`）。
   - 注意区分：**运行时 `add_child()` 不会保存到 `.tscn` 中**；若确实需要通过脚本或 `godot-mcp` 修改持久化的 `.tscn`，必须设置 `node.owner = scene_root` 并重新打包保存，且**修改前必须确认 Godot 编辑器没有未保存的该场景**（防保存覆盖冲突）。
3. **节点引用稳健性**：优先使用场景唯一名 `%NodeName` 或显式 `@onready`，避免脆弱的 `../../../Node` 深层相对路径。
4. **信号向上传，方法向下调**：子节点通过 `signal` 通知父节点/全局状态，父节点直接调用子节点方法；禁止子节点反向硬编码操作父节点内部成员。

---

## 三、 唯一调参来源与状态安全

1. **双文件调参模式（防默认值与 Inspector 互相覆盖）**：
   - `data/game_tuning.gd`：继承 `Resource`（`class_name GameTuning`），只定义字段类型、`@export_range` 滑块范围和 `##` 中文文档注释（供 Inspector 悬停提示）。
   - `data/game_tuning.tres`：保存实际生效的参数实例。玩法代码统一 `preload("res://data/game_tuning.tres")` 读取；无论用户在 Inspector 调参还是 AI 用自然语言改数，都改这同一份 `.tres`。
2. **暂停与复位纪律**：
   - 暂停界面节点必须设置 `process_mode = Node.PROCESS_MODE_ALWAYS`（或 `WHEN_PAUSED`），否则暂停后按钮点不动。
   - 任何时候点“重开”或“返回主菜单”，必须显式执行 `get_tree().paused = false` 并重置 `GameState` 局内变量。
3. **体检模式隔离**：
   - 命令行带 `--test-smoke` 时，禁用任何写入 `user://` 真实存档/设置的逻辑，防止自动化检查覆盖玩家自己的最高分或音量配置。
   - 任何替换主场景的玩法场景都须在 `GameState.is_smoke_test` 为真且初始化完成后打印一行以 `[SMOKE_OK]` 开头的日志。Step 3 以主菜单作为入口时，主菜单在体检模式下会自动执行一次“开始游戏”，体检仍要求玩法场景自己打印标记。

---

## 四、 2D 实战规范与 3D 扩展预留

### 1. 2D 规范（当前默认）
- **像素画项目**：在 `project.godot` 设置 `rendering/textures/canvas_textures/default_texture_filter=0`（`Nearest`），窗口缩放 `stretch/mode="viewport"`、`stretch/aspect="keep"`；非像素矢量/卡通项目保持线性过滤，不强行切 `Nearest`。
- **帧率无关**：移动与计时一律乘以 `delta`，物理移动放在 `_physics_process(delta)`。

### 2. 3D 扩展预留规范（当 Step 0 选 3D 时启用）
- **切 3D 不是只换根节点**：必须同时补齐有效视角的 `Camera3D`、基础光源（`DirectionalLight3D` + `WorldEnvironment`）、可见几何体（`MeshInstance3D` + `CollisionShape3D`）以及 3D 空间坐标系（`Vector3`、`-Z` 前向）下的移动与生成逻辑。
- **模型导入**：3D 外部模型统一使用 `.glb` / `.gltf`（如来自 Kenney 3D 或 Poly Haven）。
- **Web 导出限制**：3D 游戏若目标包含网页版，**必须使用 `Compatibility` 渲染器**，不可使用 `Forward+`。

---

## 五、 导出与发布注意事项

1. **Windows 导出**：Godot 首次导出需在编辑器安装对应版本的 Export Templates；若未勾选 `Embed PCK`，必须连同 `.exe` 和 `.pck` 一起打包发送。
2. **网页（Web）导出**：
   - 必须使用 `Compatibility` 渲染器；
   - Godot 4.3+ 支持关闭线程支持（Single-threaded Web Export），无需配置复杂的 COOP/COEP 跨源隔离响应头，适合 itch.io 或普通静态托管；
   - 不可直接双击本地 `.html` 运行，试玩时必须用本地 HTTP 服务（例如在导出目录运行 `python -m http.server 8080` 后访问 `http://localhost:8080`）。
3. **引擎许可声明**：按 Godot 官方许可要求，发布游戏时必须在说明文档或“关于/制作人员”页面保留 Godot 引擎版权声明或官方许可链接（`https://godotengine.org/license/`）。
4. **骨架 MIT 许可声明**：导出并分发基于本骨架的游戏时，须随发布包一并保留根目录 `LICENSE` 中的 MIT 版权和许可声明。

---

## 六、 多 AI 协作与 Worker 资源边界（`gamedev-llms` 专用）

当项目开启后台多 AI 协作（详见 `WORKFLOW.md` 附录）时，除遵守上文全部 Godot 4 工程红线外，还须严格执行以下资源与隔离边界：

1. **Worker 文件权限表（白名单外默认禁止）**：

| 文件 / 目录 | Worker 权限 | 原因 |
| :--- | :--- | :--- |
| 独立纯逻辑 `.gd`、算法、独立敌人行为脚本（不依赖未定型节点树） | 可按交接单白名单修改 | 边界清晰，易于隔离验证 |
| 独立回归/玩法校验脚本 | 可按交接单白名单修改 | 可在隔离目录复现与验证 |
| 文档、玩法建议、素材清单 | 仅返回草稿 | 正式 `docs/` 由 Lead 核实写入 |
| `.tscn`、`.tres` | **默认禁止** | 节点树、信号、资源与编辑器状态极易冲突 |
| `starter/data/game_tuning.gd` / `.tres` | **Lead 专管** | 保持单一调参源，防止字段与数值脱节 |
| `starter/project.godot`、`starter/autoload/` | **Lead 专管** | 涉及主入口、输入映射、全局状态与存档 |
| `starter/tools/verify.ps1`、`check_all.gd` | **Lead 专管** | 禁止执行者修改体检标准凑绿 |
| `*.uid`、`*.import` | 严禁手编或随意覆盖 | 须以 Godot 引擎生成结果为准并由 Lead 核对 |
| `.godot/` | 各 worktree 独立生成，严禁共享或提交 | 引擎导入与编辑器缓存 |
| `PROJECT_STATE.md`、正式 `docs/`、Git 提交 | **Lead 专管** | 保持单写者与三态存档可信 |

2. **编辑器未保存修改保护**：若用户正在 Godot 编辑器中打开并修改某个 `.tscn` 或 `.tres`（尤其是 `game_tuning.tres`），AI 写入共享文件或执行回档前必须先提醒用户按 `Ctrl+S` 保存并确认磁盘状态，避免 Godot 重新加载覆盖玩家改动。
3. **`user://` 真实存档隔离与备份保护**：`GameState.gd` 读写 `user://save_data.cfg`，不同 worktree 若使用相同 `config/name` 会指向同一份玩家存档目录，且 Git 回档无法恢复 `user://`。Worker 仅允许运行带 `--test-smoke` 或确认不触碰 `user://` 的校验；涉及真实存档读写或旧存档兼容的专项验证一律由 Lead 串行执行，且**运行前必须先备份玩家现有 `user://save_data.cfg`（或临时隔离配置路径），测试结束后还原原存档**。
4. **Worktree 目录位置红线**：严禁在 `starter/` 目录内部创建 worktree（否则 Godot 会将其扫描为项目子资源导致重复导入与类冲突）；隔离目录仅允许放在仓库外 `../<repo>-wt/` 或仓库根目录 `.worktrees/`。
5. **起步示例边界**：`starter/scenes/game/game_demo.gd` 已预加载暂停与结算场景；Step 2 期间允许保留既有骨架能力，但严禁在核心色块玩法获用户确认前主动扩展商店、复杂菜单或全套美术。
