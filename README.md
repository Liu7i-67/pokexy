# 灵兽行记

使用 Godot 4.7.1 和 GDScript 制作的单机横屏动作试玩版。你扮演焰灵，在枫溪古道、暮云山门和月下灵台挑战三组敌人。每关有两波小怪和一场玄岩王战斗。第二关首领战开始出现地面火柱，第三关全程有落雷预警。场景、角色和音效均为本项目原创。

## 0.2.0 主角改版

焰灵是一只生活在枫溪的火系灯尾狸。圆耳、白眉、眼罩和蓬松的环尾取自小熊猫。为便于在横屏战斗中判断方向，红巾与尾巴位于身后，提灯杖指向前方。角色用尾火替旅人点灯，也能把火星引到杖头。点左上角头像打开灵兽志，关闭后继续战斗。

尾巴的四圈亮纹分别代表 25 点灵力。施放炎弹消耗一圈，攻击命中与自然恢复会让尾纹重新亮起。技能冷却时间由按钮显示。此次只调整角色呈现与操作界面，沿用原有的存档、战斗数值和伤害判定。

- `art/poses.png` 包含 31 帧身体动作，每格 500 × 320，横向 5 格。帧 0 至 4 是待机和眨眼，5 至 12 是疾跑，13 至 18 是腾空、下落、闪避、受击、施法和召唤，19 至 30 是三段普攻。
- `art/tails.png` 横向 5 格，依次是零至四圈亮纹。尾巴和身体分别绘制。
- 在项目根目录执行 `python tools/hero.py` 重绘主角，`python tools/buttons.py` 重绘按钮，`python tools/folio.py` 生成角色设定图。依赖见文末。

## 开始游玩

- Android 设备可安装随附的调试包 `build/LingShou.apk`。最低 API 24，包含 arm64-v8a、armeabi-v7a、x86_64。建议使用支持 OpenGL ES 3 的手机。
- 使用 Godot 导入 `project.godot`，等素材导入完毕后按 F5。游戏直接进入第一波，移动或出招前敌人会原地等待。
- 右上角暂停可以强化、切换伙伴、选择已解锁的关卡或关闭音效。点关卡名会从该关第一波重开。

| 动作 | 手机 | 键盘 |
| --- | --- | --- |
| 移动 | 左侧摇杆 | A / D 或左右方向键 |
| 三段连击 | 长按普攻 | 按住 J |
| 二段跳 | 跳跃，空中可再点一次 | K 或空格 |
| 闪避 | 选择方向后按闪避 | L 或 Shift |
| 炎弹 | 点火焰图标，消耗 25 灵力 | U |
| 伙伴技能 | 点召唤图标 | I |
| 暂停与继续 | 右上角暂停，菜单内继续 | Esc 或 P |

炎弹自动瞄准最近的目标，可穿透一排敌人。试着跳起来追击夜翼蝠。首领冲撞前会显示红色范围，地面震击可以跳过，火柱和落雷需要提前离开预警位置。

首次击败某种精灵就能结契，第一位伙伴会自动出战。青芽兽回血，夜翼蝠擅长群攻，玄岩王能提供 4 秒护盾。三种召唤均会对全场敌人造成伤害。强化最多升到 10 级。

暂停、切换关卡、强化和战斗结算时保存进度至 `user://journey.cfg`。记录关卡、伙伴、灵币、强化等级及音效选项。重新启动从所选关卡第一波开始。

## 开发和验证

在项目根目录执行以下命令。将 godot 换成本机 Godot 4.7.1 可执行文件的路径。

```powershell
godot --headless --import
godot --headless --script tests/regression.gd
godot --resolution 1440x810 --script tests/preview.gd
godot --headless --export-debug Android build/LingShou.apk
```

Android 导出需要配套的导出模板、JDK 和 Android SDK。本次使用 JDK 17、Android SDK 36 和默认调试签名。上架前需要配置自己的正式签名。

- `src/battle.gd` 管理战斗、伙伴、奖励、波次和角色成长。
- `src/game.gd` 负责触控、键鼠、界面、绘制、音效及存档。
- `tests/regression.gd` 验证三指触控、二段跳、闪避、失败结算、伙伴收集和三种屏幕宽度下的通关。
- `tests/demo.gd` 驱动演示录像，使用自动输入并跳转至第三关首领战。可运行 `godot --fixed-fps 30 --write-movie build/demo.avi --quit-after 1100 --script tests/demo.gd`。
- `tools/` 包含可选的原画和音效生成脚本。已包含生成好的资源，游戏运行无需 Python。重绘时在根目录用安装了 Pillow 和 resvg_py 的 Python 依次运行 paint.py、chapters.py、spirits.py、buttons.py，运行 audio.py 可重建音效。
- 中文字体为 ZCOOL KuaiLe，授权文件见 `art/OFL.txt`。

本次用 Android 14 Pixel 6 模拟器的主机 GPU 模式验证了安装、战斗、暂停和重启读档。SwiftShader 软件渲染模式出现过着色器编译失败。尚未测试实体手机或 iOS。

