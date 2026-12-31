extends Node
## Drawn on the same canvas as the map, with its touch targets and safe area.
const ReleaseCheck=preload("res://src/release_check.gd")
const OPTIONS=["continue","new_game","update"]
var updates=ReleaseCheck.new()
var g
var screen="home"
var slots=[]
var has_save=false
var chosen=0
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
	g.result_delay=0.35 if next=="overwrite" else 0.0
	focus_key=""
	g.buttons.clear()
	g.until=0

func back():
	if screen=="overwrite":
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
		elif key in OPTIONS:
			show_screen(key)
			if key=="update":
				updates.check()
	elif screen=="update" and key=="download":
		updates.open_link()
	elif screen=="overwrite" and key=="overwrite":
		g.start_journey(chosen,true)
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
		"continue","new_game": draw_slots()
		"overwrite":
			dialog("覆盖存档 %d？"%chosen,"原有进度将被清除，无法撤销。","overwrite","确认覆盖")
		"update":
			dialog("检查更新   ·   v"+updates.version,updates.message,"download",updates.button)
	if g.buttons.has(focus_key):
		g.box(g.buttons[focus_key].grow(5),Color.TRANSPARENT,g.AQUA,4,23)

func backdrop():
	var dims=Vector2(2100,810)*maxf(g.W/2100.0,g.H/810.0)
	g.pic("gate",g.pos(720,405),dims)
	g.pic("garden",g.pos(720,405),dims)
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
	g.beast(3,398,369+3*sin(g.clock*2),451)
	g.beast(0,644,494+2*sin(g.clock*2.6),219)
	if screen!="home":
		g.draw_rect(Rect2(0,-g.offset_y,g.W,g.H),Color("130e24b8"))

func draw_home():
	var x=1043
	g.label("灵兽行记",g.pos(x,158),101,Color("6e2028"),22,Color("351c30"))
	g.label("灵兽行记",g.pos(x,151),101,Color("fff0ab"),11,Color("8e3122"))
	g.pic("plaque",g.pos(x,257),Vector2(393,76))
	g.txt("六 岛 寻 灵",x,256,30,g.GOLD)
	for i in 3:
		var y=373+i*112
		var primary=i==(0 if has_save else 1)
		var enabled=i!=0 or has_save
		var rect=g.area(x-205,y-46,410,92)
		var trim=g.GOLD if enabled else Color("ae9690")
		var fill=Color("bb3821") if primary else Color("2e2039")
		g.box(Rect2(rect.position+Vector2(0,6),rect.size),Color("381a2c"),Color.TRANSPARENT,0,25)
		g.box(rect,fill if enabled else Color("393345"),trim,3,25)
		g.box(rect.grow(-8),Color.TRANSPARENT,Color(trim,.55),1,18)
		g.art(["resume","fight","retry"][i],x-131,y,70,Color.WHITE if enabled else Color("9e949b"))
		g.label(["继续游戏","重新开始","检查更新"][i],g.pos(x+18,y),35,g.PAPER if enabled else trim,3)
		if enabled:
			g.buttons[OPTIONS[i]]=rect
	g.label("版本  v"+updates.version,g.pos(x,708),25,g.PAPER,5)
	if not has_save:
		g.label("暂无存档",g.pos(x+139,373),18,Color("cfbdbe"),0)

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
			g.buttons["save"+str(i+1)]=rect
		g.txt("存档 %d"%(i+1),x+74,y+70,27,g.GOLD if enabled else g.MUTED)
		g.draw_line(g.pos(x+146,y+28),g.pos(x+146,y+113),g.HAIR,2)
		if valid:
			var data=entry.data
			var unit=data.team[data.get("leader",0)] if data.has("team") else {"kind":3,"lv":data.level}
			g.portrait_at(unit.kind,g.pos(x+211,y+70),86)
			g.txt("%s   Lv.%d"%[g.b.NAMES[unit.kind],unit.lv],x+385,y+35,25)
			g.txt("虚空 · 第 %d 波"%(data.run.wave+int(data.run.phase!=g.b.Phase.GATE)) if data.has("run") else g.b.CHAPTERS[data.get("stage",0)],x+385,y+72,23,g.AQUA)
			g.txt(entry.date,x+385,y+106,20,g.MUTED)
		elif entry.is_empty():
			g.txt("空槽位" if loading else "＋   新建存档",x+336,y+70,27,g.MUTED if loading else g.PAPER)
		else:
			g.txt("存档无法读取",x+336,y+70,25,Color("ff9877"))
	g.use_button("back","返回",1197,102,85,85)

func dialog(heading,detail,key,accept):
	g.box(g.area(318,230,804,350),g.LACQUER,g.COPPER,4,26)
	g.txt(heading,720,309,36,g.GOLD)
	g.txt(detail,720,388,27)
	var single=accept==""
	var cancel="取消" if screen=="overwrite" or updates.checking else "返回"
	var rect=g.area(582 if single else 416,456,276,76)
	g.menu_button("cancel",cancel,rect)
	if not single:
		g.use_button(key,accept,748,456,276,76,true)
