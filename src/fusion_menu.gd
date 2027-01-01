extends RefCounted

const SORTS=["编号","总值","形态","幸运","生命","法力","速度","攻击","防御"]

static func form_label(b,u):
	return b.form(u) if b.form(u)!="" else "普通"

static func identity(b,index):
	var u=b.team[index]
	return "#%d  %s  Lv.%d"%[index+1,b.display_name(u),u.lv]

static func total(u):
	return u.iv.reduce(func(a,n): return a+n,0)

static func score(u,order):
	match order:
		1: return total(u)
		2: return int(u.bless>=0)*2+int(u.size!=0)
		3: return u.luck
	return u.iv[order-4]

static func candidates(b,who,choosing,order):
	var ids=[]
	for i in b.team.size():
		if choosing or (i!=who and b.team[i].kind==b.team[who].kind):
			ids.append(i)
	if order>0:
		var scores={}
		for i in ids:
			scores[i]=score(b.team[i],order)
		ids.sort_custom(func(a,c):
			var left=scores[a]
			var right=scores[c]
			return left>right if left!=right else a<c)
	return ids

static func draw(g):
	var b=g.b
	var choosing=g.mode=="base_pick"
	var u=b.team[g.who]
	var ids=g.fusion_candidates
	var counts={}
	if choosing:
		for v in b.team:
			counts[v.kind]=counts.get(v.kind,0)+1
	g.heading("融灵台","同种灵兽合二为一     ·     融灵石 ×%d"%b.fusion_stones)
	g.txt("选择保留方" if choosing else "融入方 · "+b.NAMES[u.kind],222,193,24,g.GOLD)
	for j in 4:
		g.use_button("ivsort"+str(j),SORTS[j],350+84*j,165,78,55,j==g.fusion_sort,true,21)
	g.txt("个体值",203,247,19,g.MUTED)
	for k in 5:
		var x=286+k*72
		g.txt(b.STAT[k]+("·" if g.fusion_sort==4+k else ""),x,247,21,g.GOLD if g.fusion_sort==4+k else g.AQUA)
		g.buttons["ivsort"+str(4+k)]=g.area(x-36,222,72,49)
	g.txt("合计",659,247,20,g.GOLD)
	for j in 5:
		var n=g.page*5+j
		if n>=ids.size():
			break
		var i=ids[n]
		var v=b.team[i]
		var y=273+j*80
		g.band(111,y,580,74,i==g.fusion_partner)
		g.portrait_at(v.kind,g.pos(154,y+37),61)
		if v.get("locked",false):
			g.art("lock",177,y+56,27)
		g.txt(identity(b,i),314,y+20,20,g.GOLD)
		var role="主控" if i==b.leader else "助战" if i==b.assist else ""
		var tag="×%d"%counts[v.kind] if choosing else role
		g.txt(form_label(b,v)+"  "+("隐·" if v.hidden else "")+b.gift(v),530,y+20,19,g.AQUA if b.form(v)!="" or v.hidden else g.PAPER)
		g.txt(tag,659,y+20,18,g.MUTED)
		g.txt("幸%d"%v.luck,226,y+52,18,g.MUTED)
		for k in 5:
			var color=g.GOLD if v.iv[k]==10 else g.AQUA if not choosing and v.iv[k]>u.iv[k] else g.PAPER
			g.txt(v.iv[k],286+k*72,y+52,22,color)
		g.txt(total(v),659,y+52,23,g.GOLD)
		g.buttons[("base" if choosing else "material")+str(i)]=g.area(111,y,580,74)
	g.pager(ceili(ids.size()/5.0),681,119,561)
	if choosing:
		g.art("shrine",1012,283,171)
		g.txt("融灵传承",1012,396,32,g.GOLD)
		g.txt("五项个体值分别从两只灵兽中随机继承",1012,457,24)
		g.txt("保留较高等级、幸运、隐藏天赋及已学招式",1012,501,23)
		g.txt("圣光可与体型共存，巨灵和玲珑随机留一种",1012,545,23)
		g.txt("普通融合消耗 100 灵币和 2 枚融灵石",1012,607,22,g.AQUA)
		g.txt("每只特殊形态另加 100 灵币和 2 枚融灵石",1012,645,22,g.AQUA)
		g.txt("点属性名按该项排序，金色数字为满值",1012,712,21,g.MUTED)
		return
	g.txt("保留  "+identity(b,g.who),946,193,23,g.GOLD)
	g.use_button("base_pick","重选",1195,166,121,54,false,true,21)
	if ids.is_empty():
		g.txt("暂无同种灵兽",400,397,26,g.MUTED)
		g.txt("先去契约台结契另一只"+b.NAMES[u.kind],400,443,21,g.AQUA)
	if g.fusion_partner<0:
		g.specimen(u,1012,363,183)
		g.txt(b.form_info(u),1012,504,22,g.AQUA)
		g.txt(b.gift(u)+"    幸运 %d    个体总值 %d / 50"%[u.luck,total(u)],1012,549,22,g.GOLD)
		for k in 5:
			g.txt(b.STAT[k]+" "+str(u.iv[k]),790+k*112,602,21)
		g.txt("点属性名排序，青色数值高于保留方，金色为满值",1012,685,21,g.MUTED)
	else:
		preview(g,u,b.team[g.fusion_partner])

