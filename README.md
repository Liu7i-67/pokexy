# 灵兽行记 · 六岛寻灵

Godot 4.7.1 横屏动作冒险，当前试玩版为 0.7.0。适合 Android 横屏触控，也支持电脑键鼠。角色、关卡插画和战斗音效均在项目内制作。原始需求保留在 [设计文档](docs/设计.md)，具体规则与平衡参数见 [六岛玩法手册](docs/六岛玩法.md)。

[下载 Android 试玩版](https://github.com/Liu7i-67/pokexy/releases/tag/v0.7.0) · [查看新版山海图](https://github.com/Liu7i-67/pokexy/releases/download/v0.7.0/world.png)

## 九兽绘卷

在山海图左下角进入「灵兽志」，选择焰灵以外的灵兽，点画卷上的角色或演示按钮即可预览专属动作。未契约的物种也可以预览，进度和契约印章仍由存档决定。详见 [九兽美术与图集规格](docs/九兽美术.md)。

## 第一次出发

1. 从山海图点青芽兽旁的礼箱或「契约台」。天令可以保证结契青芽兽，成功后它会自动助战。也可把天令留给更难契约的灵兽。
2. 点枫溪古道，查看首领属性、出没灵兽与掉落。点击「开启挑战」后向右走，进度条走满才出现敌人。清场后继续向右，第三阵迎战首领。
3. 长按右下角的剑发动普攻，地面第三击能挑空小怪。按跳跃继续追打，伤害提高 35%。遇到红色预警，提前离开或在命中瞬间闪避。战意满时按 I 或点火焰爪印，有助战时会同时发动合鸣。
4. 沿路走近灵币、装备、印记和材料即可拾取。每次击败首领都掉一颗经验丹，记得走过去捡。首通赠送同关武器、防具、饰品、首领印记与玄令。可以选择分别穿戴，也可以把三件闲置装备合成法宝。进入「行囊」才能穿戴炼出的法宝。
5. 主控和助战杀敌各得一份经验，攒满自动升级。首关从 1 级打到 3 级后，在「御兽」选青芽兽服用经验丹，即可升至 4 级并进化。点战场右上角的行囊可暂停换装，灵币可淬炼已穿戴装备。星赏每累计三颗星送一枚天令。通关后的岛屿可以再挑战或开启有祝福的试炼。

| 操作 | 触控 | 键盘 |
| --- | --- | --- |
| 左右移动 | 左侧摇杆 | A、D 或方向键 |
| 三段连击 | 长按普攻 | 按住 J |
| 二段跳 | 跳跃后再点一次 | K 或空格 |
| 闪避 | 方向与闪避键 | L 或 Shift |
| 战技 | 右侧元素技能 | U |
| 召唤、爆发或合鸣 | 右侧爪印或伙伴头像 | I |
| 行囊与换装 | 右上角红色行囊，向上箭头穿戴、向下箭头卸下 | B |
| 提前结束拾取 | 右侧旗帜与「结算」 | Enter |
| 暂停和返回 | 主控头像、暂停键或系统返回 | Esc 或 P |

山海图上，金边标出已解锁的岛屿，岛名下方是推荐等级。单指或鼠标左键拖动地图，双指捏合或滚轮缩放。右下角的减号、准星、加号分别用于缩小、复位和放大。点岛屿打开关卡预览，或按 Enter 预览「出发」所示的关卡，再按 Enter 开战。

「御兽」和「灵兽志」标明每种灵兽的普攻方式。夜翼蝠、壶泉鲤、衔风鹤、花冠灵和震霄蝠可远程普攻，其余五种使用近战。远程普攻和战技沿移动方向发射，静止时沿当前朝向发射。打飞行目标时可跳起射击。

## 安装与存档

- Release 中的 `LingShou-0.7.0.apk` 使用 Android Release 模板和试玩版调试签名，最低 API 24，含 arm64-v8a、armeabi-v7a 和 x86_64。可通过 Godot 导入源码根目录的 `project.godot` 后按 F5 运行。
- 游戏使用本地存档 `user://journey.cfg`。菜单操作、暂停、退至后台和结算时保存。启动时返回山海图，战斗中断后从本关起点重新挑战。地面上未拾取的物品不会存档。
- 0.5 和 0.6 存档可直接沿用。0.3 和 0.4 存档保留原等级和灵币，当前等级的经验与经验丹库存从零开始。旧版 0.2 存档首次读取时复制到 `journey.cfg.v02`。已有灵币、等级、伙伴和关卡解锁进度会迁移，旧版没有的个体数据在迁移时生成。建议使用相同签名覆盖安装，卸载会清除本地进度。
- 本版已在桌面端运行战斗、地图交互和灵兽演示测试。Android 安装包已校验签名，尚未在实体手机上验证。

## 代码与素材

- `src/world_map.gd` 管理山海图地点坐标、拖拽和缩放。地图按 `src/journey.gd` 的 `SCENES` 加载 `art/island_<场景名>.png`，推荐等级取自 `RECOMMENDED`。运行 `python tools/archipelago.py` 重绘海面和独立岛屿。
- `src/journey.gd` 保存物种、属性、技能、契约、装备、奖励和迁移规则。
- `src/battle.gd` 继承养成规则，处理每局的生成、物理、敌人行为、技能和结算。
- `src/game.gd` 管理触控、音效、存档与战斗绘制。`src/atlas.gd` 是主场景脚本，管理世界和各功能页面。
- `tools/treasures.py` 生成菜单、技能、装备、属性和掉落物的图集及对应索引，重绘时一起更新 `art/treasures.png`、`src/glyphs.gd`。`tools/court.py` 绘制战斗石台、檐柱宫灯、牌匾与状态栏。`tools/realm.py` 绘制菜单底图与战斗背景。九只灵兽的立绘、头像及动作图集由 `tools/fauna.py` 绘制，图鉴画卷由 `tools/journal.py` 绘制。用 `python tools/gallery.py` 导出九兽绘卷及独立素材包。已有资源可直接运行。可选的重绘脚本需要 Python、Pillow 和 resvg_py，从项目根目录运行。原有场景见 `tools/paint.py` 与 `tools/chapters.py`，焰灵单独使用 `tools/hero.py`，`tools/spirits.py` 兼容原命令并指向九兽绘制脚本，旧版按钮由 `buttons.py` 生成，音效和角色设定图分别由 `audio.py`、`folio.py` 生成。
- 美术设计技能在 `.agents/skills/spirit-design/`。字体为 ZCOOL KuaiLe，授权见 `art/OFL.txt`。

## 构建与回归

在项目根目录运行以下命令。可将 godot 换成本机 Godot 4.7.1 可执行文件的完整路径。

```powershell
New-Item -ItemType Directory -Force build
godot --headless --import
godot --headless --script tests/regression.gd
godot --resolution 1440x810 --script tests/preview.gd
godot --resolution 1440x810 --script tests/menagerie.gd
godot --fixed-fps 30 --write-movie build/showcase.avi --quit-after 740 --script tests/showcase.gd
godot --fixed-fps 30 --write-movie build/demo.avi --quit-after 3200 --script tests/demo.gd
godot --headless --export-debug Android build/LingShou-debug.apk
# 在本地配置 Android 发布签名后执行
godot --headless --export-release Android build/LingShou-0.7.0.apk
```

测试和录像使用内存档。演示使用独立内存档，展示丢弃确认、结契、首关推进与拾取、装备和进化，再跳到第六关首领战展示战中换装。导出 Android 需匹配的导出模板、JDK 和 Android SDK。本次使用 JDK 17 与 Android SDK 36，商店发行另需正式签名。
