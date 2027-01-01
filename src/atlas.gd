extends "res://src/game.gd"
## Menus share the battle canvas, so world and battle use the same safe area.
var chart=preload("res://src/world_map.gd").new()
var title_menu
var islands={}
const VoidMenu=preload("res://src/void_menu.gd")
var outer=false
const MAP_SCENES=Battle.SCENES+["tower","void"]
const AQUA=Color("83ead9")
const MUTED=Color("accccf")
const LACQUER=Color("101f33fc")
const HAIR=Color("456176")
const PLATE=Color("1c344b")
const DARK=Color("0c1629")
const COPPER=Color("e5b876")
const SECTION=["灵兽志","契约台","行囊","炼宝炉","藏器录","抽奖机"]
const ENTRY=["dex","seal","gear","forge","index","lottery"]
const SYMBOL=["book","seal","pouch","jar","armory","reward"]
const FusionMenu=preload("res://src/fusion_menu.gd")
var fusion_partner=-1
var fusion_sort=0
var fusion_candidates=[]
var name_input:LineEdit
var who=0
var kind=3
const Handbook=preload("res://src/handbook.gd")
var chapter=0
var page=0
var slot=0
var pick=0
var rank=0
var region=0
var token_recipes=false
var until=0.0
var notice=""
var confirm_mark=false
var discard_index=-1
var sale_index=-1
var detail_index=-1
const GRADE_COLORS=[Color("e2daca"),Color("90eea9"),Color("8edbff"),Color("d3a2ff"),Color("ffd16b")]
var grade_filter=-1
var order=0
var batch=false
var selected=[]
var target_grade=1
var plan_rank=1
var replace_perk=-1
var marks_origin=false
var marks_page=0
var marks_back="team"
const DEMO_BEAT=.58
const SKILL_DEMO=1.22
var preview_until=-1.0
var preview_combo=false
var prizes=[]
const REVEAL_AT=.86
const CARD_GAP=.105
const POP_TIME=.41
var spin_start=0.0
var spin_until=0.0
var show_pool=true
var x0:float:
	get: return W*.5-720
var cx:float:
	get: return W*.5

func _ready():
	for scene in MAP_SCENES:
		islands[scene]=load("res://art/island_"+scene+".png")
	super._ready()
	if not readonly:
		title_menu=preload("res://src/title_menu.gd").new()
		add_child(title_menu)
	outer=b.stage>=6
	chart.reveal(b.SCENES[b.stage])

func start_journey(number:int,fresh:bool):
	var battle=Battle.new()
	var muted=false
	if fresh:
		if not saves.write_slot(number,battle,muted):
			tell("无法写入存档，请检查可用空间")
			return
	else:
		var entry=saves.read_slot(number)
		if not entry.has("data"):
			title_menu.home()
			tell("存档无法读取，请选择其他存档")
			return
		if entry.legacy and not saves.backup_legacy(number):
			tell("无法备份旧版存档，请检查可用空间")
			return
		muted=entry.quiet
		# Persist generated attributes immediately, even before the first action.
		if battle.restore(entry.data) and not saves.write_slot(number,battle,muted):
			tell("无法保存旧档的新属性，请检查可用空间")
			return
	activate(battle,number,muted)
	result_delay=0
	title_menu.slots.clear()
	who=b.leader
	region=b.gear_region(b.stage)
	slot=0
	pick=0
	preview_until=-1.0
	confirm_mark=false
	grade_filter=-1
	order=0
	marks_origin=false
	batch=false
	selected.clear()
	chart.reset()
	outer=b.stage>=6
	chart.reveal(b.SCENES[b.stage])
	until=0
	if b.resume_run():
		go("choices" if b.phase==b.Phase.CHOICE else ("gate" if b.phase==b.Phase.GATE else "pause"))
	else:
		go("world")

func save_game() -> bool:
	if super.save_game():
		return true
	tell("保存失败，请检查可用空间")
	return false

func return_to_title():
	if readonly or not save_game():
		return
	active_slot=0
	go("title")
	title_menu.home()

func layout():
	super.layout()
	chart.viewport=Rect2(inset,100,W-2*inset,550)
	chart.constrain()

func clear_input():
	super.clear_input()
	chart.fingers.clear()

