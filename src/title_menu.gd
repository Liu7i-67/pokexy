extends Node
## Drawn on the same canvas as the map, with its touch targets and safe area.
const ReleaseCheck=preload("res://src/release_check.gd")
const OPTIONS=["continue","new_game","update","history"]
const AUTHOR_URL="https://b23.tv/F81lkVx"
# Beijing time. Use the APK build time for builds without a GitHub release.
const HISTORY=[
	["0.20.0","2027-01-01 17:49","外海六岛开放，新增十种灵兽、战技与天赋。重绘山海景色与图鉴，移除攀登玩法。"],
	["0.19.0","2027-01-01 13:40","融灵可按个体值和形态挑选。"],
	["0.18.0","2027-01-01 13:03","六岛新增十种灵兽。支持加锁、批量放生、印记转化和删档。虚空新增八张卡与敌人词条。"],
	["0.17.0","2027-01-01 10:08","新增 20 种灵兽战法、战力和装备评分。图纸仅在虚空掉落，每件装备最多三个词条。"],
	["0.16.0","2027-01-01 02:26","新增战技升级、契约令合成、行记分页与存档时长。每只敌人最多掉一件。"],
	["0.15.0","2027-01-01 01:58","重做 40 项天赋，开放融灵台与昵称。调整掉落、抽奖和升阶入口。"],
	["0.14.0","2027-01-01 01:25","开放五阶锻造和装备词条，六岛增加援军，连击会触发敌人霸体。"],
	["0.13.0","2027-01-01 00:47","开放混沌虚空和星痕修炼，支持战中换位、御兽放生。"],
	["0.12.0","2026-12-31 23:30","八系战技各有命中效果，法宝获得五行属性，装备新增随机词条。"],
	["0.11.0","2026-12-31 23:01","为 20 种灵兽分别制作三段普攻，在灵兽志可慢放连招。"],
	["0.10.0","2026-12-31 18:28","开放通天塔，新增十种灵兽、装备出售与抽奖开箱动画。"],
	["0.9.0","2026-12-31 17:37","新增抽奖机和幸运值，队伍平均幸运影响六岛掉落。"],
	["0.8.0","2026-12-31 17:15","新增标题界面、六个独立存档槽位和检查更新功能。"],
	["0.7.0","2026-12-31 16:56","山海图支持拖动缩放，远程普攻和战技可手动控制方向。"],
	["0.6.0","2026-12-31 16:12","沿路前进迎战敌人，走近拾取战利品，战斗中也能换装。"],
	["0.5.0","2026-12-31 15:21","开放击杀经验、服丹升级、装备淬炼、挑空追击与战意爆发。"],
	["0.4.0","2026-12-31 14:54","九兽绘卷登场，在灵兽志中预览每只灵兽的专属动作。"],
	["0.3.0","2026-12-31 14:25","旅途拓展至六岛，开放结契、进化、助战、炼宝与试炼。"],
	["0.2.0","2026-12-31 11:44","焰灵换上灯尾狸造型，尾火和提灯杖随动作变化。"],
	["0.1.0","2026-12-31 11:17","首次试玩，操控焰灵横版闯关，迎战玄岩王。"]
]
const PAGE_SIZE=5
var history_page=0
var updates=ReleaseCheck.new()
var g
var screen="home"
var slots=[]
var has_save=false
var chosen=0
var delete_from=""
var focus_key=""

func _ready():
	g=get_parent()
	add_child(updates)
	home()

func home():
	updates.cancel()
	slots.clear()
	has_save=false
	for number in range(1,g.saves.COUNT+1):
		var entry=g.saves.read_slot(number)
		slots.append(entry)
		if entry.has("data"):
			has_save=true
	show_screen("home")

func show_screen(next):
	screen=next
	# A second tap on slot four can land on the confirmation button.
	g.result_delay=0.35 if next in ["overwrite","delete"] else 0.0
	focus_key=""
	g.buttons.clear()
	g.until=0

