# 灵兽行记 · 六岛寻灵

Godot 4.7.1 横屏动作冒险，当前试玩版为 0.4.0。适合 Android 横屏触控，也支持电脑键鼠。角色、关卡插画和战斗音效均在项目内制作。原始需求保留在 [设计文档](docs/设计.md)，具体规则与平衡参数见 [六岛玩法手册](docs/六岛玩法.md)。

## 九兽绘卷

在山海图左下角进入「灵兽志」，选择焰灵以外的灵兽，点画卷上的角色或演示按钮即可预览专属动作。未契约的物种也可以预览，进度和契约印章仍由存档决定。详见 [九兽美术与图集规格](docs/九兽美术.md)。

## 第一次出发

1. 从山海图点「初行礼」或「契约台」。天令可以保证结契青芽兽，成功后它会自动助战。也可把天令留给更难契约的灵兽。
2. 点枫溪古道，查看首领属性、出没灵兽与掉落。点击「开启挑战」后，第一次移动或出招才会开战。
3. 长按普攻，第三段有更大范围。跳跃追击空中敌人。遇到红色预警，提前离开或在命中瞬间闪避。助战的合鸣槽满后，即使召唤正在冷却也可以双灵合击。
4. 首通赠送同关武器、防具、饰品、首领印记与玄令。可以选择分别穿戴，也可以把三件闲置装备合成法宝。进入「行囊」才能穿戴炼出的法宝。
5. 在「御兽」选择个体，切换主控和助战、升级、进化或更换招式。星赏每累计三颗星送一枚天令。通关后的岛屿可以再挑战或开启有祝福的试炼。

| 操作 | 触控 | 键盘 |
| --- | --- | --- |
| 左右移动 | 左侧摇杆 | A、D 或方向键 |
| 三段连击 | 长按普攻 | 按住 J |
| 二段跳 | 跳跃后再点一次 | K 或空格 |
| 闪避 | 方向与闪避键 | L 或 Shift |
| 战技 | 右侧元素技能 | U |
| 召唤或合鸣 | 伙伴头像按钮 | I |
| 暂停和返回 | 主控头像、暂停键或系统返回 | Esc 或 P |

菜单支持鼠标点击，Enter 可从世界地图进入所选关卡预览，再按 Enter 开战。

## 安装与存档

- 单独提供的 `build/LingShou.apk` 为调试签名安装包，最低 API 24，含 arm64-v8a、armeabi-v7a 和 x86_64。可通过 Godot 导入源码根目录的 `project.godot` 后按 F5 运行。
- 游戏使用本地存档 `user://journey.cfg`。菜单操作、暂停、退至后台和结算时保存。启动时返回山海图，战斗中断后从本关首波重新挑战。
- 旧版 0.2 存档首次读取时复制到 `journey.cfg.v02`。已有灵币、等级、伙伴和关卡解锁进度会迁移，旧版没有的个体数据在迁移时生成。建议使用相同签名覆盖安装，卸载会清除本地进度。
- 本版使用 Android 14 Pixel 6 模拟器的主机 GPU 模式测试。之前 SwiftShader 软件渲染遇到着色器编译问题。实体手机及 iOS 尚未验证。

## 代码与素材

- `src/journey.gd` 保存物种、属性、技能、契约、装备、奖励和迁移规则。
- `src/battle.gd` 继承养成规则，处理每局的生成、物理、敌人行为、技能和结算。
- `src/game.gd` 管理触控、音效、存档与战斗绘制。`src/atlas.gd` 是主场景脚本，管理世界和各功能页面。
- `tools/realm.py` 绘制岛屿、战斗背景和功能图标。九只灵兽的立绘、头像及动作图集由 `tools/fauna.py` 绘制，图鉴画卷、契约令和技能图标由 `tools/journal.py` 绘制。用 `python tools/gallery.py` 导出九兽绘卷及独立素材包。已有资源可直接运行。可选的重绘脚本需要 Python、Pillow 和 resvg_py，从项目根目录运行。原有场景见 `tools/paint.py` 与 `tools/chapters.py`，焰灵单独使用 `tools/hero.py`，`tools/spirits.py` 兼容原命令并指向九兽绘制脚本，战斗按钮、音效和角色设定图分别由 `buttons.py`、`audio.py`、`folio.py` 生成。
- 美术设计技能在 `.agents/skills/spirit-design/`。字体为 ZCOOL KuaiLe，授权见 `art/OFL.txt`。

## 构建与回归

在项目根目录运行以下命令。可将 godot 换成本机 Godot 4.7.1 可执行文件的完整路径。

```powershell
godot --headless --import
godot --headless --script tests/regression.gd
godot --resolution 1440x810 --script tests/preview.gd
godot --resolution 1440x810 --script tests/menagerie.gd
godot --fixed-fps 30 --write-movie build/showcase.avi --quit-after 740 --script tests/showcase.gd
godot --fixed-fps 30 --write-movie build/demo.avi --quit-after 1950 --script tests/demo.gd
godot --headless --export-debug Android build/LingShou.apk
```

测试和录像使用内存档。演示自动操作首关、结契、装备与进化，再跳到第六关首领战展示其他主控形象。导出 Android 需匹配的导出模板、JDK 和 Android SDK。本次使用 JDK 17 与 Android SDK 36，商店发行另需正式签名。