func _input(event):
	if mode=="nickname" and event is InputEventKey:
		if event.pressed and event.keycode==KEY_ESCAPE:
			toggle_pause()
			get_viewport().set_input_as_handled()
		return
	if mode=="title" and event is InputEventKey:
		if event.pressed and not event.echo:
			title_menu.key_pressed(event.keycode)
		return
	if mode in ["gear","marks","fusion","base_pick","team","release_list","dex"] and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var key="prev" if event.button_index==MOUSE_BUTTON_WHEEL_UP else "next"
			if buttons.has(key):
				action(key)
			return
	if mode!="world" or event is InputEventKey:
		super._input(event)
		return
	if not (event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	var pt=event.position-Vector2(0,offset_y)
	if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT:
		if event.pressed and chart.viewport.has_point(pt):
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				chart.zoom_at(pt,1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1/1.15)
		return
	var id=-1 if event is InputEventMouse else event.index
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		chart.drag(id,pt)
		return
	if event is InputEventScreenTouch and event.canceled:
		chart.fingers.erase(id)
	elif event.pressed:
		# Once a gesture begins, a second finger belongs to it even over a menu.
		if chart.fingers.is_empty():
			for key in buttons:
				if buttons[key].has_point(pt):
					match key:
						"closer": chart.zoom_at(chart.viewport.get_center(),1.22)
						"farther": chart.zoom_at(chart.viewport.get_center(),1/1.22)
						"home": chart.reset()
						"portrait": action("team")
						_: action(key)
					return
			if pt.y<100 or pt.y>=664:
				return
		chart.press(id,pt)
	elif chart.release(id,pt):
		for i in visible_islands():
			if chart.contains(chart.PLACES[MAP_SCENES[i]],pt):
				action(MAP_SCENES[i] if i>=b.SCENES.size() else "isle"+str(i))
				return

func tell(msg):
	notice=msg
	until=clock+2.1

func feedback():
	if clock<until:
		box(Rect2(cx-327,93,654,61),Color("0c1e30fb"),GOLD,2,25)
		label(notice,Vector2(cx,124),26,GOLD,2)

func pos(x,y):
	return Vector2(x0+x,y)

func area(x,y,w,h):
	return Rect2(x0+x,y,w,h)

func txt(words,x,y,size_px=26,color=PAPER):
	label(str(words),pos(x,y),size_px,color,0)

func line(x,y,w):
	draw_line(pos(x,y),pos(x+w,y),HAIR,1.5,true)

func band(x,y,w,h,on=false):
	box(area(x,y,w,h),Color("11615f") if on else PLATE,GOLD if on else HAIR,3 if on else 1,17)

func use_button(key,words,x,y,w,h,bright=false,active=true,px=26):
	menu_button(key,words,area(x,y,w,h),active,bright and active,px)

func art(key,x,y,size_px,tint=Color.WHITE):
	pic(key,pos(x,y),Vector2.ONE*size_px,tint)

func beast(k,x,y,h):
	var key=b.KINDS[k]
	var size_px=textures[key].get_size()
	pic(key,pos(x,y),size_px*(h/size_px.y))

func recommended(index):
	var levels=b.RECOMMENDED[index]
	return "推荐 Lv.%d-%d"%[levels.x,levels.y]

func drop_bonus():
	return "掉率 +%s%%"%String.num((b.drop_multiplier()-1)*100,1)

func heading(title,desc=""):
	draw_rect(Rect2(0,-offset_y,W,H),Color("09142695"))
	box(area(75,35,1290,740),LACQUER,COPPER,4,33)
	pic("inlay",pos(720,405),Vector2(1276,726))
	box(area(86,46,1268,718),Color.TRANSPARENT,Color("7c735e"),2,26)
	pic("plaque",pos(259,101),Vector2(318,78))
	txt(title,259,101,34,GOLD)
	if desc!="":
		txt(desc,695,102,24,MUTED)
	art("coin",1081,103,45)
	txt(b.coins,1150,103,28,GOLD)
	use_button("back","返回",1222,66,104,72)
	line(119,153,1200)

func pager(n,y=682,x=130,w=385):
	if n<=1:
		return
	use_button("prev","上页",x,y,120,60,false,page>0,23)
	txt("%d / %d"%[page+1,maxi(1,n)],x+w*.5,y+30,23)
	use_button("next","下页",x+w-120,y,120,60,false,page<n-1,23)

func draw_screen():
	if mode=="title":
		title_menu.draw()
		return
	if mode not in ["world","pause","guide","win","loss","leave_prompt"] and bag_return=="":
		pic("realm",pos(720,405),Vector2(maxf(2100,W),810))
	match mode:
		"world": world()
		"tower": tower_info()
		"void": VoidMenu.intro(self)
		"stars","team_stars": VoidMenu.stars(self)
		"choices": VoidMenu.choices(self)
		"gate","void_result": VoidMenu.summary(self)
		"risk":
			confirm_dialog("阵亡将永久失去以下灵兽",VoidMenu.members(b),"challenge","确认挑战")
			txt("每 5 波可撤离，中断后读档将继续本场挑战",720,426,21,VoidMenu.DANGER)
		"fusion","base_pick": FusionMenu.draw(self)
		"fuse_prompt": FusionMenu.confirm(self)
		"nickname":
			box(area(353,45,734,304),LACQUER,COPPER,4,26)
			txt("给"+b.NAMES[b.team[who].kind]+"取名",720,84,31,GOLD)
			txt("最多 %d 个字，留空恢复物种名"%b.NICK_LIMIT,720,214,21,MUTED)
			name_input.position=pos(440,120)+Vector2(0,offset_y)
			use_button("cancel_dialog","取消",439,253,260,68)
			use_button("rename_yes","保存昵称",741,253,260,68,true)
		"release_list": release_list()
		"release_batch":
			var deployed=b.leader in selected or b.assist in selected
			var rare=selected.any(func(i): return b.team[i].hidden or b.form(b.team[i])!="")
			confirm_dialog("放生选中的 %d 只灵兽？"%selected.size(),"共获得 %d 枚融灵石，装备退回行囊"%b.release_value(selected),"batch_release_yes","确认放生")
			txt(("含出战灵兽   " if deployed else "")+("含特殊形态或隐藏天赋   " if rare else "")+"无法撤销",720,426,21,VoidMenu.DANGER)
		"convert":
			var u=b.marks[pick]
			confirm_dialog("转化 "+b.form(u)+b.NAMES[u.kind]+" 印记？","消耗 %d 灵币，获得 %d 枚融灵石"%[b.CONVERSION_COST,b.stone_yield(u,false)],"convert_yes","确认转化")
			txt(("隐藏天赋   " if u.hidden else "")+"印记将消失，不消耗契约令，无法撤销",720,426,21,VoidMenu.DANGER)
		"release":
			var u=b.team[who]
			confirm_dialog("放生 "+b.form(u)+b.display_name(u)+"  Lv.%d？"%u.lv,b.talent(u)+"    ·    幸运 %d"%u.luck,"release_yes","确认放生")
			txt("获得 %d 枚融灵石，装备退回行囊，无法撤销"%b.stone_yield(u,true),720,426,21,VoidMenu.DANGER)
		"stage": stage_info()
		"detail": equipment_detail()
		"upgrade_gear": smithy()
		"inscribe": inscription_menu()
		"marks": imprint_list()
		"batch_sell":
			confirm_dialog("出售选中的 %d 件装备？"%selected.size(),"共获得 %d 灵币    ·    确认后无法撤销"%batch_total(),"batch_yes","确认出售")
		"sell":
			var item=b.gear[sale_index]
			var detail=b.STAT[b.GEAR_STAT[item.id%4]]+" +%d    ·    获得 %d 灵币    ·    无法撤销"%[item.value,b.sale_price(sale_index)]
			confirm_dialog("出售 "+b.grade_name(item)+" · "+b.gear_name(item)+"？",detail,"sell_yes","确认出售")
			txt("评分 %d    "%b.gear_score(item)+"   ".join(item.perks.map(b.perk_name)),720,426,20,AQUA)
		"boon": boons()
		"seal": seal()
		"dex": dex()
		"team": roster()
		"moves": moves()
		"gear","supply","index","forge": equipment()
		"leave_prompt": confirm_dialog("还有 %d 件物品未拾取"%b.ground.size(),"结算后无法返回拾取","settle","结算")
		"discard":
			var u=b.marks[discard_index]
			confirm_dialog("丢弃 "+b.form(u)+b.NAMES[u.kind]+" 印记？","Lv.%d    "%u.lv+b.talent(u)+"    ·    无法撤销","discard_yes","丢弃")
		"lottery": lottery()
		"help": Handbook.draw(self)
		"pause","guide","win","loss": result()

func confirm_dialog(title,detail,key,accept):
	draw_rect(Rect2(0,-offset_y,W,H),Color("0b0d1ad9"))
	box(area(342,233,756,344),LACQUER,COPPER,4,24)
	txt(title,720,312,34,GOLD)
	txt(detail,720,389,24)
	use_button("cancel_dialog","取消",423,453,265,77)
	use_button(key,accept,752,453,265,77,true)

func draw_island(i):
	var at=chart.screen_point(chart.PLACES[MAP_SCENES[i]])
	var z=chart.zoom*chart.ISLAND_SCALE
	var rect=Rect2(at-Vector2(200,174)*z,Vector2(400,320)*z)
	if not rect.intersects(Rect2(0,-offset_y,W,664+offset_y)):
		return
	var tower=MAP_SCENES[i]=="tower"
	var chaos=MAP_SCENES[i]=="void"
	var lit=b.level>=b.VOID_LEVEL if chaos else (tower or i<=b.unlocked)
	var tex=islands[MAP_SCENES[i]]
	var tile=tex.get_size()*Vector2(.5,1)
	transform(at,0,Vector2(z,z*.27))
	disk(Vector2(0,216),175,Color("11375466"),Color("9afbf4aa"),5)
	draw_arc(Vector2(0,216),183,.22,2.61,64,Color("e7ffffab"),3,true)
	transform()
	if lit and (i==b.stage or tower or chaos):
		draw_texture_rect_region(tex,rect,Rect2(Vector2(tile.x,0),tile))
	draw_texture_rect_region(tex,rect,Rect2(Vector2.ZERO,tile),Color.WHITE if lit else Color("cbd8ec"))
	# Scale the painting freely but keep the two lines legible at both limits.
	var magnify=chart.label_scale()
	transform(at+Vector2(0,98*z),0,Vector2.ONE*magnify)
	var trim=GOLD if lit else Color("94c4cd")
	box(Rect2(-94,-32,188,75),Color("0c213772"),Color.TRANSPARENT,0,22)
	box(Rect2(-94,-36,188,73),Color("302137f7") if lit else Color("152c43f2"),trim,2,20)
	for side in [-1,1]:
		var x=side*71
		draw_colored_polygon(PackedVector2Array([Vector2(x,-20),Vector2(x+5,-13),Vector2(x,-6),Vector2(x-5,-13)]),trim)
	label("混沌虚空" if chaos else "通天塔" if tower else b.CHAPTERS[i],Vector2(0,-13),28,PAPER,0)
	label("主控 30 级" if chaos else "无尽练级" if tower else ("已通关" if b.completed(i) else recommended(i)),Vector2(0,17),21,GOLD if lit else Color("afe4e9"),0)
	transform()

func map_controls():
	var middle=Vector2(inset+116,296)
	box(Rect2(middle-Vector2(109,34),Vector2(218,68)),LACQUER,COPPER,3,32)
	for i in 3:
		var at=middle+Vector2(70*(i-1),0)
		buttons[["farther","home","closer"][i]]=Rect2(at-Vector2(35,34),Vector2(70,68))
		if i==1:
			draw_arc(at,13,0,TAU,32,AQUA,3,true)
			disk(at,4,AQUA)
			for dir in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
				draw_line(at+dir*11,at+dir*21,AQUA,3,true)
		else:
			var disabled=chart.zoom<=(chart.MIN_ZOOM+.001) if i==0 else chart.zoom>=chart.MAX_ZOOM-.001
			var tint=MUTED.darkened(.4) if disabled else GOLD
			draw_line(at-Vector2(13,0),at+Vector2(13,0),tint,5,true)
			if i==2:
				draw_line(at-Vector2(0,13),at+Vector2(0,13),tint,5,true)

func visible_islands():
	return (range(6,12) if outer else range(6))+[12,13]

func world():
	var sea_size=Vector2(2200,960)*maxf(1.0,maxf(W/2200,H/960))
	var drift=((chart.HOME-chart.center)*.12).clamp((Vector2(W,H)-sea_size)/2,(sea_size-Vector2(W,H))/2)
	pic("sea",Vector2(cx,405)+drift,sea_size,Color("8895ed") if outer else Color.WHITE)
	var route=visible_islands()
	for j in 5:
		var a=chart.screen_point(chart.PLACES[b.SCENES[route[j]]])
		var d=chart.screen_point(chart.PLACES[b.SCENES[route[j+1]]])
		for n in range(4,13):
			var pt=a.lerp(d,n/16.0)
			pt.x+=sin(PI*n/16)*31*chart.zoom
			disk(pt,3*chart.zoom,GOLD if route[j]<b.unlocked else Color("d9f8ff88"))
	for i in route:
		draw_island(i)
	var left=inset+28
	var right=W-inset-28
	box(Rect2(left+45,28,302,76),LACQUER,COPPER,3,30)
	disk(Vector2(left+53,68),53,DARK,GOLD,3)
	pic(portrait(b.primary().kind),Vector2(left+53,68),Vector2(102,102))
	label(b.display_name(b.primary())+"   Lv."+str(b.level),Vector2(left+223,53),23,PAPER,0)
	label("助战  "+(b.display_name(b.team[b.assist]) if b.partner>=0 else "待结契"),Vector2(left+223,84),21,AQUA,0)
	buttons.portrait=Rect2(left,11,352,112)
	pic("plaque",pos(720,48),Vector2(495,95))
	var coast="外 海" if outer else "内 海"
	txt(coast,687,48,33,GOLD)
	txt("切换",787,49,21,AQUA)
	art("forward",842,48,34)
	buttons.coast=area(545,8,350,84)
	box(Rect2(right-432,27,334,73),LACQUER,COPPER,3,32)
	label(drop_bonus(),Vector2(right-343,64),22,AQUA,0)
	pic("coin",Vector2(right-235,64),Vector2.ONE*48)
	label(str(b.coins),Vector2(right-151,64),27,GOLD,0)
	pic("help",Vector2(right-43,63),Vector2.ONE*91)
	buttons.help=Rect2(right-87,15,90,93)
	draw_rect(Rect2(0,664,W,H),Color("0c1932f7"))
	draw_line(Vector2(0,664),Vector2(W,664),COPPER,5)
	draw_line(Vector2(0,672),Vector2(W,672),Color("427281"),2)
	var span=(W-2*inset-343)/8.0
	for i in 8:
		var at=Vector2(inset+span*(i+.55),703)
		pic((SYMBOL+["team","shrine"])[i],at,Vector2.ONE*115)
		label((SECTION+["御兽","融灵台"])[i],at+Vector2(0,72),23,PAPER,4)
		buttons[(ENTRY+["team","fusion"])[i]]=Rect2(at-Vector2(span*.46,50),Vector2(span*.92,142))
		var badge=0
		if i==1:
			badge=b.marks.size()
		if badge>0:
			disk(at+Vector2(34,-32),20,Color("cc3322"),GOLD,2)
			label(str(badge),at+Vector2(34,-32),22,Color.WHITE,0)
	var btn=Rect2(right-292,689,288,94)
	box(btn,Color("cf4a22"),GOLD,4,27)
	box(btn.grow(-8),Color.TRANSPARENT,Color("e28d41"),2,22)
	pic("fight",btn.get_center()-Vector2(83,0),Vector2.ONE*78)
	label("出发",btn.get_center()+Vector2(34,-14),33,PAPER,4,Color("822f1b"))
	label(b.CHAPTERS[b.stage],btn.get_center()+Vector2(34,21),22,PAPER,2,Color("822f1b"))
	map_controls()
	buttons.main=btn
	if b.team.size()==1 and b.marks.size()>0 and b.tokens[4]>0 and b.marks[0].kind==0:
		var gift=Vector2(left+82,177)
		box(Rect2(gift-Vector2(80,33),Vector2(160,66)),LACQUER,GOLD,2,32)
		pic("gift",gift-Vector2(40,0),Vector2.ONE*83)
		portrait_at(0,gift+Vector2(40,0),61)
		buttons.gift=Rect2(gift-Vector2(82,42),Vector2(164,84))

func tower_info():
	heading("通天塔","无尽挑战   ·   仅获取经验")
	box(area(128,182,570,465),DARK,COPPER,3,18)
	draw_texture_rect_region(textures.tower,area(133,187,560,455),Rect2(552,0,996,810))
	draw_texture_rect_region(islands.tower,area(192,256,440,352),Rect2(0,0,800,640))
	txt("第 1 层    ·    敌人 Lv.%d"%b.level,997,245,32,GOLD)
	line(748,299,516)
	for i in 3:
		art(["fight","team","pouch"][i],777,363+i*88,72)
		txt(["清场自动登层，敌人逐层升级","主控与助战各获一份击杀经验","特殊形态必得印记，其余无掉落"][i],1040,363+i*88,25)
	txt("随时暂停返回山海图，保留经验",1012,612,23,AQUA)
	use_button("team","调整阵容",248,661,330,73)
	use_button("start","进入通天塔",798,661,420,73,true)

func stage_info():
	heading(b.CHAPTERS[b.stage],"第 %d 关     ·     "%(b.stage+1)+recommended(b.stage))
	var boss=b.WAVES[b.stage][2][0]
	box(area(128,182,565,365),DARK,COPPER,3,16)
	pic(b.SCENES[b.stage],pos(410,364),Vector2(554,351))
	disk(pos(408,348),133,Color("15344a77"),PAPER,2)
	beast(boss,408,338+sin(clock*3)*5,250)
	label("首领   "+b.NAMES[boss]+"  ·  "+b.ELEMENT[boss],pos(410,504),34,GOLD,6)
	txt(b.HINT[b.stage],410,585,26)
	var passed=b.completed(b.stage)
	txt("已通关" if passed else "尚未通关",410,631,22,AQUA if passed else MUTED)
	txt("此地出没",1024,209,31,GOLD)
	var kinds=[]
	for group in b.WAVES[b.stage]:
		for k in group:
			if not kinds.has(k):
				kinds.append(k)
	for i in kinds.size():
		var k=kinds[i]
		var x=1024+(i-(kinds.size()-1)*.5)*minf(108,500.0/(kinds.size()-1))
		portrait_at(k,pos(x,291),minf(82,486.0/(kinds.size()-1)))
		art("el"+b.ELEMENT[k],x,350,43)
	line(741,389,560)
	for i in 6:
		var icon="gear"+str(b.gear_region(b.stage)*4+i) if i<3 else ["token2","stone"+str(b.STONE[boss]-12),"pill"][i-3]
		art(icon,790+94*i,444,75)
	txt("融灵石、灵铁   ·   "+drop_bonus(),1024,523,22,AQUA)
	var mult=b.factor(b.spell()[1],b.ELEMENT[boss])
	art("move"+str(b.primary().move),900,596,58)
	art("forward",972,596,45)
	portrait_at(boss,pos(1042,596),58)
	txt("×"+str(mult),1135,596,27,AQUA if mult>1 else GOLD)
	use_button("team","调整阵容",250,669,320,69)
	use_button("hard","试炼  ·  双倍灵币" if passed else "通关解锁试炼",726,654,286,80,false,passed,24)
	use_button("start","开启挑战",1036,654,255,80,true)

func boons():
	heading("山海试炼","灵币双倍，通关额外获得一枚玄令")
	for i in 3:
		var x=133+i*397
		var mid=x+190
		band(x,204,378,497)
		disk(pos(mid,312),77,DARK,COPPER,3)
		art(["sword","dash","seal"][i],mid,312,113)
		txt(["破釜","踏风","同心"][i],mid,431,37,GOLD)
		txt(["攻击提高 35%","速度提高 17%","战意积累翻倍"][i],mid,492,25)
		txt(["最大生命降低 25%","回蓝加快，闪避冷却缩短","助战生命越高，合击越强"][i],mid,542,23,AQUA)
		use_button("boon"+str(i),"选择并开战",x+46,590,286,78,true,i!=2 or b.assist>=0)

func form_color(u):
	if u.bless>=0:
		return GOLD
	return Color("ff926e") if u.size>0 else Color("79e6ff")

func form_badge(u,x,y):
	var tint=form_color(u)
	box(area(x-48,y-15,96,30),DARK,tint,2,12)
	txt(b.form(u)+"形" if u.bless<0 else b.form(u)+"光",x,y,19,tint)

func specimen(u,x,y,h):
	var k=u.kind
	art("aureole",x,y,h*1.43)
	if b.form(u)!="":
		var center=pos(x,y)
		var tint=form_color(u)
		var radius=h*.64
		disk(center,radius,Color(tint,.11),Color(tint,.6),2)
		for i in 8:
			var a=clock*.38+TAU*i/8
			var at=center+Vector2.RIGHT.rotated(a)*radius
			var length=(.038+.014*sin(clock*4+i))*h
			draw_arc(center,radius+6,a+.12,a+.6,18,Color(tint,.85),2,true)
			draw_line(at-Vector2.UP*length,at+Vector2.UP*length,tint,3,true)
			draw_line(at-Vector2.RIGHT*length,at+Vector2.RIGHT*length,tint,3,true)
	halo(u,pos(x,y+h*.39))
	var h_display=h*lerpf(1,u.scale,.46)
	if k==3:
		beast(k,x,y+3*sin(clock*3),h_display)
	else:
		pose(k,pos(x,y+h_display*.48),h_display,1,rest_frame(k,clock))

func radar(values,center,radius,ink,labels,compact=false):
	var axes=PackedVector2Array()
	var shape=PackedVector2Array()
	for i in 5:
		var axis=Vector2.UP.rotated(i*TAU/5)*radius
		axes.append(axis)
		shape.append(center+axis*values[i]/10.0)
		draw_line(center,center+axis,Color(ink,.4),1.5,true)
	for ring in range(1,6):
		var loop=PackedVector2Array()
		for axis in axes:
			loop.append(center+axis*ring/5.0)
		loop.append(loop[0])
		draw_polyline(loop,Color(ink,.55 if ring==5 else .21),2,true)
	draw_colored_polygon(shape,Color(ink,.26))
	shape.append(shape[0])
	draw_polyline(shape,ink,3,true)
	var offsets=[Vector2(0,-108),Vector2(139,-30),Vector2(103,77),Vector2(-103,77),Vector2(-139,-30)]
	if compact:
		offsets=[Vector2(0,-74),Vector2(100,-20),Vector2(84,52),Vector2(-84,52),Vector2(-100,-20)]
	for i in 5:
		disk(shape[i],4 if compact else 5,GOLD,ink if compact else DARK,1)
		label(b.STAT[i]+" "+str(values[i]),center+offsets[i],20 if compact else 22,(ink if compact else GOLD) if values[i]==10 else labels,0)

func iv_radar(u,owned=false):
	radar(u.iv,pos(736,507) if owned else pos(817,284),88.0,AQUA,PAPER)
	if owned:
		txt("个体值",736,593,21,AQUA)
		var stats=b.stats(u)
		txt("战力  %d"%b.combat_power(u),1090,428,24,GOLD)
		for i in 5:
			var y=457+i*32
			art(["hp","mp","gear7","sword","armor"][i],982,y,32)
			txt(b.STAT[i],1053,y,21,MUTED)
			txt(stats[i],1185,y,24,PAPER)
		return
	txt("个体值",817,370,21,AQUA)
	line(1010,179,262)
	txt("Lv.%d  ·  战力 %d"%[u.lv,b.combat_power(u)],1142,203,23,GOLD)
	var a=b.stats(u)
	for i in 5:
		var y=238+31*i
		art(["hp","mp","gear7","sword","armor"][i],1057,y,32)
		txt(b.STAT[i],1121,y,21,MUTED)
		txt(a[i],1220,y,23,PAPER)

func seal():
	var field=b.drop_rate(b.DROP_CHANCE[0])*b.FIELD_WEIGHTS.mark
	var boss=b.drop_rate(b.DROP_CHANCE[1])*b.BOSS_WEIGHTS.mark
	heading("契约台","印记   小怪 %s%%   ·   首领 %s%%   ·   特殊形态必得"%[String.num(field,2),String.num(boss,2)])
	if b.marks.is_empty():
		art("seal",720,331,176)
		txt("暂无印记",720,488,35,GOLD)
		txt("击败灵兽有机会获得印记和契约令，记得走近拾取。",720,549,25)
		use_button("world","回山海图",570,620,300,78,true)
		return
	pick=clampi(pick,0,b.marks.size()-1)
	use_button("discard","丢弃",128,178,86,76)
	var u=b.marks[pick]
	specimen(u,369,356,206)
	if b.form(u)!="":
		form_badge(u,369,194)
	if b.marks.any(func(mark): return b.form(mark)!=""):
		use_button("special_mark","特殊形态",469,178,145,58,true,true,21)
	txt(b.form(u)+b.NAMES[u.kind]+"  ·  "+b.ELEMENT[u.kind],369,529,34,GOLD)
	txt(b.talent(u),369,581,22,AQUA)
	txt("印记  %d / %d"%[pick+1,b.marks.size()],369,646,24)
	if b.marks.size()>1:
		menu_icon("prior","prev",area(147,606,135,80),pick>0)
		menu_icon("later","next",area(456,606,135,80),pick+1<b.marks.size())
	iv_radar(u)
	line(642,388,654)
	for i in 5:
		var x=659+i*131
		band(x,403,116,143,i==rank)
		art("token"+str(i),x+58,444,77)
		txt(b.TOKENS[i]+" ×"+str(b.tokens[i]),x+58,493,23)
		txt(["×1","×1.5","×2","×5","必成"][i],x+58,526,21,GOLD)
		buttons["rank"+str(i)]=area(x,401,116,147)
	art("seal",833,591,55)
	txt("+",882,591,28,GOLD)
	art("token"+str(rank),933,591,55)
	art("forward",1000,591,42)
	txt("%.1f%%"%[b.chance(u,rank)*100],1095,591,30,GOLD)
	use_button("contract","使用"+b.TOKENS[rank]+"令结契",663,637,292,72,true,b.tokens[rank]>0)
	use_button("convert","转化  ·  %d 灵币"%b.CONVERSION_COST,979,637,309,72,false,b.coins>=b.CONVERSION_COST,24)
	txt("结契后放生得 %d 枚"%b.stone_yield(u,true),809,730,20,AQUA)
	txt("直接得 %d 枚融灵石"%b.stone_yield(u,false),1134,730,20,GOLD)
	txt(b.form_info(u),369,714,20,form_color(u) if b.form(u)!="" else MUTED)

func combo_demo(k,feet,height,step,beat):
	pose(k,feet,height,1,combo_frame(k,step,beat))
	if k in b.RANGED_BASIC:
		if beat>.15:
			var travel=(beat-.15)/.85
			var origin=b.basic_tip(k,step,feet,1,height)
			transform(origin+Vector2(90*travel,0),0,Vector2.ONE*(1-travel*.75))
			spell_shape(b.ELEMENT[k],18+step*3)
			transform()
	else:
		melee_trail(k,feet,1,step,beat,height/(EMBER_HEIGHT*EMBER_SCALE if k==3 else 166.0))

func dex():
	heading("灵兽志","已点亮  %d / %d    ·    结契或进化可点亮图鉴"%[b.seen.size(),b.KINDS.size()])
	var order=[3,0,8,1,9,2,4,5,6,7]+range(10,b.KINDS.size())
	pager(ceili(order.size()/10.0),686,121,390)
	for i in mini(10,order.size()-page*10):
		var k=order[i+page*10]
		var x=114+207*(i%2)
		var y=170+102*floori(i/2.0)
		var owned=b.seen.has(k)
		band(x,y,196,96,k==kind)
		portrait_at(k,pos(x+49,y+50),79,owned or k==kind)
		txt(b.NAMES[k],x+142,y+34,24,GOLD if k==kind else PAPER)
		art("check" if owned else "lock",x+142,y+71,38)
		buttons["kind"+str(k)]=area(x,y,196,96)
	var lit=b.seen.has(kind)
	var el=b.ELEMENT[kind]
	var at=pos(931,450)
	pic("silk",at,Vector2(800,560))
	var pigment=Color("492939")
	var accent=Color("a6392a")
	txt("灵兽  %02d"%(order.find(kind)+1),667,251,25,Color("905731"))
	txt(b.NAMES[kind],667,309,41,pigment)
	box(area(627,345,80,44),accent,Color("db7755"),2,8)
	art("el"+el,667,367,45)
	var duration=3*DEMO_BEAT if preview_combo else SKILL_DEMO
	var t=duration-maxf(0,preview_until-clock)
	var base=pos(969,488)
	transform(base,0,Vector2(1,.15))
	disk(Vector2.ZERO,103,Color("17334e45"))
	transform()
	var animating=clock<preview_until
	var step=mini(3,1+floori(t/DEMO_BEAT))
	var dy=sin(clock*4)*6.0 if kind in b.FLYING or kind==4 else 0.0
	var feet=base+Vector2(0,dy)
	var height=222.0 if kind==3 else 252.0
	if animating and preview_combo:
		combo_demo(kind,feet,height,step,fposmod(t,DEMO_BEAT)/DEMO_BEAT)
	else:
		pose(kind,feet,height,1,attack_frame(t/SKILL_DEMO) if animating else rest_frame(kind,clock))
		if animating and t>=.34 and t<.95:
			signature_fx(kind,feet,(t-.34)/.61)
	box(area(596,420,156,56),LACQUER,GOLD,2,22)
	sigil(b.signature(kind),pos(625,448),45)
	txt("演示"+b.MOVES[b.signature(kind)][0],695,448,22,GOLD)
	box(area(596,482,156,54),LACQUER,AQUA,2,22)
	txt("第 %d 击"%step if animating and preview_combo else "三段连击",674,509,23,AQUA)
	buttons.combo=area(590,479,170,61)
	buttons.show=area(590,213,668,265)
	radar(b.BASE[kind],pos(746,617),59.0,accent,pigment,true)
	txt("种族值",746,680,20,accent)
	draw_line(pos(895,546),pos(895,682),Color("cf985b"),2)
	txt(b.STORY[kind],1080,554,19,pigment)
	txt(b.basic_style(kind)+"    ·    专属  "+b.MOVES[b.signature(kind)][0],1080,589,22,accent)
	var where=[]
	for i in b.WAVES.size():
		for row in b.WAVES[i]:
			if row.has(kind):
				where.append(str(i+1))
				break
	txt("出没关卡   "+"、".join(where),1080,620,19,pigment)
	txt(b.Styles.hint(kind),1080,680,16,pigment)
	txt("契约率 %d%%"%roundi(b.RATE[kind]*100)+"    ·    掉落  "+b.MOVES[b.STONE[kind]][0]+"石",1080,650,19,accent)
	if lit:
		transform(pos(1211,249),.13)
		box(Rect2(-26,-25,52,50),Color.TRANSPARENT,accent,3,6)
		label("契",Vector2.ZERO,34,accent,0)
		transform()

func release_list():
	var gain=b.release_value(selected)
	heading("批量放生","已选 %d 只    ·    可得 %d 枚融灵石"%[selected.size(),gain])
	for j in 10:
		var i=page*10+j
		if i>=b.team.size():
			break
		var u=b.team[i]
		var x=125+j%2*606
		var y=174+floori(j/2.0)*95
		var locked=u.get("locked",false)
		band(x,y,584,86,i in selected)
		portrait_at(u.kind,pos(x+50,y+43),70)
		art("el"+b.ELEMENT[u.kind],x+81,y+66,34)
		var role="主控" if i==b.leader else ("助战" if i==b.assist else "#"+str(i+1))
		txt(role+"  "+b.form(u)+b.display_name(u),x+275,y+25,22,GOLD)
		txt("Lv.%d    战力 %d    "%[u.lv,b.combat_power(u)]+("隐 · " if u.hidden else "")+b.gift(u),x+275,y+60,20,AQUA)
		if locked:
			art("lock",x+532,y+42,49)
		else:
			txt("+%d 枚"%b.stone_yield(u,true),x+473,y+43,21)
			if i in selected:
				art("check",x+546,y+43,49)
			else:
				draw_circle(pos(x+546,y+43),16,MUTED,false,2,true)
			buttons["release_pick"+str(i)]=area(x,y,584,86)
	pager(ceili(b.team.size()/10.0))
	txt("跨页勾选，至少保留一只",751,711,23,MUTED)
	use_button("release_review","放生所选",1010,670,282,72,true,gain>0)

func roster():
	var pair="主控幸运 %d"%b.primary().luck
	if b.assist>=0:
		pair+="   助战 %d"%b.team[b.assist].luck
	heading("御兽",pair+"    ·    "+drop_bonus())
	for j in 5:
		var idx=page*5+j
		if idx>=b.team.size():
			break
		var unit=b.team[idx]
		var y=179+j*97
		band(121,y,386,88,idx==who)
		portrait_at(unit.kind,pos(174,y+44),72)
		var special=b.form(unit)!=""
		if special:
			draw_arc(pos(174,y+44),38,0,TAU,48,form_color(unit),4,true)
			form_badge(unit,446,y+63)
		art("el"+b.ELEMENT[unit.kind],204,y+66,39)
		if unit.get("locked",false):
			art("lock",142,y+20,34)
		txt(b.display_name(unit),306,y+26,23,GOLD)
		txt("Lv.%d   战力 %d"%[unit.lv,b.combat_power(unit)],311,y+61,19,AQUA)
		txt("主控" if idx==b.leader else ("助战" if idx==b.assist else "#"+str(idx+1)),446,y+25,21)
		if not special:
			txt("隐藏天赋" if unit.hidden else b.ELEMENT[unit.kind]+"系",446,y+61,18,MUTED)
		buttons["unit"+str(idx)]=area(121,y,386,87)
	pager(ceili(b.team.size()/5.0))
	var u=b.team[who]
	specimen(u,661,237,105)
	txt(b.display_name(u)+"  Lv."+str(u.lv),945,190,25,GOLD)
	var locked=u.get("locked",false)
	use_button("lock_unit","解锁" if locked else "加锁",1084,166,99,47,locked,true,21)
	use_button("rename","改名",1194,166,99,47,false,true,21)
	xp_bar(u,pos(841,217),386)
	txt(b.talent(u),1035,256,21,AQUA)
	txt(b.form_info(u),1035,286,20,form_color(u) if b.form(u)!="" else MUTED)
	use_button("lead","当前主控" if who==b.leader else "设为主控",814,310,219,62,who!=b.leader,who!=b.leader,24)
	use_button("assist","正在助战" if who==b.assist else "设为助战",1048,310,216,62,false,who!=b.leader and who!=b.assist,24)
	txt(b.NAMES[u.kind]+" · "+b.basic_style(u.kind),662,328,19,PAPER)
	txt("幸运 %d/%d"%[u.luck,b.MAX_LUCK],662,357,19,AQUA)
	txt(b.Styles.hint(u.kind),1060,398,19,GOLD)
	line(550,378,753)
	iv_radar(u,true)
	var full=u.lv>=b.MAX_LEVEL
	var amount=mini(b.PILL_XP,b.xp_needed(u)-u.xp) if u.lv==b.MAX_LEVEL-1 else b.PILL_XP
	var pill_label="已满级" if full else "服用  +%d    ×%d"%[amount,b.pills]
	use_button("pill","     "+pill_label,548,621,265,58,true,b.pills>0 and not full,21)
	art("pill",581,650,51)
	var evo=b.evo_target(u.kind)
	var eligible=(u.kind==0 and u.lv>=4) or (u.kind==1 and b.essence>=1)
	var desc="无后续进化"
	if evo>=0:
		desc="进化为"+b.NAMES[evo]+("  ·  需4级" if u.kind==0 else "  ·  雷晶 %d/1"%b.essence)
	use_button("evolve",desc,827,621,236,58,eligible,eligible,19)
	use_button("release","已锁" if locked else "放生",1073,621,87,58,false,b.team.size()>1 and not locked,21)
	use_button("release_list","批量放生",1173,621,129,58,false,b.team.size()>1,21)
	use_button("moves","    招式 · "+b.MOVES[u.move][0],548,688,265,58,false,true,22)
	art("move"+str(u.move),586,717,53)
	use_button("gear","装备",827,688,84,58,false,true,21)
	use_button("fusion","融灵台",920,688,101,58,false,true,21)
	use_button("team_stars","星痕修炼",1032,688,128,58,false,true,21)
	use_button("marks","印记 "+str(b.marks.size()),1173,688,129,58,true,true,21)

func moves():
	var u=b.team[who]
	heading("招式","点击招式学习或切换   ·   同属性技能石威力 +50%")
	var m_id=u.move
	var lv=b.move_level(u,m_id)
	var current=b.effective_move(u,m_id)
	beast(u.kind,312,259,162)
	txt(b.display_name(u)+"   ·   "+b.ELEMENT[u.kind]+"系",312,370,25,GOLD)
	txt(b.talent(u),312,407,19)
	line(129,438,368)
	txt(current[0]+"   Lv.%d"%lv,312,471,28,GOLD)
	var full=lv==b.MOVE_CAP
	var next_lv=mini(lv+1,b.MOVE_CAP)
	var power="威力 %d"%current[2]
	var mana="法力 %d"%b.skill_cost(u)
	if not full:
		power+=" → %d"%b.effective_move(u,m_id,next_lv)[2]
		mana+=" → %d"%b.skill_cost(u,next_lv)
	txt(power,216,519,21,AQUA)
	txt(mana,405,519,21,AQUA)
	if not full:
		var stone=b.move_stone(m_id)
		art("stone"+str(stone-12),163,576,48)
		var count=b.stones[stone-12]
		txt(b.MOVES[stone][0]+"石 %d/1"%count,250,576,20,PAPER if count else MUTED)
		txt("%d 灵币"%(lv*b.MOVE_COST),410,576,22,GOLD if b.coins>=lv*b.MOVE_COST else MUTED)
	use_button("upgrade_move","已满级" if full else "升级至 Lv.%d"%next_lv,153,620,318,71,true,b.can_upgrade_move(who,m_id),25)
	txt("每级增加 %d%% 基础威力和 %d 点基础消耗"%[roundi(b.MOVE_POWER_STEP*100),b.MOVE_MANA_STEP],312,723,19,MUTED)
	var list=[b.signature(u.kind),10,11]
	for i in 8:
		if b.compatible(u.kind,12+i) or u.learned.has(12+i):
			list.append(i+12)
	for j in list.size():
		var m=list[j]
		var data=b.effective_move(u,m)
		var x=522+400*(j%2)
		var y=179+92*floori(j/2.0)
		var learned=b.allowed(u).has(m)
		var from_stone=m>=12 and m<12+b.stones.size()
		var can=learned or (from_stone and b.stones[m-12]>0)
		var how="种族专属" if m==b.signature(u.kind) else ("2 级领悟" if m==10 else "5 级领悟")
		if from_stone:
			how="已习得" if learned else "学习需石   %d/1"%b.stones[m-12]
		band(x,y,383,82,m==u.move)
		art("move"+str(m),x+32,y+25,47)
		var name_text=data[0]+" · "+data[1]
		if learned:
			name_text+=" Lv.%d"%b.move_level(u,m)
		txt(name_text,x+139,y+25,20,Color(b.COLORS[data[1]]))
		var match_bonus=b.matching_stone(u,m)
		if match_bonus:
			how="同系 +50%" if learned else "同系  石 %d/1"%b.stones[m-12]
		txt(how,x+299,y+25,20,GOLD if match_bonus else MUTED)
		var desc=b.EFFECT[data[3]]
		if data[1]!="雷":
			desc+=" · "+b.IMPACT[data[1]]
		else:
			desc=b.IMPACT[data[1]]
		txt("威力 %d  "%data[2]+desc,x+165,y+59,20,GOLD if match_bonus else PAPER)
		art("check" if u.move==m else ("wear" if learned else ("book" if can else "lock")),x+350,y+58,42)
		if can:
			buttons["skill"+str(m)]=area(x,y,383,82)

func imprint_list():
	heading("灵兽印记","共 %d 枚    ·    特殊形态优先展示"%b.marks.size())
	var ids=[]
	for special in [true,false]:
		for i in range(b.marks.size()-1,-1,-1):
			if (b.form(b.marks[i])!="")==special:
				ids.append(i)
	page=clampi(page,0,maxi(0,ceili(ids.size()/6.0)-1))
	for j in 6:
		var n=page*6+j
		if n>=ids.size():
			break
		var i=ids[n]
		var u=b.marks[i]
		var x=125+605*(j%2)
		var y=179+157*floori(j/2.0)
		band(x,y,585,143,b.form(u)!="")
		portrait_at(u.kind,pos(x+65,y+70),94)
		txt(b.form(u)+b.NAMES[u.kind]+"   Lv.%d"%u.lv,x+309,y+32,27,GOLD)
		txt(b.form_info(u),x+341,y+75,19,PAPER)
		txt(b.talent(u),x+341,y+111,20,AQUA)
		art("forward",x+544,y+31,39)
		buttons["imprint"+str(i)]=area(x,y,585,143)
	txt("尚无印记，击败特殊形态必得" if ids.is_empty() else "点选印记，前往契约台",385,699,24,AQUA)
	pager(ceili(ids.size()/6.0),668,836,470)

func batch_total():
	var total=0
	for idx in selected:
		total+=b.sale_price(idx)
	return total

func smithy():
	var item=b.gear[detail_index]
	var r=target_grade
	heading("锻造升阶","保留淬炼进度、附加属性及战斗词条")
	equipment_panel(detail_index,128,"锻造原件",false)
	art("supply",270,590,64)
	txt("灵铁   %d / %d"%[b.ore,b.ORE_COST[r]],455,590,27,AQUA if b.ore>=b.ORE_COST[r] else VoidMenu.DANGER)
	txt("巡游击杀或抽奖可得灵铁",415,683,23,MUTED)
	for i in range(1,5):
		var x=738+(i-1)*146
		band(x,177,133,83,r==i)
		txt(b.TOKENS[i]+"阶",x+66,218,26,GRADE_COLORS[i] if i>item.grade else MUTED)
		if i>item.grade:
			buttons["grade"+str(i)]=area(x,177,133,83)
	var cap=b.gear_cap(item,r)
	var value=item.value+cap-b.gear_cap(item)
	txt(b.STAT[b.GEAR_STAT[slot]]+"   +%d   →   +%d"%[item.value,value],1024,312,30,GRADE_COLORS[r])
	var extras="五行随主属性成长" if slot==3 else "至少 %d 条附加属性"%mini(3,r+1)
	txt("淬炼上限   %d    ·    %s"%[cap,extras],1024,364,23,AQUA)
	line(751,405,546)
	txt("升阶不消耗图纸",1024,477,26,GOLD)
	txt("要添加战斗词条，请在装备详情点「用图纸」",1024,534,22,PAPER)
	var active=b.can_upgrade(detail_index,r)
	use_button("craft","确认锻造 · "+b.TOKENS[r]+"阶" if active else "材料不足",790,647,462,78,true,active)

func inscription_menu():
	var item=b.gear[detail_index]
	var full=item.perks.size()==b.PERK_CAP
	heading("装备图纸","每张随机一条    ·    凡阶至图纸品阶等概率")
	equipment_panel(detail_index,128,"当前装备",false)
	txt("选择图纸    ·    仅混沌虚空掉落",415,551,23,GOLD)
	for i in range(1,5):
		var x=128+(i-1)*146
		band(x,592,134,108,plan_rank==i)
		txt(b.TOKENS[i]+"阶",x+67,623,24,GRADE_COLORS[i])
		txt("×%d"%b.plans[i],x+67,667,23,PAPER if b.plans[i]>0 else MUTED)
		buttons["plan"+str(i)]=area(x,592,134,108)
	txt("请选择要覆盖的词条" if full else "新词条将填入第 %d 格"%(item.perks.size()+1),1024,218,28,GOLD)
	for i in b.PERK_CAP:
		var y=265+87*i
		var filled=i<item.perks.size()
		var chosen=i==replace_perk or (not full and i==item.perks.size())
		band(744,y,560,74,chosen)
		txt("第 %d 格"%(i+1),810,y+37,22,PAPER)
		if filled:
			var id=item.perks[i]
			txt(b.perk_text(id),1081,y+37,20,GRADE_COLORS[id >> 1])
		else:
			txt("新增" if chosen else "空位",1081,y+37,22,AQUA if chosen else MUTED)
		if full:
			buttons["replace"+str(i)]=area(744,y,560,74)
	var names=[]
	for i in plan_rank+1:
		names.append(b.TOKENS[i])
	txt("可能品阶    "+"  /  ".join(names),1024,557,22,AQUA)
	var label="消耗 1 张"+b.TOKENS[plan_rank]+"阶图纸"
	if b.plans[plan_rank]==0:
		label="该阶图纸不足"
	elif full:
		label="请先指定覆盖位置" if replace_perk<0 else "确认覆盖第 %d 格 · 消耗 1 张"%(replace_perk+1)
	txt("确认后原词条消失，无法撤销" if full else "相同词条可叠加，装备品阶不变",1024,603,21,VoidMenu.DANGER if full else MUTED)
	use_button("apply_plan",label,775,646,496,78,true,b.can_inscribe(detail_index,plan_rank,replace_perk),24)

func matching():
	var items=[]
	var scores={}
	for i in b.gear.size():
		var it=b.gear[i]
		if it.id%4==slot and it.owner in [-1,who] and (grade_filter<0 or it.grade==grade_filter):
			items.append(i)
			if order==3:
				scores[i]=b.gear_score(it)
	items.sort_custom(func(a,c):
		if order==2:
			return a>c
		var l=b.gear[a]
		var r=b.gear[c]
		if order==3 and scores[a]!=scores[c]:
			return scores[a]>scores[c]
		if order==0 and l.grade!=r.grade:
			return l.grade>r.grade
		return l.value>r.value if l.value!=r.value else a>c)
	return items

func supplies():
	var items=[["pill","经验丹",b.pills],["essence","雷晶",b.essence],["seal","印记",b.marks.size()]]
	for i in 5:
		items.append(["token"+str(i),b.TOKENS[i]+"令",b.tokens[i]])
	for i in 8:
		items.append(["stone"+str(i),b.MOVES[12+i][0]+"石",b.stones[i]])
	items.append(["supply","灵铁",b.ore])
	items.append(["fusion","融灵石",b.fusion_stones])
	for i in range(1,5):
		items.append(["book",b.TOKENS[i]+"阶图纸",b.plans[i]])
	for i in items.size():
		var x=127+240*(i%5)
		var y=248+82*floori(i/5.0)
		var item=items[i]
		var owned=item[2]>0
		band(x,y,224,76,owned)
		art(item[0],x+45,y+38,64,Color.WHITE if owned else Color("737287"))
		txt(item[1],x+147,y+22,22,PAPER if owned else MUTED)
		txt("×%d"%item[2],x+147,y+55,23,GOLD if owned else MUTED)
		if bag_return=="" and i==2:
			buttons["marks"]=area(x,y,224,76)
	if bag_return=="":
		txt("点穿戴页的装备名称，再点「用图纸」",817,685,23,AQUA)
		use_button("gear","选择装备",1077,651,224,67,true)

func equipment_panel(idx,x,title,selected):
	var mid=x+287
	band(x,176,574,328,selected)
	txt(title,mid,210,26,GOLD if selected else AQUA)
	if idx<0:
		art(["sword","armor","ring","relic"][slot],mid,315,112,Color("a991a9"))
		txt("未穿戴"+b.SLOTS[slot],mid,419,25,MUTED)
		return
	var item=b.gear[idx]
	var region_id=floori(item.id/4.0)
	art("gear"+str(item.id),x+83,266,99)
	txt(b.grade_name(item)+" · "+b.gear_name(item),x+340,253,26,GRADE_COLORS[item.grade])
	txt(b.STAT[b.GEAR_STAT[slot]]+" +%d    上限 %d    评分 %d"%[item.value,b.gear_cap(item),b.gear_score(item)],x+340,291,22,GOLD)
	line(x+34,319,506)
	if slot==3:
		txt("五行成长 %.1f    "%(item.growth*.1)+b.item_summary(item),mid,345,20,AQUA)
		txt(b.TRAITS[region_id],mid,376,20,GOLD)
	else:
		txt(b.item_summary(item),mid,345,21,AQUA)
		if item.has("rare"):
			txt("稀有 · "+b.RARE[item.rare]+"    "+b.STAT[item.rare]+" +%d（已计入）"%(3*b.STAR_STEP[item.rare]),mid,376,20,GOLD)
		else:
			txt(b.SETS[region_id]+"套装   ·   附加属性 ×%d"%item.affixes.size(),mid,376,19,MUTED)
	for i in b.PERK_CAP:
		if i<item.perks.size():
			var id=item.perks[i]
			txt(b.perk_text(id),mid,408+31*i,20,GRADE_COLORS[id >> 1])
		else:
			txt("空词条  ·  可用图纸新增",mid,408+31*i,18,MUTED)
			break

func equipment_detail():
	var u=b.team[who]
	var worn=u.worn[slot]
	var removing=worn==detail_index
	var target=-1 if removing else detail_index
	var preview=u.duplicate(true)
	preview.worn[slot]=target
	heading("装备详情",b.display_name(u)+"    常驻战力  %d  →  %d"%[b.combat_power(u),b.combat_power(preview)])
	equipment_panel(worn,128,"当前穿戴",false)
	equipment_panel(target,738,"卸下后" if removing else "选中装备",true)
	var before=b.loadout_stats(u,bag_return!="" and (who==b.leader or b.in_void()))
	var after=b.loadout_stats(preview,bag_return!="" and (who==b.leader or b.in_void()))
	for i in 5:
		var x=248+i*236
		var diff=after[i]-before[i]
		txt(b.STAT[i],x,541,22,MUTED)
		var col=AQUA if diff>0 else (Color("ff9980") if diff<0 else PAPER)
		txt("%d  →  %d"%[before[i],after[i]],x,581,26,col)
		txt("%+d"%diff if diff else "持平",x,617,21,col if diff else MUTED)
	var item=b.gear[detail_index]
	var locked=item.get("locked",false)
	use_button("back_detail","回到列表",128,658,248,74)
	use_button("lock_item","解锁" if locked else "锁定",396,658,212,74)
	if bag_return=="":
		use_button("upgrade_gear","天阶" if item.grade==4 else "升阶",628,658,128,74,false,item.grade<4 and not locked,23)
		use_button("inscribe","用图纸",770,658,158,74,false,not locked,23)
	use_button("wear"+str(detail_index),"卸下" if removing else ("穿戴" if worn<0 else "替换装备"),948,658,363,74,true)

func inspect_item(idx):
	if idx<0 or idx>=b.gear.size() or b.gear[idx].owner not in [-1,who]:
		return
	detail_index=idx
	slot=b.gear[idx].id%4
	mode="detail"
	clear_input()
	buttons.clear()

func equipment():
	var u=b.team[who]
	var field=bag_return!=""
	heading({"gear":"行囊","supply":"行囊","index":"藏器录","forge":"炼宝炉"}[mode],"战斗暂停" if field else "藏器  %d / 24"%b.catalog.size())
	var tabs=["gear","supply"] if field else ["gear","supply","index","forge"]
	var step=1200.0/tabs.size()
	for j in tabs.size():
		var left_x=128+step*j
		var active=tabs[j]==mode
		band(left_x,165,step-14,76,active)
		art(["armor","supply","armory","jar"][j],left_x+step*.5-60,203,63)
		txt(["穿戴","物品","藏器录","炼宝炉"][j],left_x+step*.5+30,203,25,GOLD if active else PAPER)
		buttons[tabs[j]]=area(left_x,165,step-14,76)
	if mode=="supply":
		supplies()
		return
	if mode=="gear":
		portrait_at(u.kind,pos(227,331),147)
		txt(b.display_name(u)+"  Lv."+str(u.lv),444,285,23,GOLD)
		var stat=b.GEAR_STAT[slot]
		txt(b.STAT[stat]+" %d   战力 %d"%[b.loadout_stats(u,field and (who==b.leader or b.in_void()))[stat],b.combat_power(u)],444,325,21,AQUA)
		if field:
			use_button("swap_target","助战" if who==b.leader else "主控",332,353,230,58,false,b.assist>=0,23)
		else:
			use_button("team","切换灵兽",332,353,230,58,false,true,23)
		for i in 4:
			var y=432+i*74
			var item=u.worn[i]
			band(127,y,449,66,i==slot)
			var icon="gear"+str(b.gear[item].id) if item>=0 else ["sword","armor","ring","relic"][i]
			art(icon,175,y+33,62,Color.WHITE if item>=0 else Color("b09bb4"))
			if item>=0:
				txt(b.TOKENS[b.gear[item].grade]+" · "+b.gear_name(b.gear[item])+" +"+str(b.gear[item].value),380,y+32,22,GRADE_COLORS[b.gear[item].grade])
			else:
				txt(b.SLOTS[i],377,y+32,24,MUTED)
			buttons["slot"+str(i)]=area(127,y,449,66)
		var items=matching()
		var stat_icon=["sword","armor","hp","mp"][slot]
		page=clampi(page,0,maxi(0,ceili(items.size()/4.0)-1))
		txt(b.SLOTS[slot]+" ×"+str(items.size()),680,276,21,MUTED)
		use_button("filter","全部品阶" if grade_filter<0 else b.TOKENS[grade_filter]+"阶",761,249,160,54,false,true,21)
		use_button("sort",["品阶优先","主属性","最新获得","评分优先"][order],934,249,161,54,false,true,21)
		use_button("batch","退出多选" if batch else "批量出售",1107,249,197,54,batch,true,21)
		for j in 4:
			if j+page*4>=items.size():
				break
			var id=items[j+page*4]
			var item=b.gear[id]
			var y=307+j*88
			var locked=item.get("locked",false)
			band(616,y,688,78,id in selected if batch else item.owner==who)
			art("gear"+str(item.id),659,y+39,65)
			if locked:
				art("lock",681,y+56,32)
			txt(b.TOKENS[item.grade]+" · "+b.gear_name(item),804,y+23,21,GRADE_COLORS[item.grade])
			art(stat_icon,927,y+23,35)
			txt("+"+str(item.value),974,y+23,22)
			var desc="评分 %d   ·   "%b.gear_score(item)
			desc+="  ".join(item.perks.map(b.perk_name)) if item.perks else b.item_summary(item)
			txt(desc,849,y+56,16 if desc.length()>22 else 18,AQUA)
			if batch:
				if b.sale_price(id)>0:
					buttons["select"+str(id)]=area(616,y,688,78)
					art("check" if id in selected else "coin",1090,y+39,47)
					txt("%d 灵币"%b.sale_price(id),1204,y+39,23,GOLD)
				else:
					txt("已穿戴" if item.owner==who else "已锁定",1150,y+39,22,MUTED)
			else:
				buttons["detail"+str(id)]=area(616,y,395,78)
				if not field:
					var available=not locked and item.grade<4
					use_button("smith"+str(id),"升阶" if item.grade<4 else "天阶",1014,y+8,90,62,available,available,21)
				if item.owner==-1 and not locked:
					use_button("sell"+str(id),"售 %d币"%b.sale_price(id),1111,y+8,106,62,false,true,19)
				else:
					txt("已穿戴" if item.owner==who else "已锁定",1164,y+39,20,AQUA)
				menu_icon("wear"+str(id),"remove" if item.owner==who else "wear",area(1222,y+2,76,74))
		if items.is_empty():
			art(["sword","armor","ring","relic"][slot],955,393,93,Color("9d8197"))
			txt("暂无可用"+b.SLOTS[slot],955,483,25,MUTED)
			if grade_filter>=0:
				use_button("unfilter","显示全部品阶",817,525,290,72,true)
			elif not field:
				use_button("index","查看获取途径",817,525,290,72,true)
		var worn=u.worn[slot]
		if batch:
			use_button("sell_many","出售 %d 件 · %d币"%[selected.size(),batch_total()],615,676,244,59,true,not selected.is_empty(),21)
		elif worn>=0:
			var target=b.gear[worn]
			var price=b.temper_cost(target)
			var capped=target.value>=b.gear_cap(target)
			use_button("temper","已淬满" if capped else "淬炼 +1  ·  %d币"%price,615,676,238,59,true,not capped and b.coins>=price,22)
		pager(ceili(items.size()/4.0),676,874,427)
		return
	var furnace=mode=="forge"
	var stride=69 if furnace else 80
	for j in 6:
		var y=255+j*stride
		band(124,y,327,stride-9,j==region and not (furnace and token_recipes))
		txt("%d   "%(j+1)+b.CHAPTERS[j],286,y+(stride-9)*.5,24)
		buttons["region"+str(j)]=area(124,y,327,stride-9)
	if furnace:
		band(124,669,327,60,token_recipes)
		art("token2",191,699,53)
		txt("道具合成",311,699,25,GOLD)
		buttons.recipes=area(124,669,327,60)
		if token_recipes:
			combine_menu()
			return
	if mode=="index":
		for i in 4:
			var id=region*4+i
			var y=263+i*115
			band(486,y,818,103,b.catalog.has(id))
			art("gear"+str(id),549,y+51,85)
			txt(b.item_name(id),738,y+33,27,GOLD)
			txt(b.STAT[b.GEAR_STAT[i]]+" +%d ~ %d"%b.span(id),979,y+33,24)
			art("check" if b.catalog.has(id) else "lock",1211,y+40,53)
			txt(b.CHAPTERS[region]+"、"+b.CHAPTERS[6+b.OUTER_SETS.find(region)]+"掉落" if i<3 else "同套三件合成    ·    "+b.TRAITS[region],915,y+74,22)
	else:
		var mats=b.materials(region)
		txt(b.SETS[region]+"套装   ·   "+b.TRAITS[region],897,277,26,GOLD)
		txt("随机单五行或双五行（20%）    ·    成长率 1.0 至 2.0",897,318,22,AQUA)
		for i in 3:
			var x=627+267*i
			art("gear"+str(region*4+i),x,394,98)
			var item=b.gear[mats[i]] if mats[i]>=0 else null
			txt(b.item_name(region*4+i)+(" +%d"%item.value if item else ""),x,462,24)
			if item:
				var n=0
				for stat in item.affixes:
					txt(b.STAT[stat]+" +"+str(item.affixes[stat]),x,496+n*27,21,AQUA)
					n+=1
			else:
				txt("缺少闲置装备",x,502,22,MUTED)
		txt("仅用未锁定的闲置凡阶，排除虚空装备和用过图纸的装备",896,599,21)
		use_button("make","合成  "+b.item_name(region*4+3),509,632,390,82,true,not mats.has(-1))
		use_button("gear","去行囊选装备升阶",919,632,368,82)

func combine_menu():
	txt("契约令合成",895,282,30,GOLD)
	txt("每次消耗三枚同阶令和灵币，炼成一枚高阶令",895,325,22,MUTED)
	for i in b.TOKEN_COST.size():
		var y=353+96*i
		band(483,y,824,85)
		art("token"+str(i),535,y+43,70)
		txt(b.TOKENS[i]+"令 ×3",648,y+27,23,GRADE_COLORS[i])
		txt("持有 %d"%b.tokens[i],648,y+59,19,PAPER if b.tokens[i]>=3 else MUTED)
		art("forward",765,y+43,46)
		art("token"+str(i+1),855,y+43,70)
		txt(b.TOKENS[i+1]+"令 ×1",960,y+27,23,GRADE_COLORS[i+1])
		txt("持有 %d"%b.tokens[i+1],960,y+59,19,MUTED)
		use_button("combine"+str(i),"合成 · %d 灵币"%b.TOKEN_COST[i],1066,y+11,221,63,true,b.can_combine(i),21)

func draw_machine(spinning):
	var center=pos(376,362)
	var rim=Color("642334")
	var red=Color("ae3432")
	var spin=0.0
	if spinning:
		spin=1.0-smoothstep(0.0,.82,clock-spin_start)
	disk(center,178,rim,GOLD,5)
	disk(center,164,Color("154353"),COPPER,5)
	disk(center,155,Color("256377"),AQUA,2)
	var colors=[Color("bc4955"),Color("7072cd"),Color("1da791"),Color("cf7637")]
	var seats=[Vector2(-49,-80),Vector2(49,-80),Vector2(-99,1),Vector2(0,0),
		Vector2(99,1),Vector2(-49,82),Vector2(49,82)]
	for i in seats.size():
		var arm=seats[i].rotated(TAU*spin*2)
		var at=center+arm
		if i!=3 and spin>0:
			draw_arc(center,arm.length(),arm.angle(),arm.angle()+sin(PI*spin)*.9,16,Color(GOLD,.42),13,true)
		at.y+=sin(clock*2+i*3)*3
		disk(at+Vector2(0,4),42,DARK)
		disk(at,39,colors[i%4],GOLD,3)
		art(b.PRIZES[i%b.PRIZES.size()].icon,at.x-x0,at.y,61)
		disk(at+Vector2(-20,-21),6,Color("ffffffad"))
	draw_arc(center,143,3.57,4.25,24,Color("ffffff91"),9,true)
	box(area(276,181,200,37),red,GOLD,4,18)
	art("el火",376,192,66)
	box(area(201,473,350,211),rim,GOLD,4,35)
	box(area(214,487,324,182),red,COPPER,3,28)
	box(area(182,462,388,31),rim,GOLD,4,15)
	box(area(178,658,396,39),rim,GOLD,4,17)
	for i in 11:
		disk(pos(211+i*33,477),6,GOLD if not spinning or (i+int(clock*16))%2 else COPPER)
	art("coin",288,553,66)
	txt(str(b.DRAW_COST)+" 灵币",288,612,24,GOLD)
	transform(pos(452,575),TAU*spin)
	disk(Vector2.ZERO,64,rim,GOLD,4)
	disk(Vector2.ZERO,51,Color("26445a"),COPPER,3)
	box(Rect2(-20,-56,40,112),Color("f89e42"),GOLD,4,18)
	disk(Vector2.ZERO,14,rim,GOLD,3)
	transform()

func starburst(at,radius,t,color):
	var alpha=1-t
	draw_arc(at,radius*(.32+.68*t),0,TAU,60,Color(color,alpha),4,true)
	for i in 16:
		var ray=Vector2.RIGHT.rotated(TAU*i/16+.24*t)
		var tip=at+ray*radius*(.34+t*(.57+.24*sin(i*12.8)))
		draw_line(tip-ray*radius*.28*alpha,tip,Color(color,.68*alpha),3,true)
		if i%2==0:
			var size_px=radius*.093*alpha
			draw_line(tip-Vector2.UP*size_px,tip+Vector2.UP*size_px,Color(PAPER,alpha),3,true)
			draw_line(tip-Vector2.RIGHT*size_px,tip+Vector2.RIGHT*size_px,Color(PAPER,alpha),3,true)

func prize_color(drop):
	if drop.type=="ore":
		return COPPER
	if drop.type=="token":
		return [Color("bcabff"),Color("ff947e"),GOLD][drop.rank-2]
	return {"coin":GOLD,"fusion":Color("9df5c8"),"pill":AQUA,"stone":Color("7fcaff"),"gear":Color("e9abff")}[drop.type]

func draw_capsule(elapsed):
	var t=smoothstep(.18,REVEAL_AT,elapsed)
	var at=pos(376,362).lerp(pos(953,410),t)-Vector2(0,sin(PI*t)*117)
	var radius=34+t*35
	for i in 18:
		var a=i*2.4+elapsed*6
		var r=(1-t)*(92+12*(i%5))+66
		var p=pos(953,410)+Vector2.from_angle(a)*r
		draw_arc(pos(953,410),r,a-.38,a,14,Color(AQUA if i%2 else GOLD,.57),3,true)
		disk(p,3+i%3,PAPER)
	for i in 3:
		var a=elapsed*7+TAU*i/3
		draw_arc(at,radius+14,a,a+1.65,28,GOLD,4,true)
	if t>0:
		for j in range(13,0,-1):
			var v=maxf(0,t-j*.019)
			var trail=pos(376,362).lerp(pos(953,410),v)-Vector2(0,sin(PI*v)*117)
			disk(trail,radius*(1-j*.063),Color(GOLD,.19))
	disk(at,radius*1.32,Color(GOLD,.14))
	disk(at,radius,Color("c43b32"),GOLD,5)
	draw_arc(at,radius*.87,PI,TAU,36,Color("ff9161"),8,true)
	draw_line(at-Vector2(radius,0),at+Vector2(radius,0),GOLD,7,true)
	pic("reward",at,Vector2.ONE*radius*1.37)

func reveal_prizes(elapsed):
	if elapsed<REVEAL_AT:
		draw_capsule(elapsed)
		return
	var single=prizes.size()==1
	for i in prizes.size():
		var drop=prizes[i]
		var t=clampf((elapsed-REVEAL_AT-i*CARD_GAP)/POP_TIME,0,1)
		var color=prize_color(drop)
		var at=pos(956,379) if single else pos(681+137*(i%5),324+179*floori(i/5.0))
		if not single:
			var card=Rect2(at-Vector2(62,70),Vector2(124,162))
			box(card,PLATE if t>0 else DARK,color if t>0 else HAIR,2,16)
			if t==0:
				pic("reward",at+Vector2(0,10),Vector2.ONE*67,Color("997b96"))
				continue
		var scale_px=1+pow(t-1,3)*2.7+pow(t-1,2)*1.7
		var size_px=149 if single else 83
		var rare=drop.type=="token" and drop.rank>=3
		if single or rare:
			var radius=123 if single else 49
			for j in 12:
				var a=clock*.42+TAU*j/12
				var peak=radius*(1.19+.13*sin(clock*4+j))
				var points=PackedVector2Array([at,at+Vector2.from_angle(a-.15)*peak,at+Vector2.from_angle(a+.15)*peak])
				draw_colored_polygon(points,Color(color,.19))
		transform(at,clock*(.9 if rare else .35))
		pic("aureole",Vector2.ZERO,Vector2.ONE*size_px*(1.66 if single else 1.29),color)
		transform()
		if t<1:
			starburst(at,175 if single else 81,t,color)
		if rare:
			for j in 6:
				var angle=j*TAU/6+clock
				disk(at+Vector2.from_angle(angle)*size_px*.52,3+sin(clock*6+j),GOLD)
		pic(loot_icon(drop),at,Vector2.ONE*size_px*scale_px)
		if single:
			txt(b.loot_name(drop),956,533,34,color)
			if drop.type=="gear":
				txt(b.STAT[b.GEAR_STAT[drop.item.id%4]]+" +%d    "%drop.item.value+b.item_summary(drop.item),956,580,21,AQUA)
			else:
				txt("本次净消耗 %d 灵币"%(b.DRAW_COST-drop.count) if drop.type=="coin" else "已放入行囊",956,580,24,AQUA)
		else:
			label(b.loot_name(drop),at+Vector2(0,61),22,color,0)

func lottery():
	heading("抽奖机","每抽 %d 灵币   ·   奖品直接放入行囊"%b.DRAW_COST)
	var spinning=clock<spin_until
	draw_machine(spinning)
	txt("奖品与概率" if show_pool else ("抽取中…" if spinning else "本次获得"),930,209,31,GOLD)
	if spinning:
		use_button("skip","跳过动画",1115,175,176,63,false,true,23)
	elif not prizes.is_empty():
		use_button("pool","查看结果" if show_pool else "查看概率",1115,175,176,63,false,true,23)
	if show_pool:
		for i in b.PRIZES.size():
			var prize=b.PRIZES[i]
			var x=617+346*(i%2)
			var y=246+68*floori(i/2.0)
			band(x,y,331,62)
			art(prize.icon if prize.type!="gear" else "gear"+str(b.gear_region(b.unlocked)*4),x+47,y+31,58)
			txt(prize.name,x+151,y+31,23)
			txt("%d%%"%prize.weight,x+278,y+31,24,GOLD)
		txt("装备套系  "+b.SETS[b.gear_region(b.unlocked)]+"   ·   幸运值不影响抽奖",956,602,21,AQUA)
	else:
		reveal_prizes(clock-spin_start)
	for i in 2:
		var price=b.DRAW_COST*(1 if i==0 else 10)
		var can=b.coins>=price
		var words=("单抽" if i==0 else "十连抽")+"   %d 灵币"%price
		use_button("draw_one" if i==0 else "draw_ten",words,618+346*i,633,330,87,i==0,can and not spinning,25)
	if b.coins<b.DRAW_COST:
		txt("还差 %d 灵币可单抽"%(b.DRAW_COST-b.coins),376,730,22,GOLD)

func reward_icon(tag):
	if tag=="融灵石":
		return "fusion"
	if tag=="经验丹":
		return "pill"
	if tag=="雷晶":
		return "essence"
	if tag.ends_with("印记"):
		for i in b.NAMES.size():
			if tag.ends_with(b.NAMES[i]+"印记"):
				return portrait(i)
		return "seal"
	if tag.ends_with("图纸"):
		return "book"
	if tag=="灵铁":
		return "supply"
	if tag.ends_with("令"):
		return "token"+str(b.TOKENS.find(tag.right(2).left(1)))
	for i in 8:
		if tag==b.MOVES[12+i][0]+"石":
			return "stone"+str(i)
	for i in 24:
		if tag==b.item_name(i):
			return "gear"+str(i)
	return "pouch"

func result():
	var won=mode=="win"
	var paused=mode in ["guide","pause"]
	var u=b.primary()
	var place="通天塔   ·   第 %d 层"%(b.wave+1) if b.tower else b.CHAPTERS[b.stage]+("   ·   试炼" if b.trial else "   ·   巡游")
	if b.in_void():
		place="混沌虚空   ·   第 %d 波"%(b.wave+1)
	heading("歇一歇" if paused else ("通关" if won else "惜败"),place)
	specimen(u,361,363,225)
	var levels="Lv.%d"%u.lv if u.lv==b.start_level else "Lv.%d  至  %d级"%[b.start_level,u.lv]
	txt(b.display_name(u)+"    "+levels,361,556,30,GOLD)
	xp_bar(u,pos(184,583),355)
	var gains="主控经验 +%d"%b.xp_gain
	if b.assist>=0:
		gains+="    助战 +%d"%b.ally_xp_gain
	txt("星痕 +%d   装备 +%d   图纸 +%d"%[b.rift.dust,b.rift.items,b.rift.get("plans",0)] if b.in_void() else gains,361,627,23,AQUA)
	if paused:
		art("move"+str(u.move),688,242,92)
		txt(b.spell()[0]+"   ·   "+b.EFFECT[b.spell()[3]],925,241,29,GOLD)
		art("mp",1126,241,45)
		txt(b.cost(),1188,241,25)
		art("hp",701,345,57)
		txt("%d / %d"%[b.hp,b.max_hp],818,345,26)
		art("mp",986,345,57)
		txt("%d / %d"%[b.mp,b.max_mp],1103,345,26)
		if b.partner>=0:
			portrait_at(b.partner,pos(707,438),74)
			art("move"+str(b.team[b.assist].move),794,438,66)
			txt(b.display_name(b.team[b.assist])+"   ·   "+b.MOVES[b.team[b.assist].move][0],1014,438,25,AQUA)
		else:
			txt("未设助战",908,438,24,MUTED)
		line(607,507,600)
		menu_icon("audio","mute" if quiet else "sound",area(701,534,118,97))
		menu_icon("bag","backpack",area(995,534,118,97))
	elif b.tower:
		art("aureole",930,363,309)
		draw_texture_rect_region(islands.tower,area(760,220,340,272),Rect2(0,0,800,640))
		txt("击败 %d 只灵兽    ·    最高 %d 连击"%[b.kills,b.best],930,516,29,GOLD)
		txt("挑战用时 %.1f 秒    ·    已保留经验"%b.now,930,576,24,AQUA)
	else:
		art("time",630,210,49)
		txt("%.1f s"%b.now,726,210,28,GOLD)
		txt("%d 连击"%b.best,922,210,28,GOLD)
		art("coin",1081,210,53)
		txt("+%d"%b.gain,1171,210,28,GOLD)
		txt("本次收获" if won else "已保留拾取的物品",912,278,24,AQUA)
		var tags=b.haul.keys()
		if tags.is_empty():
			txt("本次未拾取物品",920,437,26,MUTED)
		for j in 8:
			var idx=j+page*8
			if idx>=tags.size():
				break
			var x=557+379*(j%2)
			var y=321+66*floori(j/2.0)
			band(x,y,357,57)
			art(reward_icon(tags[idx]),x+41,y+28,54)
			txt(tags[idx]+"  ×"+str(b.haul[tags[idx]]),x+201,y+28,22)
		if tags.size()>8:
			pager(ceili(tags.size()/8.0),586,710,423)
	if b.in_void():
		var bonuses=[]
		for i in b.CARDS.size():
			if b.rift.cards[i]>0 and i!=2:
				bonuses.append(b.CARDS[i][0]+" ×"+str(b.rift.cards[i]))
		txt("   ".join(bonuses) if bonuses else "尚未选择持续强化",907,484,20,VoidMenu.LILAC)
		txt("再过 %d 波可撤离  ·  阵亡永久失去出战灵兽"%(5-b.wave%5),596,693,25,VoidMenu.DANGER)
		menu_icon("main","resume",area(1004,648,210,101))
		return
	menu_icon("world","map",area(214,645,288,107))
	menu_icon("retry","retry",area(633,655,175,88))
	if paused:
		menu_icon("main","resume",area(1004,648,210,101))
	else:
		use_button("main","下一关" if won and b.stage+1<b.CHAPTERS.size() else "整备队伍",946,659,346,77,true)


func edit_nickname():
	var u=b.team[who]
	# Android's native field handles IME composition and selection without
	# enabling touch-to-mouse emulation for the battle controls.
	if OS.has_feature("android"):
		var apply_name=func(value):
			if mode=="team" and is_same(b.team[who],u):
				b.rename_unit(who,value)
				save_game()
		if DisplayServer.dialog_input_text("给"+b.NAMES[u.kind]+"取名","最多 %d 个字，留空恢复物种名"%b.NICK_LIMIT,u.get("nickname",""),apply_name)==OK:
			return
	go("nickname")
	name_input=LineEdit.new()
	name_input.max_length=b.NICK_LIMIT
	name_input.placeholder_text=b.NAMES[b.team[who].kind]
	name_input.text=b.team[who].get("nickname","")
	name_input.alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_input.add_theme_font_override("font",FONT)
	name_input.add_theme_font_size_override("font_size",32)
	name_input.size=Vector2(560,68)
	name_input.position=pos(440,120)+Vector2(0,offset_y)
	name_input.clear_button_enabled=true
	name_input.text_submitted.connect(func(_value): action("rename_yes"))
	add_child(name_input)
	name_input.grab_focus()
	name_input.select_all()
	name_input.edit()

func go(screen):
	if is_instance_valid(name_input):
		name_input.release_focus()
		name_input.queue_free()
		name_input=null
	batch=false
	selected.clear()
	mode=screen
	if screen in ["fusion","base_pick"]:
		fusion_candidates=FusionMenu.candidates(b,who,screen=="base_pick",fusion_sort)
	page=0
	clear_input()
	buttons.clear()

func enter(hard=false,endless=false):
	b.trial=hard
	b.begin(endless)
	go("play")

func finish(won):
	page=0
	super.finish(won)
	if b.in_void():
		who=b.leader
		go("void_result")

func toggle_pause():
	if mode=="title":
		title_menu.back()
		return
	if mode=="world":
		return_to_title()
		return
	if mode in ["upgrade_gear","inscribe"]:
		inspect_item(detail_index)
		return
	if mode=="batch_sell":
		mode="gear"
		buttons.clear()
		return
	if mode=="gear" and batch:
		batch=false
		selected.clear()
		buttons.clear()
		return
	if mode=="marks":
		go(marks_back)
		if mode=="team":
			page=floori(who/5.0)
		return
	if mode=="seal" and marks_origin:
		marks_origin=false
		go("marks")
		page=marks_page
		return
	if mode=="detail":
		mode="gear"
		detail_index=-1
		buttons.clear()
		return
	if mode=="sell":
		close_sale()
		return
	if bag_return!="":
		var previous=bag_return
		bag_return=""
		go(previous)
		save_game()
		return
	match mode:
		"choices","gate": return
		"risk","stars": go("void")
		"fuse_prompt":
			mode="fusion"
		"release_batch": mode="release_list"
		"release_list","release","team_stars","fusion","base_pick","nickname":
			go("team")
			page=floori(who/5.0)
		"void","void_result": go("world")
		"discard","convert":
			discard_index=-1
			go("seal")
		"leave_prompt": go("play")
		"boon": go("stage")
		"moves":
			go("team")
			page=floori(who/5.0)
		"team","gear","supply","forge","index","seal","dex","lottery","stage","tower","help":
			go("world")
		"win","loss":
			go("world")
		_:
			super.toggle_pause()
	buttons.clear()

func close_sale():
	sale_index=-1
	mode="gear"
	page=mini(page,maxi(0,ceili(matching().size()/4.0)-1))
	clear_input()
	buttons.clear()

func action(key):
	if mode=="lottery" and key=="main" and clock<spin_until:
		key="skip"
	if mode=="title":
		title_menu.action(key)
		return
	if key=="title" and mode=="help":
		return_to_title()
		return
	if b.in_void() and not b.ended and key in ["world","retry","start","tower","team","void","stars"]:
		return
	if key=="gear" and mode in ["play","pause","guide"]:
		key="bag"
	if key!="contract":
		confirm_mark=false
	sound("tap")
	until=0.0
	var num=int(key.trim_prefix(key.rstrip("0123456789")))
	match key:
		"coast":
			if mode=="world":
				outer=not outer
				chart.reset()
				if outer and b.unlocked>=6:
					b.stage=b.unlocked
				elif not outer and b.stage>=6:
					b.stage=5
				if outer and b.unlocked<6:
					tell("通关九霄雷殿后开放外海")
		"bag":
			if bag_return!="" or mode in ["gear","supply"]:
				toggle_pause()
			else:
				bag_return=mode if mode in ["play","pause","guide"] else ""
				who=b.leader
				slot=0
				region=b.gear_region(b.stage)
				go("gear")
		"marks":
			if bag_return=="":
				marks_back=mode
				go("marks")
		"unfilter":
			grade_filter=-1
		"filter":
			var grades=[-1]
			for item in b.gear:
				if item.owner in [-1,who] and item.id%4==slot and item.grade not in grades:
					grades.append(item.grade)
			grades.sort()
			grade_filter=grades[(grades.find(grade_filter)+1)%grades.size()]
			page=0
			selected.clear()
		"sort":
			order=(order+1)%4
			page=0
		"batch":
			batch=not batch
			selected.clear()
		"sell_many":
			if mode=="gear" and batch and not selected.is_empty():
				mode="batch_sell"
		"batch_yes":
			if mode=="batch_sell":
				var paid=0
				for id in selected:
					paid+=b.sell(id)
				selected.clear()
				batch=false
				close_sale()
				tell("出售成功    灵币 +%d"%paid)
		"lock_item":
			if mode=="detail":
				var item=b.gear[detail_index]
				item.locked=not item.get("locked",false)
				tell("已锁定，禁止出售和锻造" if item.locked else "已解锁")
		"upgrade_gear":
			if mode=="detail" and bag_return=="" and b.gear[detail_index].grade<4:
				target_grade=b.gear[detail_index].grade+1
				mode="upgrade_gear"
		"inscribe":
			if mode=="detail" and bag_return=="" and not b.gear[detail_index].get("locked",false):
				replace_perk=-1
				plan_rank=1
				for i in range(1,5):
					if b.plans[i]>0:
						plan_rank=i
						break
				mode="inscribe"
		"apply_plan":
			if mode=="inscribe" and bag_return=="":
				var id=b.inscribe(detail_index,plan_rank,replace_perk)
				if id>=0:
					page=floori(matching().find(detail_index)/4.0)
					inspect_item(detail_index)
					sound("coin")
					tell("获得词条    "+b.perk_text(id))
		"craft":
			if mode=="upgrade_gear" and bag_return=="" and b.upgrade_item(detail_index,target_grade):
				grade_filter=-1
				page=floori(matching().find(detail_index)/4.0)
				inspect_item(detail_index)
				sound("coin")
				tell("锻造成功    "+b.grade_name(b.gear[detail_index])+" · "+b.gear_name(b.gear[detail_index]))
		"sell_yes":
			if mode=="sell":
				var price=b.sell(sale_index)
				close_sale()
				if price>0:
					sound("coin")
					tell("出售成功    灵币 +%d"%price)
		"swap_target":
			if bag_return!="" and b.assist>=0:
				who=b.assist if who==b.leader else b.leader
				page=0
		"leave_loot":
			if b.ground.is_empty():
				b.finish_looting()
			else:
				go("leave_prompt")
		"settle": b.finish_looting()
		"convert":
			if mode=="seal" and pick in range(b.marks.size()) and b.coins>=b.CONVERSION_COST:
				go("convert")
		"convert_yes":
			if mode=="convert":
				var gain=b.convert_mark(pick)
				pick=clampi(pick,0,maxi(0,b.marks.size()-1))
				go("seal")
				tell("融灵石 +%d"%gain if gain>0 else "转化失败")
		"discard":
			if mode=="seal" and pick>=0 and pick<b.marks.size():
				discard_index=pick
				go("discard")
		"discard_yes":
			if mode=="discard" and b.discard_mark(discard_index):
				pick=maxi(0,mini(discard_index,b.marks.size()-1))
				discard_index=-1
				go("seal")
				tell("印记已丢弃")
		"main":
			match mode:
				"world":
					outer=b.stage>=6
					go("stage")
				"pause","guide": toggle_pause()
				"stage": enter()
				"tower": enter(false,true)
				"win","loss":
					if mode=="win" and b.stage+1<b.CHAPTERS.size():
						b.stage+=1
						outer=b.stage>=6
						go("stage")
					else:
						who=b.leader
						go("team")
						page=floori(who/5.0)
				_: toggle_pause()
		"void","stars","team_stars": go(key)
		"risk":
			if mode=="void" and b.level>=b.VOID_LEVEL:
				go("risk")
		"challenge":
			if mode=="risk" and b.begin(false,true):
				go("play")
		"deeper":
			if mode=="gate":
				b.next_wave()
				go("play")
		"withdraw":
			if mode=="gate":
				b.withdraw()
		"rename":
			if mode=="team":
				edit_nickname()
		"rename_yes":
			if mode=="nickname":
				b.rename_unit(who,name_input.text)
				toggle_pause()
		"fusion":
			if mode in ["world","team"]:
				fusion_sort=0
				fusion_partner=-1
				if mode=="world":
					who=b.leader
					go("base_pick")
				else:
					go("fusion")
		"base_pick":
			if mode=="fusion":
				fusion_partner=-1
				go("base_pick")
		"fuse":
			if mode=="fusion" and fusion_partner>=0:
				mode="fuse_prompt"
				result_delay=.35
		"fuse_yes":
			if mode=="fuse_prompt":
				var merged=b.fuse(who,fusion_partner)
				if merged>=0:
					who=merged
					fusion_partner=-1
					go("team")
					page=floori(who/5.0)
					sound("coin")
					tell("融灵成功    "+b.form(b.team[who])+b.display_name(b.team[who]))
				else:
					mode="fusion"
					tell("无法融合，请检查灵兽和材料")
		"lock_unit":
			if mode=="team":
				var u=b.team[who]
				u.locked=not u.get("locked",false)
				tell("已加锁，防止误放生" if u.locked else "已解锁")
		"release_list":
			if mode=="team" and b.team.size()>1:
				go("release_list")
				page=floori(who/10.0)
		"release_review":
			if mode=="release_list" and b.release_value(selected)>0:
				mode="release_batch"
		"release":
			if mode=="team" and b.release_value([who])>0:
				go("release")
		"release_yes","batch_release_yes":
			if (mode=="release" and key=="release_yes") or (mode=="release_batch" and key=="batch_release_yes"):
				var gain=b.release_units([who] if mode=="release" else selected)
				who=b.leader
				go("team")
				page=floori(who/5.0)
				tell("融灵石 +%d，装备已退回行囊"%gain if gain>0 else "无法放生")
		"tower": go("tower")
		"start": enter(false,mode=="tower")
		"retry": enter(b.trial,b.tower)
		"hard":
			if b.completed(b.stage):
				go("boon")
		"back","back_detail","cancel_dialog": toggle_pause()
		"gift":
			pick=0
			rank=4
			go("seal")
		"world":
			if mode=="win" and not b.trial and b.stage+1<b.CHAPTERS.size() and b.stage<b.unlocked:
				b.stage+=1
				outer=b.stage>=6
				chart.reveal(b.SCENES[b.stage])
			go("world")
		"show","combo":
			preview_combo=key=="combo"
			preview_until=clock+(3*DEMO_BEAT if preview_combo else SKILL_DEMO)
		"audio": quiet=not quiet
		"lottery":
			prizes.clear()
			show_pool=true
			spin_until=0
			go("lottery")
		"draw_one","draw_ten":
			if mode!="lottery" or clock<spin_until:
				return
			var results=b.draw_prizes(1 if key=="draw_one" else 10)
			if results.is_empty():
				tell("灵币不足")
				return
			prizes=results
			show_pool=false
			spin_start=clock
			spin_until=clock+REVEAL_AT+CARD_GAP*(prizes.size()-1)+POP_TIME
			sound("coin")
		"skip":
			if mode=="lottery" and clock<spin_until:
				spin_start-=spin_until-clock+.01
				spin_until=clock
		"pool":
			if clock>=spin_until:
				show_pool=not show_pool
		"dex","gear","supply","team","moves","index","forge","seal","help":
			if mode in ["world","stage","tower","void"]:
				who=b.leader
				region=b.gear_region(b.stage)
			if key=="seal":
				marks_origin=false
				pick=0
				rank=4 if b.tokens[4]>0 and b.team.size()==1 else 0
			go(key)
			if key=="help":
				chapter=0
			if key=="forge":
				token_recipes=false
			if key=="dex":
				kind=b.primary().kind
				preview_until=-1.0
				page=floori(kind/10.0)
			if key=="team":
				page=floori(who/5.0)
		"lead":
			if b.assist==who:
				b.assist=b.leader
			b.leader=who
			tell("主控已换为 "+b.display_name(b.primary()))
		"assist":
			if b.leader!=who:
				b.assist=who
				tell("助战已换为 "+b.display_name(b.team[b.assist]))
		"contract":
			if b.marks.is_empty() or pick<0 or pick>=b.marks.size():
				return
			var u=b.marks[pick]
			if b.chance(u,rank)<1.0 and (u.hidden or b.form(u)!="") and not confirm_mark:
				confirm_mark=true
				tell("稀有个体，失败将失去印记。再次点击确认")
				return
			confirm_mark=false
			var outcome=b.contract(pick,rank)
			if outcome==1:
				sound("coin")
				who=b.team.size()-1
				go("team")
				page=floori(who/5.0)
				tell("结契成功   "+b.form(u)+b.NAMES[u.kind])
			elif outcome==0:
				tell("结契失败，印记已散去")
		"upgrade_move":
			if mode=="moves" and b.upgrade_move(who,b.team[who].move):
				var u=b.team[who]
				sound("coin")
				tell(b.MOVES[u.move][0]+" 升至 Lv.%d"%b.move_level(u,u.move))
		"recipes":
			if mode=="forge":
				token_recipes=true
		"make":
			var crafted=b.forge(region)
			if crafted>=0:
				sound("coin")
				slot=3
				grade_filter=-1
				go("gear")
				page=floori(matching().find(crafted)/4.0)
				inspect_item(crafted)
				tell("炼成 "+b.item_name(region*4+3)+"   ·   五行随淬炼成长")
		"pill":
			var before=b.team[who].lv
			var amount=b.use_pill(who)
			if amount>0:
				sound("coin")
				var after=b.team[who].lv
				var msg="经验 +%d"%amount
				if after>before:
					msg+="   升至 %d 级"%after
					if after in [2,5]:
						msg+="   领悟"+b.MOVES[10 if after==2 else 11][0]
				tell(msg)
		"temper":
			if b.temper(who,slot):
				if bag_return!="":
					b.update_equipment()
				sound("coin")
				tell("淬炼成功   "+b.SLOTS[slot]+"加成 +1")
		"evolve":
			if b.evolve(who):
				sound("roar")
				tell("进化成功   "+b.NAMES[b.team[who].kind])
		"earlier","later_page":
			if mode=="help":
				page=clampi(page+(1 if key=="later_page" else -1),0,Handbook.pages(chapter)-1)
		"next","prev":
			page=maxi(page+(1 if key=="next" else -1),0)
			if mode=="dex":
				page=mini(page,ceili(b.KINDS.size()/10.0)-1)
				kind=page*10 if page>0 else 3
				preview_until=-1.0
		"special_mark":
			for offset in range(1,b.marks.size()+1):
				var index=(pick+offset)%b.marks.size()
				if b.form(b.marks[index])!="":
					pick=index
					break
		"prior": pick-=1
		"later": pick+=1
		_:
			match key.rstrip("0123456789"):
				"chapter":
					if mode=="help" and num in range(Handbook.CHAPTERS.size()):
						chapter=num
						page=0
				"choose":
					if mode=="choices" and b.take_reward(num):
						go("gate" if b.phase==b.Phase.GATE else "play")
						result_delay=.22
				"upgrade":
					if mode in ["stars","team_stars"] and b.upgrade_star(num):
						sound("coin")
						tell("全体灵兽   "+b.STAT[num]+" +%d"%b.STAR_STEP[num])
				"isle":
					if num>b.unlocked:
						tell("先通关 "+b.CHAPTERS[num-1])
					else:
						b.stage=num
						go("stage")
				"imprint":
					if mode=="marks" and num<b.marks.size():
						marks_origin=true
						marks_page=page
						pick=num
						rank=0
						go("seal")
				"plan":
					if mode=="inscribe" and num in range(1,5):
						plan_rank=num
						replace_perk=-1
				"replace":
					if mode=="inscribe" and b.gear[detail_index].perks.size()==b.PERK_CAP:
						replace_perk=num
				"grade":
					if mode=="upgrade_gear" and num>b.gear[detail_index].grade and num<5:
						target_grade=num
				"release_pick":
					if mode=="release_list" and num>=0 and num<b.team.size() and not b.team[num].get("locked",false):
						if num in selected:
							selected.erase(num)
						elif selected.size()<b.team.size()-1:
							selected.append(num)
						else:
							tell("至少保留一只灵兽")
				"select":
					if batch and mode=="gear" and b.sale_price(num)>0:
						if num in selected:
							selected.erase(num)
						else:
							selected.append(num)
				"ivsort":
					if mode in ["fusion","base_pick"] and num<FusionMenu.SORTS.size():
						fusion_sort=num
						go(mode)
				"base":
					if mode=="base_pick" and num<b.team.size():
						who=num
						fusion_partner=-1
						go("fusion")
				"material":
					if mode=="fusion" and not b.fusion_cost(who,num).is_empty():
						fusion_partner=num
				"smith":
					if mode=="gear" and bag_return=="" and not batch and num in matching():
						var item=b.gear[num]
						if item.grade<4 and not item.get("locked",false):
							detail_index=num
							target_grade=item.grade+1
							mode="upgrade_gear"
				"detail": inspect_item(num)
				"slot":
					var same_slot=slot==num
					slot=num
					page=0
					selected.clear()
					if same_slot and not batch and b.team[who].worn[slot]>=0:
						inspect_item(b.team[who].worn[slot])
				"boon":
					b.blessing=num
					enter(true)
				"kind":
					kind=num
					page=floori(kind/10.0)
					preview_until=-1.0
				"combine":
					if mode=="forge" and token_recipes and bag_return=="" and b.combine_tokens(num):
						sound("coin")
						tell("炼成 "+b.TOKENS[num+1]+"令 ×1")
				"region":
					token_recipes=false
					region=num
				"unit": who=num
				"rank": rank=num
				"sell":
					if mode=="gear" and b.sale_price(num)>0:
						sale_index=num
						mode="sell"
						clear_input()
				"wear":
					if b.equip(who,num):
						if bag_return!="":
							b.update_equipment()
						if mode=="detail":
							toggle_pause()
				"skill":
					if b.set_move(who,num):
						tell("当前招式   "+b.MOVES[num][0])
	buttons.clear()
	save_game()