func back():
	if screen=="delete":
		show_screen(delete_from)
	elif screen=="overwrite":
		show_screen("new_game")
	elif screen!="home":
		updates.cancel()
		show_screen("home")

func key_pressed(code):
	if code in [KEY_ESCAPE,KEY_P]:
		back()
		return
	if screen in ["continue","new_game"] and code>=KEY_1 and code<KEY_1+g.saves.COUNT:
		action("save"+str(code-KEY_1+1))
		return
	var choices=g.buttons.keys()
	if choices.is_empty():
		return
	if code in [KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
		action(focus_key if focus_key in choices else choices[0])
	elif code in [KEY_DOWN,KEY_UP,KEY_LEFT,KEY_RIGHT,KEY_TAB]:
		var step=-1 if code in [KEY_UP,KEY_LEFT] else 1
		var index=choices.find(focus_key)
		if focus_key.begins_with("save") and code in [KEY_DOWN,KEY_UP]:
			var n=int(focus_key.trim_prefix("save"))+2*step
			while n>=1 and n<=slots.size():
				if g.buttons.has("save"+str(n)):
					focus_key="save"+str(n)
					return
				n+=2*step
		focus_key=choices[posmod(index+step,choices.size())] if index>=0 else choices[0]

func action(key):
	g.sound("tap")
	if key in ["back","cancel"]:
		back()
	elif screen=="home":
		if key=="continue" and not has_save:
			g.tell("还没有可用存档，请选择重新开始")
		elif key=="author":
			if OS.shell_open(AUTHOR_URL)!=OK:
				g.tell("无法打开浏览器，请检查系统设置")
		elif key in OPTIONS:
			history_page=0
			show_screen(key)
			if key=="update":
				updates.check()
	elif screen=="history" and key in ["older","newer"]:
		history_page=clampi(history_page+(1 if key=="older" else -1),0,history_pages()-1)
		g.buttons.clear()
	elif screen=="update" and key=="download":
		updates.open_link()
	elif screen=="overwrite" and key=="overwrite":
		g.start_journey(chosen,true)
	elif screen=="delete" and key=="delete_yes" and g.result_delay<=0:
		var removed=g.saves.delete_slot(chosen)
		home()
		show_screen(delete_from)
		g.tell("已删除存档 %d"%chosen if removed else "删除失败，请重试")
	elif screen in ["continue","new_game"] and key.begins_with("delete_slot"):
		var number=int(key.trim_prefix("delete_slot"))
		if number>=1 and number<=slots.size() and not slots[number-1].is_empty():
			chosen=number
			delete_from=screen
			show_screen("delete")
	elif screen in ["continue","new_game"] and key.begins_with("save"):
		chosen=int(key.trim_prefix("save"))
		if chosen<1 or chosen>slots.size():
			return
		var entry=slots[chosen-1]
		if screen=="continue":
			if entry.has("data"):
				g.start_journey(chosen,false)
		elif not entry.is_empty() or FileAccess.file_exists(g.saves.path(chosen)):
			show_screen("overwrite")
		else:
			g.start_journey(chosen,true)

func draw():
	backdrop()
	match screen:
		"home": draw_home()
		"history": draw_history()
		"continue","new_game": draw_slots()
		"delete":
			dialog("删除存档 %d？"%chosen,"该槽位的所有游戏进度将永久删除，无法撤销。","delete_yes","确认删除")
		"overwrite":
			dialog("覆盖存档 %d？"%chosen,"原有进度将被清除，无法撤销。","overwrite","确认覆盖")
		"update":
			dialog("检查更新   ·   v"+updates.version,updates.message,"download",updates.button)
	if g.buttons.has(focus_key):
		g.box(g.buttons[focus_key].grow(5),Color.TRANSPARENT,g.AQUA,4,23)

func backdrop():
	var dims=Vector2(2100,810)*maxf(g.W/2100.0,g.H/810.0)
	g.pic("realm",g.pos(720,405),dims)
	g.pic("terrace",g.pos(720,654),Vector2(dims.x,480),Color("ffcf9c"))
	g.pic("radiance",g.pos(436,340),Vector2(950,740),Color("fff6bdab"))
	for i in 16:
		var t=g.clock*(.55+.03*i)
		var x=fposmod(i*271-t*86+sin(t)*48,g.W+80)-40
		var y=fposmod(i*183+t*115,730)-50
		g.transform(Vector2(x,y),i+t*2.1)
		g.pic("leaf",Vector2.ZERO,Vector2(23,21)*(1.0+i%3*.25))
	g.transform()
	for shadow in [Vector3(394,578,202),Vector3(650,591,104)]:
		g.transform(g.pos(shadow.x,shadow.y),0,Vector2(1,.145))
		g.disk(Vector2.ZERO,shadow.z,Color("38172d66"))
	g.transform()
	g.beast(39,665,161+11*sin(g.clock*1.9),198)
	g.beast(3,398,369+3*sin(g.clock*2),451)
	g.beast(0,644,494+2*sin(g.clock*2.6),219)
	if screen!="home":
		g.draw_rect(Rect2(0,-g.offset_y,g.W,g.H),Color("130e24b8"))

func draw_home():
	var x=1043
	g.box(g.area(800,76,486,584),Color("101b32be"),Color("ffd48491"),2,38)
	g.label("灵兽行记",g.pos(x,158),101,Color("6e2028"),22,Color("351c30"))
	g.label("灵兽行记",g.pos(x,151),101,Color("fff0ab"),11,Color("8e3122"))
	g.pic("plaque",g.pos(x,257),Vector2(393,76))
	g.txt("十 二 岛 远 航",x,256,30,g.GOLD)
	for i in 3:
		var y=373+i*112
		var primary=i==(0 if has_save else 1)
		var enabled=i!=0 or has_save
		var rect=g.area(x-205,y-46,410,92)
		var trim=g.GOLD if enabled else Color("ae9690")
		var fill=Color("bb3821") if primary else Color("17374c")
		g.box(Rect2(rect.position+Vector2(0,6),rect.size),Color("381a2c"),Color.TRANSPARENT,0,25)
		g.box(rect,fill if enabled else Color("393345"),trim,3,25)
		g.box(rect.grow(-8),Color.TRANSPARENT,Color(trim,.55),1,18)
		g.art(["resume","fight","retry"][i],x-131,y,70,Color.WHITE if enabled else Color("9e949b"))
		g.label(["继续游戏","重新开始","检查更新"][i],g.pos(x+18,y),35,g.PAPER if enabled else trim,3)
		if enabled:
			g.buttons[OPTIONS[i]]=rect
	g.label("版本  v"+updates.version,g.pos(x-111,707),24,g.PAPER,5)
	g.use_button("history","更新日志",1042,675,205,65,false,true,25)
	g.box(g.area(207,675,366,65),g.LACQUER,g.COPPER,2,30)
	g.txt("作者：流铉渊",363,707,26,g.GOLD)
	g.art("forward",523,707,39)
	g.buttons.author=g.area(207,675,366,65)
	if not has_save:
		g.label("暂无存档",g.pos(x+139,373),18,Color("cfbdbe"),0)

func history_pages():
	return ceili(float(HISTORY.size())/PAGE_SIZE)

func draw_history():
	g.box(g.area(117,55,1206,700),g.LACQUER,g.COPPER,4,33)
	g.pic("plaque",g.pos(331,130),Vector2(324,78))
	g.txt("更新日志",331,129,33,g.GOLD)
	g.txt("北京时间    ·    早期试玩版按构建时间记录",840,130,22,g.MUTED)
	for i in PAGE_SIZE:
		var index=history_page*PAGE_SIZE+i
		if index>=HISTORY.size():
			break
		var row=HISTORY[index]
		var y=188+i*92
		g.line(168,y,1104)
		g.txt("v"+row[0],304,y+30,26,g.GOLD)
		g.txt(row[1],304,y+63,20,g.AQUA)
		g.txt(row[2],845,y+46,23,g.PAPER)
	g.use_button("newer","较新版本",375,664,222,61,false,history_page>0,22)
	g.txt("%d / %d"%[history_page+1,history_pages()],720,694,24,g.GOLD)
	g.use_button("older","较早版本",843,664,222,61,false,history_page+1<history_pages(),22)
	g.use_button("back","返回",1197,89,85,85)

func duration(seconds):
	var total=floori(seconds)
	return "%02d:%02d:%02d"%[floori(total/3600.0),floori(total/60.0)%60,total%60]

func draw_slots():
	var loading=screen=="continue"
	g.box(g.area(117,65,1206,680),g.LACQUER,g.COPPER,4,33)
	g.pic("plaque",g.pos(351,144),Vector2(354,78))
	g.txt("继续游戏" if loading else "重新开始",351,143,33,g.GOLD)
	g.txt("选择要读取的存档" if loading else "选择存档槽位，已有存档可覆盖",803,144,26,g.PAPER)
	g.line(168,202,1104)
	for i in slots.size():
		var x=173+i%2*564
		var y=228+floori(i/2.0)*163
		var entry=slots[i]
		var valid=entry.has("data")
		var enabled=valid or not loading
		var rect=g.area(x,y,530,141)
		g.box(rect,g.PLATE if valid else g.DARK,g.COPPER if enabled else g.HAIR,2,19)
		if enabled:
			g.buttons["save"+str(i+1)]=rect if entry.is_empty() else g.area(x,y,438,141)
		if not entry.is_empty():
			g.use_button("delete_slot"+str(i+1),"删除",x+444,y+37,77,67,false,true,20)
		g.txt("存档 %d"%(i+1),x+74,y+(37 if valid else 70),27,g.GOLD if enabled else g.MUTED)
		g.draw_line(g.pos(x+146,y+28),g.pos(x+146,y+113),g.HAIR,2)
		if valid:
			var data=entry.data
			g.txt("游玩时长",x+74,y+74,18,g.MUTED)
			g.txt(duration(data.get("play_seconds",0)),x+74,y+105,21,g.AQUA)
			var unit=data.team[data.get("leader",0)] if data.has("team") else {"kind":3,"lv":data.level}
			g.portrait_at(unit.kind,g.pos(x+188,y+70),70)
			g.txt("%s   Lv.%d"%[g.b.display_name(unit),unit.lv],x+333,y+35,20)
			g.txt("虚空 · 第 %d 波"%(data.run.wave+int(data.run.phase!=g.b.Phase.GATE)) if data.has("run") else g.b.CHAPTERS[data.get("stage",0)],x+333,y+72,22,g.AQUA)
			g.txt(entry.date,x+333,y+106,19,g.MUTED)
		elif entry.is_empty():
			g.txt("空槽位" if loading else "＋   新建存档",x+336,y+70,27,g.MUTED if loading else g.PAPER)
		else:
			g.txt("存档无法读取",x+295,y+70,25,Color("ff9877"))
	g.use_button("back","返回",1197,102,85,85)

func dialog(heading,detail,key,accept):
	g.box(g.area(318,230,804,350),g.LACQUER,g.COPPER,4,26)
	g.txt(heading,720,309,36,g.GOLD)
	g.txt(detail,720,388,27)
	var single=accept==""
	var cancel="取消" if screen in ["overwrite","delete"] or updates.checking else "返回"
	var rect=g.area(582 if single else 416,456,276,76)
	g.menu_button("cancel",cancel,rect)
	if not single:
		g.use_button(key,accept,748,456,276,76,true)