static func preview(g,u,v):
	var b=g.b
	var price=b.fusion_cost(g.who,g.fusion_partner)
	var body="巨灵 / 玲珑" if u.size*v.size<0 else ("巨灵" if maxi(u.size,v.size)>0 else ("玲珑" if mini(u.size,v.size)<0 else ""))
	if maxi(u.bless,v.bless)>=0:
		body+="圣" if u.size*v.size>=0 else "（均带圣）"
	g.txt(b.form_info(u)+"    幸运 %d"%u.luck,1012,250,20,g.PAPER)
	g.txt("融入  "+identity(b,g.fusion_partner)+("  ·  已加锁" if v.get("locked",false) else ""),1012,299,23,g.AQUA)
	g.txt(b.form_info(v)+"    幸运 %d"%v.luck,1012,338,20,g.PAPER)
	g.band(719,371,594,123)
	for i in 5:
		var x=778+i*118
		g.txt(b.STAT[i],x,394,21,g.MUTED)
		g.txt("%d 或 %d"%[u.iv[i],v.iv[i]] if u.iv[i]!=v.iv[i] else "固定 %d"%v.iv[i],x,432,23,g.AQUA if v.iv[i]>u.iv[i] else g.PAPER)
	g.txt("左为保留方，右为融入方，每项独立抽取，各占一半",1016,471,19,g.MUTED)
	g.txt("融合后   %s   Lv.%d    %s    幸运 %d"%[body if body else "普通",maxi(u.lv,v.lv),b.TALENT[u.kind][int(u.hidden or v.hidden)],maxi(u.luck,v.luck)],1016,535,22,g.GOLD)
	g.txt("招式合并并保留较高等级，保留方的昵称与穿戴不变",1016,577,20,g.MUTED)
	var enough=b.coins>=price.coins and b.fusion_stones>=price.stones
	g.txt("灵币 %d / %d"%[b.coins,price.coins],865,625,22,g.GOLD if b.coins>=price.coins else g.VoidMenu.DANGER)
	g.txt("融灵石 %d / %d"%[b.fusion_stones,price.stones],1150,625,22,g.AQUA if b.fusion_stones>=price.stones else g.VoidMenu.DANGER)
	g.use_button("fuse","开始融合" if enough else "材料不足",808,662,413,73,true,enough)

static func confirm(g):
	var b=g.b
	var price=b.fusion_cost(g.who,g.fusion_partner)
	var v=b.team[g.fusion_partner]
	g.confirm_dialog("将 #%d %s 融入 #%d？"%[g.fusion_partner+1,b.display_name(v),g.who+1],
		"消耗 %d 灵币和 %d 枚融灵石，无法撤销"%[price.coins,price.stones],"fuse_yes","确认融合")
	g.txt(("已加锁 · " if v.get("locked",false) else "")+form_label(b,v)+" · 个体值 %d / 50   融入方将消失，装备退回行囊"%total(v),720,426,20,g.VoidMenu.DANGER)
