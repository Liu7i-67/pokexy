extends RefCounted

const LILAC=Color("c9aeff")
const DANGER=Color("ff9789")
const SKY=preload("res://art/void.png")

static func members(b):
	var names=[]
	for i in [b.leader,b.assist]:
		if i>=0:
			names.append(b.display_name(b.team[i])+" Lv.%d"%b.team[i].lv)
	return "   /   ".join(names)

static func gate_art(g,x,y,w,h):
	g.box(g.area(x-3,y-3,w+6,h+6),g.DARK,LILAC,3,5)
	g.draw_texture_rect_region(SKY,g.area(x,y,w,h),Rect2(1050-w*.5,242-h*.5,w,h))
	for i in 8:
		var a=g.clock*.23+i*TAU/8
		var p=g.pos(x+w*.5,y+h*.5)+Vector2.RIGHT.rotated(a)*176
		g.disk(p,9,Color("ab7bff50"))
		g.disk(p,3,g.PAPER)

static func intro(g):
	var b=g.b
	g.heading("混沌虚空","最深纪录  %d 波     ·     星痕  %d"%[b.void_best,b.stardust])
	gate_art(g,130,188,516,390)
	g.txt(members(b),388,615,25,g.GOLD)
	g.txt("主控达到 30 级可入场",985,212,31,g.GOLD)
	for i in 3:
		var y=292+i*78
		g.art(["fight","reward","star"][i],725,y,66)
		g.txt(["第 6 波起加速、落雷，敌人获得词条","24 种强化卡，每波 5% 另获图纸","每 5 波可撤离，35% 刷出装备"][i],1023,y,25)
	g.box(g.area(684,516,619,107),Color("492334"),DANGER,2,15)
	g.txt("阵亡会永久失去主控和助战灵兽",994,548,27,DANGER)
	g.txt("已得装备、图纸与星痕保留，穿戴装备退回行囊",994,590,22,g.PAPER)
	g.use_button("team","调整阵容",129,659,249,74)
	g.use_button("stars","星痕修炼",395,659,251,74)
	g.use_button("risk","踏入虚空" if b.level>=b.VOID_LEVEL else "主控等级不足  ·  %d / 30"%b.level,738,659,502,74,true,b.level>=b.VOID_LEVEL)

static func stars(g):
	var b=g.b
	g.heading("星痕修炼","持有星痕  %d    ·    永久强化所有灵兽"%b.stardust)
	var center=g.pos(374,432)
	g.disk(center,223,Color("15172f"),LILAC,2)
	g.disk(center,208,Color("211e42"),Color("86689c"),2)
	g.disk(center,125,Color("251e49"),Color("966fb780"),2)
	for i in 30:
		var a=i*TAU/30+g.clock*.08
		g.disk(center+Vector2.RIGHT.rotated(a)*215,3 if i%3==0 else 1.5,g.GOLD)
	var axes=PackedVector2Array()
	for i in 5:
		axes.append(center+Vector2.UP.rotated(TAU*i/5)*183)
	for i in 5:
		g.draw_line(axes[i],axes[(i+2)%5],Color(LILAC,.58),3,true)
		g.draw_line(center,axes[i],Color(g.GOLD,.6),2,true)
	g.art("star",374,425,131+sin(g.clock*2)*6)
	for i in 5:
		var p=axes[i]
		g.disk(p,51,g.DARK,g.GOLD if b.star_ranks[i] else g.HAIR,3)
		g.pic(["hp","mp","gear7","sword","armor"][i],p,Vector2.ONE*75)
		g.label(b.STAR_NAMES[i],p+Vector2(0,59),24,g.PAPER)
		var y=185+109*i
		var n=b.star_ranks[i]
		g.band(643,y,664,96)
		g.txt(b.STAR_NAMES[i],716,y+32,26,g.GOLD)
		g.txt("%d / %d"%[n,b.STAR_CAP],716,y+68,20,g.MUTED)
		g.txt(b.STAT[i]+"  +%d"%(n*b.STAR_STEP[i]),926,y+29,24,g.AQUA)
		g.txt("每级 +%d"%b.STAR_STEP[i],926,y+66,21,g.PAPER)
		var full=n==b.STAR_CAP
		g.use_button("upgrade"+str(i),"已圆满" if full else "升级  %d 星痕"%b.star_cost(i),1068,y+14,220,68,true,not full and b.stardust>=b.star_cost(i),23)
	g.txt("通关虚空每一波均可获得星痕",375,704,23,LILAC)

