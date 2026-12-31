# 灵兽行记 · 六岛寻灵

Godot 4.7.1 横屏动作冒险，当前源码版本为 0.11.0。适合 Android 横屏触控，也支持电脑键鼠。角色、关卡插画和战斗音效均在项目内制作。原始需求保留在 [设计文档](docs/设计.md)，具体规则与平衡参数见 [六岛玩法手册](docs/六岛玩法.md)。

[下载 Android 试玩版](https://github.com/Liu7i-67/pokexy/releases/latest)

## 标题界面

- 首次游玩选「重新开始」，从六个槽位中选一个。选择已有存档后，还需按「确认覆盖」才会清除原进度。
- 「继续游戏」显示主控灵兽、等级、关卡和保存时间。没有可用存档时按钮置灰。可用方向键和回车操作，或在选择存档时按数字键 1 至 6。
- 在山海图按 Esc 或系统返回键，或点右上角问号，再点「保存并返回标题」，即可切换存档。
- 「检查更新」按需查询 GitHub 最新正式版。发现新版后点「下载更新包」，系统浏览器会打开对应的 Android APK 下载链接。请使用相同签名的安装包覆盖安装，卸载会删除本地进度。

## 20 种灵兽的三段连击

从山海图左下角进入「灵兽志」，选中任意灵兽，点「三段连击」慢放它的三段普攻。点画卷上的角色或「演示」按钮预览专属招式。未结契也能预览，演示不消耗法力或改变进度。具体动作见[灵兽攻击动作](docs/灵兽攻击动作.md)。

## 通天塔与十种新灵兽

点山海图下排最右侧的「通天塔」开始无尽挑战。第一层敌人等级跟随进塔时的主控等级，清场自动登层。只获得击杀经验，主控与助战各得一份。暂停后点地图可随时离开，已获经验保留，下次从第一层开始。

灵兽志现有 20 种灵兽，翻到第二页可看十种新兽。它们的印记来自六岛战斗，具体出没地点、招式和设计见 [通天塔与十兽](docs/通天塔与十兽.md)。

## 第一次出发

1. 从山海图点青芽兽旁的礼箱或「契约台」。天令可以保证结契青芽兽，成功后它会自动助战。也可把天令留给更难契约的灵兽。
2. 点枫溪古道，查看首领属性、出没灵兽与掉落。点击「开启挑战」后向右走，进度条走满才出现敌人。清场后继续向右，第三阵迎战首领。
3. 长按右下角的剑发动普攻，地面第三击能挑空小怪。按跳跃继续追打，伤害提高 35%。遇到红色预警，提前离开或在命中瞬间闪避。战意满时按 I 或点火焰爪印，有助战时会同时发动合鸣。
4. 沿路走近灵币、装备、印记和材料即可拾取。每次击败首领都掉一颗经验丹和一件装备。通关会解锁试炼和下一座岛，首次通关没有额外赠礼。集齐同关的闲置武器、防具和饰品即可合成法宝，在「行囊」中穿戴。
5. 主控和助战杀敌各得一份经验，攒满自动升级，最高 99 级。首关从 1 级打到 3 级后，在「御兽」选青芽兽服用经验丹，即可升至 4 级并进化。「御兽」还会显示个体幸运值和队伍掉率加成。主控与助战的平均幸运值越高，战斗中越容易掉落物品。
6. 灵币可用于淬炼装备，或在山海图的「抽奖机」单抽、十连抽。每抽消耗 50 灵币，奖品直接放入行囊，具体概率可在抽奖机查看。单抽与十连的开箱动画可点「跳过动画」或按回车跳过。
7. 在「行囊」的穿戴页选中装备栏，点闲置装备旁的售价并确认即可换取灵币。需要出售身上的装备时，请先卸下。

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

山海图上，金边标出已解锁的岛屿，岛名下方是推荐等级。单指或鼠标左键拖动地图，双指捏合或滚轮缩放。右上方的减号、准星、加号分别用于缩小、复位和放大。点岛屿打开关卡预览，或按 Enter 预览「出发」所示的关卡，再按 Enter 开战。

「御兽」和「灵兽志」标明每种灵兽的普攻方式。夜翼蝠、壶泉鲤、衔风鹤、花冠灵、震霄蝠、纸鸢鳐、莲盏蛙、竹笙鹿、扇焰雀和漏沙蛇可远程普攻，其余十种使用近战。远程普攻和战技沿移动方向发射，静止时沿当前朝向发射。打飞行目标时可跳起射击。

## 安装与存档

- 试玩包使用 Android Release 模板和试玩版调试签名，最低 API 24，含 arm64-v8a、armeabi-v7a 和 x86_64。可通过 Godot 导入源码根目录的 `project.godot` 后按 F5 运行。
- 1 号槽沿用 `user://journey.cfg`，其余槽位为 `user://journey_2.cfg` 至 `user://journey_6.cfg`。菜单操作、暂停、退至后台和结算时只保存当前槽位。继续游戏时返回山海图，战斗中断后从本关起点重新挑战。地面上未拾取的物品不会存档。
- 0.5 至 0.9 存档可直接沿用，首次读取时给缺少幸运值的灵兽补上固定幸运值。已解锁的关卡、试炼及已领取的奖励保留，旧星级记录不再使用。0.3 和 0.4 存档保留原等级和灵币，当前等级的经验与经验丹库存从零开始。旧版 0.2 存档首次读取时复制到 `journey.cfg.v02`。已有灵币、等级、伙伴和关卡解锁进度会迁移，旧版没有的个体数据在迁移时生成。
- 本版已通过桌面端战斗、标题存档和灵兽演示测试。Android 安装包已校验签名，已在 Pixel 6 模拟器（Android 14，主机 GPU）验证从 0.10.0 覆盖安装、读取旧档和灵兽志三段连击演示，尚未在实体手机上验证。

## 代码与素材

- `src/world_map.gd` 管理山海图地点坐标、拖拽和缩放。地图按 `src/atlas.gd` 的 `MAP_SCENES` 加载 `art/island_<场景名>.png`，推荐等级取自 `RECOMMENDED`。运行 `python tools/archipelago.py` 重绘海面和独立岛屿。
- `src/journey.gd` 保存物种、属性、技能、契约、装备、奖励和迁移规则。
- `src/battle.gd` 继承养成规则，处理每局的生成、物理、敌人行为、技能和结算。
- `src/game.gd` 管理触控、音效、存档与战斗绘制。`src/atlas.gd` 是主场景脚本，管理世界和各功能页面。
- `src/title_menu.gd` 绘制标题和选档界面，`src/save_slots.gd` 管理分槽读写，`src/release_check.gd` 检查 GitHub Releases。发布时同步修改项目版本号和 Android 版本配置，使用 `v主版本.次版本.修订号` 标签，附上同版本的 `LingShou-主版本.次版本.修订号.apk`。
- `tools/treasures.py` 生成菜单、技能、装备、属性和掉落物的图集及对应索引，重绘时一起更新 `art/treasures.png`、`src/glyphs.gd`。`tools/court.py` 绘制战斗石台、檐柱宫灯、牌匾与状态栏。`tools/realm.py` 绘制菜单底图与战斗背景。焰灵以外十九种灵兽的立绘、头像及动作图集由 `tools/fauna.py` 绘制，连击重心轨迹在 `tools/attacks.py`，图鉴画卷由 `tools/journal.py` 绘制。用 `python tools/gallery.py` 导出九兽绘卷及独立素材包。已有资源可直接运行。可选的重绘脚本需要 Python、Pillow 和 resvg_py，从项目根目录运行。原有场景见 `tools/paint.py` 与 `tools/chapters.py`，焰灵单独使用 `tools/hero.py`，`tools/spirits.py` 兼容原命令并指向九兽绘制脚本，旧版按钮由 `buttons.py` 生成，音效和角色设定图分别由 `audio.py`、`folio.py` 生成。
- 美术设计技能在 `.agents/skills/spirit-design/`。字体为 ZCOOL KuaiLe，授权见 `art/OFL.txt`。

## 构建与回归

在项目根目录运行以下命令。可将 godot 换成本机 Godot 4.7.1 可执行文件的完整路径。

```powershell
New-Item -ItemType Directory -Force build
godot --headless --import
godot --headless --script tests/regression.gd
godot --headless --script tests/title.gd
# 可选，联机核对 GitHub 版本和安装包链接，并截取标题界面
godot --resolution 1440x810 --script tests/title.gd -- --online
godot --resolution 1440x810 --script tests/preview.gd
godot --resolution 1440x810 --script tests/menagerie.gd
godot --fixed-fps 30 --write-movie build/showcase.avi --quit-after 2760 --script tests/showcase.gd
godot --fixed-fps 30 --write-movie build/demo.avi --quit-after 3200 --script tests/demo.gd
godot --headless --export-debug Android build/LingShou-debug.apk
# 在本地配置 Android 发布签名后执行
godot --headless --export-release Android build/LingShou-0.11.0.apk
```

标题测试使用独立临时目录，其他测试和录像使用内存档。演示展示丢弃确认、结契、首关推进与拾取、装备和进化，再跳到第六关首领战展示战中换装。导出 Android 需匹配的导出模板、JDK 和 Android SDK。本次使用 JDK 17 与 Android SDK 36，商店发行另需正式签名。
