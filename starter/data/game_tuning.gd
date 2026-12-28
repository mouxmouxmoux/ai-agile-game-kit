class_name GameTuning
extends Resource
## 【制作人调参面板】
## 所有关键手感与玩法数值都在这里定义；实际生效的数值保存在 data/game_tuning.tres。
## 无论你在右侧属性面板拖动滑块，还是让 AI 帮你改，都修改同一份 .tres 文件。

## 主角移动速度（像素/秒）
@export_range(50.0, 1000.0, 10.0) var player_speed: float = 360.0

## 过关目标分数（达到后弹出结算画面）
@export_range(1, 100, 1) var target_score: int = 5

## 主角方块颜色
@export var player_color: Color = Color(0.25, 0.65, 1.0, 1.0)

## 目标方块颜色
@export var target_color: Color = Color(1.0, 0.85, 0.2, 1.0)