static func choices(g):
	var b=g.b
	var depth=b.wave+1
	g.pic("void",g.pos(720,405),Vector2(maxf(2100,g.W),810))
	g.draw_rect(Rect2(0,-g.offset_y,g.W,g.H),Color("0c0923ae"))
	g.txt("第 %d 波已破   ·   选择一份奖励"%depth,720,78,39,g.GOLD)
	g.txt("星痕 +%d     ·     生命 %d / %d     ·     法力 %d / %d"%[b.rift.drop,b.hp,b.max_hp,int(b.mp),b.max_mp],720,142,24,g.PAPER)
	var prize=b.rift.get("prize")
	var count=3 if prize!=null else 2
	if b.rift.get("plan",0)>0:
		g.txt(b.TOKENS[b.rift.plan]+"阶图纸 +1  已入囊",1120,142,23,g.GOLD)
	for i in count:
		var x=720+420*i-210*(count-1)
		var gear=i==2
		var card=b.rift.choices[i] if not gear else -1
		var info=b.CARDS[card] if not gear else []
		var tint=g.GOLD if gear else g.AQUA
		g.box(g.area(x-190,196,380,480),Color("35233af7") if gear else Color("172438f7"),tint,3,24)
		g.box(g.area(x-181,205,362,462),Color.TRANSPARENT,Color(tint,.38),1,18)
		g.txt("永久装备   ·   评分 %d"%b.gear_score(prize) if gear else "强化卡   ·   本局",x,244,22,tint)
		g.disk(g.pos(x,344),78,Color(tint,.10),Color(tint,.5),2)
		for j in 6:
			var a=g.clock*.24+j*TAU/6
			g.draw_arc(g.pos(x,344),84,a,a+.88,24,Color(tint,.72),2,true)
		g.art("gear"+str(prize.id) if gear else info[2],x,344,122)
		g.txt(b.gear_name(prize) if gear else info[0],x,446,31,g.GOLD)
		if gear:
			g.txt(b.STAT[b.GEAR_STAT[prize.id%4]]+" +%d"%prize.value+("    稀有属性" if prize.has("rare") else "    三条附加属性"),x,497,23,LILAC)
			g.txt(b.item_summary(prize),x,533,17,g.PAPER)
			if not prize.perks.is_empty():
				g.txt(b.perk_text(prize.perks[0]),x,560,17,g.AQUA)
		else:
			g.txt(info[1],x,501,23,g.PAPER)
			g.txt("立即生效" if card==2 else "已选 %d 次"%b.rift.cards[card],x,544,21,g.MUTED)
		g.use_button("choose"+str(i),"收入行囊" if gear else "选取强化",x-134,581,268,66,gear)
	var exit_tip="选完奖励即可决定去留" if depth%5==0 else "再过 %d 波可安全离开"%(5-depth%5)
	g.txt(exit_tip+"     /     下一波 · "+b.void_pressure(depth+1),720,743,24,g.PAPER)

static func summary(g):
	var b=g.b
	var lost=not b.rift.lost.is_empty()
	var gate=g.mode=="gate"
	g.pic("void",g.pos(720,405),Vector2(maxf(2100,g.W),810))
	g.draw_rect(Rect2(0,-g.offset_y,g.W,g.H),Color("0d0b21a9"))
	g.box(g.area(251,118,938,574),g.LACQUER,g.COPPER,3,28)
	g.txt("虚空之门已开启" if gate else ("魂归星海" if lost else "平安归来"),720,198,42,DANGER if lost else g.GOLD)
	g.txt("已过 %d 波     ·     击败 %d 只灵兽"%[b.wave,b.kills],720,269,27,g.PAPER)
	g.line(353,318,734)
	g.art("star",468,369,64)
	g.txt("星痕 +%d"%b.rift.dust,600,369,29,g.GOLD)
	g.art("pouch",802,369,70)
	g.txt("装备 +%d   图纸 +%d"%[b.rift.items,b.rift.get("plans",0)],980,369,26,g.AQUA)
	if gate:
		g.txt("生命 %d / %d    ·    再坚持 5 波才能再次离开"%[b.hp,b.max_hp],720,454,25,g.PAPER)
		g.txt("继续挑战若阵亡，主控与助战将永久消失",720,508,23,DANGER)
		g.use_button("withdraw","安全离开",343,571,343,76,true)
		g.use_button("deeper","挑战第 %d 波"%(b.wave+1),753,571,343,76)
	else:
		g.txt("永久失去    "+"   /   ".join(b.rift.lost) if lost else members(b),720,454,27,DANGER if lost else g.PAPER)
		g.txt("队伍已空，新的 1 级焰灵加入了队伍" if b.rift.new_team else "星痕、图纸和装备已保留",720,510,23,g.MUTED)
		g.use_button("world","返回山海图",343,571,343,76)
		g.use_button("stars","星痕修炼",753,571,343,76,true)
