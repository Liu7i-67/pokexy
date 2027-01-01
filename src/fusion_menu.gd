extends RefCounted

static func form_label(b,u):
	return b.form(u) if b.form(u)!="" else "普通"

static func identity(b,index):
	var u=b.team[index]
	return "#%d  %s  Lv.%d"%[index+1,b.display_name(u),u.lv]

static func draw(g):
	var b=g.b
	var choosing=g.mode=="base_pick"
	var u=b.team[g.who]
	var ids=[]
	var counts={}
	for i in b.team.size():
		var k=b.team[i].kind
		counts[k]=counts.get(k,0)+1
		if choosing or (i!=g.who and k==u.kind):
			ids.append(i)
	g.heading("融灵台","同种灵兽合二为一     ·     融灵石 ×%d"%b.fusion_stones)
	g.txt("选择保留的灵兽" if choosing else "选择融入的"+b.NAMES[u.kind],347,191,26,g.GOLD)
	for j in 5:
		var n=g.page*5+j
		if n>=ids.size():
			break
		var i=ids[n]
		var v=b.team[i]
		var y=222+j*88
		g.band(125,y,450,80,i==g.fusion_partner)
		g.portrait_at(v.kind,g.pos(174,y+40),68)
		g.txt(identity(b,i),361,y+24,22,g.GOLD)
		g.txt(form_label(b,v)+" · "+b.NAMES[v.kind]+"   "+b.gift(v),361,y+56,20,g.AQUA)
		if choosing:
			g.txt("×%d"%counts[v.kind],531,y+40,21,g.GOLD if counts[v.kind]>1 else g.MUTED)
		elif i==b.leader or i==b.assist:
			g.txt("主控" if i==b.leader else "助战",532,y+40,19,g.MUTED)
		g.buttons[("base" if choosing else "material")+str(i)]=g.area(125,y,450,80)
	g.pager(ceili(ids.size()/5.0),677,130,436)
	if choosing:
		g.art("shrine",958,288,175)
		g.txt("融灵传承",958,403,32,g.GOLD)
		g.txt("五项个体值分别从两只灵兽中随机继承",958,465,24)
		g.txt("保留较高等级、幸运、隐藏天赋及已学招式",958,508,23)
		g.txt("圣光可与体型共存，巨灵和玲珑随机留一种",958,551,23)
		g.txt("两只普通灵兽需 100 灵币和 2 枚融灵石",958,618,22,g.AQUA)
		g.txt("每只特殊体质另加 100 灵币和 2 枚融灵石",958,653,22,g.AQUA)
	else:
		g.txt("保留  "+identity(b,g.who),887,193,24,g.GOLD)
		g.use_button("base_pick","重选",1160,166,134,54,false,true,21)
		if ids.is_empty():
			g.txt("暂无同种灵兽",347,386,26,g.MUTED)
			g.txt("先去契约台结契另一只"+b.NAMES[u.kind],347,432,21,g.AQUA)
		if g.fusion_partner<0:
			g.specimen(u,961,360,193)
			g.txt(form_label(b,u)+" · "+b.NAMES[u.kind]+"    "+b.talent(u),961,525,22,g.GOLD)
			g.txt("个体值    "+"   ".join(u.iv.map(func(n): return str(n))),961,585,23)
			g.txt("选择同种灵兽，预览继承结果和所需材料",961,639,21,g.MUTED)
		else:
			preview(g,u,b.team[g.fusion_partner])
	g.txt("融灵石来自掉落、抽奖、转化和放生",958,728,21,g.MUTED)

static func preview(g,u,v):
	var b=g.b
	var price=b.fusion_cost(g.who,g.fusion_partner)
	var body="巨灵 / 玲珑" if u.size*v.size<0 else ("巨灵" if maxi(u.size,v.size)>0 else ("玲珑" if mini(u.size,v.size)<0 else ""))
	if maxi(u.bless,v.bless)>=0:
		body+="圣" if u.size*v.size>=0 else "（均带圣）"
	g.band(618,234,682,134)
	g.portrait_at(u.kind,g.pos(705,301),106)
	g.txt("融合后    %s   Lv.%d"%[body if body!="" else "普通",maxi(u.lv,v.lv)],1028,273,26,g.GOLD)
	g.txt("%s   ·   幸运 %d   ·   招式合并"%[b.TALENT[u.kind][int(u.hidden or v.hidden)],maxi(u.luck,v.luck)],1028,323,22,g.AQUA)
	g.txt("左为保留方，右为融入方，每项各有一半机会",959,402,22,g.MUTED)
	for i in 5:
		var x=687+i*136
		g.txt(b.STAT[i],x,447,22,g.PAPER)
		g.txt("%d 或 %d"%[u.iv[i],v.iv[i]],x,484,22,g.AQUA)
	g.line(627,518,667)
	var enough=b.coins>=price.coins and b.fusion_stones>=price.stones
	g.art("coin",711,563,51)
	g.txt("灵币 %d / %d"%[b.coins,price.coins],842,563,22,g.GOLD if b.coins>=price.coins else g.VoidMenu.DANGER)
	g.art("fusion",1026,563,51)
	g.txt("融灵石 %d / %d"%[b.fusion_stones,price.stones],1160,563,22,g.AQUA if b.fusion_stones>=price.stones else g.VoidMenu.DANGER)
	g.use_button("fuse","开始融合" if enough else "材料不足",751,610,413,76,true,enough)

static func confirm(g):
	var b=g.b
	var price=b.fusion_cost(g.who,g.fusion_partner)
	g.confirm_dialog("将 %s 融入 #%d？"%[identity(b,g.fusion_partner),g.who+1],
		"消耗 %d 灵币和 %d 枚融灵石，无法撤销"%[price.coins,price.stones],"fuse_yes","确认融合")
	g.txt("保留第一只的昵称和穿戴，第二只消失，装备退回行囊",720,426,20,g.VoidMenu.DANGER)
