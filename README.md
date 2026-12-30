# AI-Agile GameDev Kit（零基础 Godot 独立小游戏版）

> 一套专为**不会编程、也不熟悉 Godot 编辑器**的个人业余爱好者设计的 AI 协作模板库 + 开箱即用起步骨架。**AI 当主程，你当游戏导演。**
>
> 如需支持多模型/子代理后台只读把关的版本，请切换至 `gamedev-llms` 分支。

---

## 一、 为什么用这套模板？

很多业余朋友用 AI 做游戏容易踩三个坑：一上来就让 AI “做个开放世界”，结果写出几千行跑不起来的代码；AI 改着改着把原来的玩法改坏了却回不去；对着满屏英文的 Godot 编辑器不知道点哪里。

这套模板只解决这三件事：
1. **清晰的五步引导**：`开局定调` → `点子一页纸` → `先用色块跑通玩法` → `接上菜单音效素材` → `调手感与打包`。不讲专业术语，每一步都知道能看到什么、试玩什么。
2. **开箱即玩的起步骨架（`starter/`）**：自带主菜单、暂停、音量设置、结算界面、带中文说明的调参面板，以及后台自动体检脚本。
3. **自动体检 + 安全存档**：AI 每次改完代码先自己在后台检查不报错再叫你按 **F5** 试玩；你点头满意就自动存一个 Git 存档点，改乱了随时一句退回上一版。

---

## 二、 3 分钟开局指南

### 第 1 步：准备工具
1. **安装 Godot 4（推荐 4.3 或以上版本，标准版即可，不需要 .NET 版）**：去 [Godot 官网](https://godotengine.org/download/) 下载解压即可使用，无需安装。
2. **获取游戏版模板**。装有 Git 时，在你准备放游戏的文件夹里运行：

   ```powershell
   git clone https://github.com/mouxmouxmoux/ai-agile-game-kit.git
   ```

   也可以在 GitHub 仓库页面点 **Code → Download ZIP** 后解压，再请 AI 在解压目录用 `git init -b main` 建立本地存档，并协助存下起始版本。
3. **打开模板目录**。用你惯用的 AI 编程工具打开克隆或解压出来的文件夹。

### 第 2 步：让 AI 带你完成 Step 0
在 AI 对话框发送：
> **“读取 AGENTS.md 和 PROJECT_STATE.md，带我从零开始做游戏（Step 0）。”**

回答 4 个小问题，确定做什么游戏、选 2D 还是 3D、做多大、发到哪里。然后由 AI 检查 Godot、把项目改成你的游戏名（让它有自己的存档目录），并运行完整体检。

### 第 3 步：体检通过后试玩示例
1. 打开 Godot 项目管理器，点击 **“导入（Import）”**，选择 `starter/project.godot` 后点击 **“导入并编辑”**。
2. 进入编辑器后按 **F5**，用方向键或 **WASD** 移动蓝色方块去碰黄色目标。
3. 碰够目标后点 **“再来一局”**，把移动、加分和重开的结果告诉 AI。

> **Windows 提示**：如果 AI 运行 `verify.ps1` 时遇到 PowerShell 执行策略拦截，只需让 AI 使用 `powershell -ExecutionPolicy Bypass -File starter/tools/verify.ps1` 即可，无需改动系统安全设置。

---

## 三、 高频大白话口令速查（直接复制）

| 你想做什么 | 直接发送给 AI |
| :--- | :--- |
| **开局做新游戏** | `读取 AGENTS.md 和 PROJECT_STATE.md，带我从零开始做游戏（Step 0）。` |
| **换天/新对话继续** | `读取 PROJECT_STATE.md，汇报现在做到哪一步了，我们继续。` |
| **做好了想试试** | `先帮我体检一下，没报错我就按 F5 试玩。` |
| **提试玩意见** | `刚才玩了一下：移动太慢了 / 跳起来有点飘 / 碰到敌人没反应，帮我改一下。` |
| **觉得不错存个档** | `这版试玩没问题，帮我存个档并记为可玩版本。` |
| **改乱了想反悔** | `刚才改乱了，保留我刚刚调的数值，帮我安全退回上一个能玩的版本。` |
| **换上好看的素材** | `核心玩法差不多了，带我进入 Step 3，接上菜单、音效和免费素材。` |
| **准备发给朋友玩** | `带我进入 Step 4，把游戏导出成 Windows 版（或网页版）。` |

回档前，**请先在 Godot 编辑器按 Ctrl+S 保存当前界面（或确认没有未保存修改）**。Git 只能备份磁盘上已经保存的内容。AI 会先用 `git stash push -u -m "backup-before-rollback"` 暂存当前改动，再恢复到你最近确认好玩的版本。随后 AI 会从备份取回最新的 `PROJECT_STATE.md`，并按你的要求取回 `starter/data/game_tuning.tres`，最后在看板记下恢复到了哪版、备份在哪。

---

## 四、 免费素材与音效工具推荐（代替复杂设计软件）

小游戏不需要自己从零画图写曲，推荐直接用这些合法免费（CC0 公共领域，可商用无需署名）的资源：

- **2D / 3D 美术与 UI 图标**：[Kenney.nl](https://kenney.nl/assets)（数万个高质量免费素材包，风格统一，直接拖进 `starter/assets/` 就能用）。
- **3D 材质 / 天空盒 / 模型**：[Poly Haven](https://polyhaven.com/)（全站 CC0）。
- **复古音效一键生成**：[ChipTone](https://sfbgames.itch.io/chiptone) 或 [jsfxr](https://sfxr.me/)（网页打开，点几下按钮就能生成跳跃、金币、爆炸、激光音效并下载 `.wav`）。
- **可选 AI 辅助（等你熟练后再按需折腾）**：如果需要 AI 直接操作 Godot 编辑器，可配置 `Coding-Solo/godot-mcp`；如果需要 AI 生成像素画，可了解 PixelLab MCP。**首次做游戏完全不需要配置任何 MCP。**

---

## 五、 文件结构一览

```text
ai-agile-game-kit/
├── README.md                 # 本使用指南（给你看）
├── AGENTS.md                 # AI 协作准则（AI 当主程的规矩）
├── CLAUDE.md                 # Claude Code 入口（指向 AGENTS.md）
├── WORKFLOW.md               # Step 0 ~ Step 4 引导式开发手册
├── PROJECT_STATE.md          # 游戏进度看板与安全存档记录
├── GODOT.md                  # Godot 4 避坑指南（给 AI 看，你不用管）
├── templates/                # 3 份精简游戏文档模板（点子一页纸 / 计划 / 发布核对）
└── starter/                  # 开箱即玩的 Godot 4 起步骨架 + 自动体检脚本
```

---

## 六、 版权与开源协议

- **版权所有**：Copyright © 2026 [mouxmouxmoux](https://github.com/mouxmouxmoux/ai-agile-game-kit)
- **开源协议**：本项目基于 [MIT License](./LICENSE) 开源。你可以自由地使用、修改并用于你自己的个人或商业独立游戏项目。分发基于本骨架的游戏时，请一并附上根目录的 `LICENSE`。
