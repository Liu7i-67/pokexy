extends RefCounted
## Species techniques are independent of learned moves and the individual talent.
## Ordered like Journey.KINDS. Secondary damage always uses direct=false.
const STYLES=[
	["扎根","普攻三次命中同一目标，缠根并回血"],
	["夜巡","空中普攻弹射雷电，孤敌承受回击"],
	["坠岳","空中普攻俯冲，落地按防御震地"],
	["燃灯","普攻叠三层灯火，战技引爆"],
	["回澜","第三击回蓝并缩短战技冷却"],
	["金钟","完美闪避震击全场，延长护盾"],
	["踏云","空中第三击借力腾空，再获一次跳跃"],
	["霜径","闪避结束留下冰爆，冻结近敌"],
	["花种","战技播种，普攻击破花种回血并溅射"],
	["天雷","每三次普攻命中，引雷劈向全场"],
	["迸刺","受伤时射出火刺，灼击周围敌人"],
	["冲阵","闪避冲撞沿途敌人，防御越高越痛"],
	["回旋","第三击命中后，风刃沿来路折返穿敌"],
	["双剪","同一目标连续吃满三段，追加双斩"],
	["分露","第三击半蓝以下回蓝，否则耗蓝回血"],
	["齐鸣","召唤伙伴或爆发后，全队攻速提升"],
	["碎霜","普攻击碎冰缚，或追击减速敌人"],
	["开屏","空中普攻向斜下方加射两枚火羽"],
	["破鼓","普攻击碎霸体，额外积攒战意"],
	["沙漏","战技命中埋沙，延迟爆裂并减速"],
	["落枫","空中普攻击中小怪，缠根一秒"],
	["温灶","第三击命中回复4%生命"],
	["凿瓦","普攻打断小怪蓄力并追击"],
	["飞梭","普攻飞越400距离后追加风伤"],
	["染池","战技命中令敌群减速1.5秒"],
	["散孢","地面第三击震伤周围敌人"],
	["钩虾","普攻追击飞行或浮空目标"],
	["照夜","战技点灯，普攻收灯回复20法力"],
	["雷鳍","第三击追加当前法力一半的雷伤"],
	["踏石","普攻首击追加自身防御等量土伤"],
	["蚌合","护盾或无敌时普攻追加水伤"],
	["引潮","战技中弹将小怪推向同一侧"],
	["迸火","第三击引爆近处敌人，空中范围更大"],
	["引灯","空中普攻命中回复8法力"],
	["春枝","战技命中扩散藤蔓，定身周围小怪"],
	["归巢","第三击缩短召唤冷却2秒"],
	["蝎刺","普攻第二击刺穿残血目标"],
	["驰风","闪避结束提速普攻2秒"],
	["碎冰","战技命中减速目标震出冰环"],
	["聚星","每四次普攻命中，落雷并回蓝"]
]

static func hint(k):
	return STYLES[k][0]+" · "+STYLES[k][1]

static func flash(b,k,at):
	var el=b.ELEMENT[k]
	b.effect(at,"impact",.42,el)
	# One callout even when a swing hits several enemies.
	for fx in b.effects:
		if fx.kind=="style":
			b.effects.erase(fx)
			break
	b.effect(b.hero,"style",.76,k)

static func blast(b,k,at,radius,power,freeze=false):
	flash(b,k,at)
	b.effect(at,"ring",.42,b.ELEMENT[k],radius)
	for f in b.foes:
		if f.hp<=0 or at.distance_to(b.foe_center(f))>radius:
			continue
		b.effect(b.foe_center(f),"impact",.4,b.ELEMENT[k])
		b.strike(f,power,true,b.ELEMENT[k],false)
		if freeze:
			bind(b,f,"冰",1.0)

static func bind(b,f,el,time):
	if f.hp>0 and not f.boss and not b.armored(f):
		f.bind=maxf(f.get("bind",0.0),time)
		f.bound_by=el
		f.push=0

static func on_basic(b,k,f,step,attack,airborne,direction,source,travel=0.0):
	var at=b.foe_center(f)
	match k:
		0:
			f.roots=f.get("roots",0)+1
			if f.roots==3:
				f.roots=0
				flash(b,k,at)
				bind(b,f,"木",1.1)
				b.heal_player(.045*b.max_hp)
		1:
			if airborne:
				var target=f
				var distance=INF
				for other in b.foes:
					if other!=f and other.hp>0 and at.distance_to(b.foe_center(other))<distance:
						distance=at.distance_to(b.foe_center(other))
						target=other
				if target.hp>0:
					flash(b,k,at)
					b.effect(at,"arc",.33,b.foe_center(target)-at if target!=f else Vector2(0,-150))
					b.strike(target,roundi(attack*.65),false,"雷",false)
		3:
			f.wick=mini(3,f.get("wick",0)+1)
		4:
			if step==3:
				flash(b,k,at)
				b.mp=minf(b.max_mp,b.mp+12)
				b.cooldown.flare=maxf(0,b.cooldown.flare-1.2)
		6:
			if step==3 and airborne and source==b.leader and b.jumps>0:
				b.jumps=1
				b.vy=-490
				flash(b,k,b.hero)
				b.effect(b.hero,"jump",.35)
		8:
			if f.get("seeded",false):
				f.seeded=false
				blast(b,k,at,205,roundi(attack*.85))
				b.heal_player(b.max_hp*.06)
		9:
			var charges=b.style.charges
			charges[source]=(charges.get(source,0)+1)%3
			if charges[source]==0:
				flash(b,k,at)
				for other in b.foes:
					if other.hp>0:
						b.effect(b.foe_center(other),"arc",.36,Vector2(0,-330))
						b.strike(other,roundi(attack*.8),true,"雷",false)
		12:
			if step==3:
				flash(b,k,at)
				b.shots.append({"p":at,"start_x":at.x,
					"v":Vector2(-915*direction,0),"face":-direction,"hits":[],"life":.95,
					"element":"风","power":roundi(attack*.85),"good":true,"echo":true,"center":true})
		13:
			if step==1 or (f.get("cut",0)==step-1 and b.now<=f.get("cut_until",0)):
				f.cut=step
				f.cut_until=b.now+.65
				if step==3:
					flash(b,k,at)
					for i in 2:
						b.effect(at,"launch",.33,"",1 if i else -1)
						b.strike(f,roundi(attack*.7),false,"金",false)
			else:
				f.cut=0
		14:
			if step==3:
				flash(b,k,at)
				if b.mp*2<=b.max_mp:
					b.mp=minf(b.max_mp,b.mp+25)
				elif b.hp<b.max_hp:
					b.mp-=10
					b.heal_player(.08*b.max_hp)
		16:
			var frozen=f.get("bind",0)>0 and f.get("bound_by")=="冰"
			if f.hp>0 and not b.armored(f) and (b.slow>0 or frozen) and b.now>=f.get("shatter_at",0):
				f.shatter_at=b.now+1.0
				if frozen:
					f.bind=0
				flash(b,k,at)
				b.strike(f,roundi(attack*1.4),true,"冰",false)
		18:
			if b.armored(f):
				f.armor=0
				flash(b,k,at)
				if b.frenzy<=0:
					b.energy=mini(100,b.energy+18)

		20:
			if airborne and f.hp>0 and not f.boss and not b.armored(f):
				flash(b,k,at)
				bind(b,f,"木",1.0)
		21:
			if step==3:
				flash(b,k,at)
				b.heal_player(.04*b.max_hp)
		22:
			if f.hp>0 and f.state=="warn" and not f.boss and not b.armored(f):
				f.state="rest"
				f.timer=.8
				flash(b,k,at)
				b.strike(f,attack,false,"金",false)
		23:
			if travel>=400 and f.hp>0:
				flash(b,k,at)
				b.strike(f,roundi(.65*attack),false,"风",false)
		25:
			if step==3 and not airborne:
				blast(b,k,at,215,roundi(.55*attack))
		26:
			if (f.flying or f.lift>0) and f.hp>0:
				flash(b,k,at)
				b.strike(f,roundi(.75*attack),false,"冰",false)
		27:
			if f.get("lit",false):
				f.lit=false
				flash(b,k,at)
				b.mp=minf(b.max_mp,b.mp+20)
		28:
			if step==3 and f.hp>0 and b.mp>=2:
				flash(b,k,at)
				b.effect(at,"arc",.33,Vector2(0,-260))
				b.strike(f,floori(.5*b.mp),false,"雷",false)
		29:
			if step==1 and f.hp>0:
				flash(b,k,at)
				b.strike(f,b.attributes[4],false,"土",false)

		30:
			if b.grace>0 and f.hp>0:
				flash(b,k,at)
				b.strike(f,roundi(attack*.55),false,"水",false)
		32:
			if step==3:
				blast(b,k,at,255 if airborne else 155,roundi(attack*.75))
		33:
			if airborne:
				flash(b,k,at)
				b.mp=minf(b.max_mp,b.mp+8)
		35:
			if step==3:
				flash(b,k,at)
				b.cooldown.call=maxf(0,b.cooldown.call-2)
		36:
			if step==2 and f.hp>0 and f.hp*2<f.max:
				flash(b,k,at)
				b.strike(f,attack+roundi(f.stats[4]*.33),true,"金",false)
		39:
			var charges=b.style.charges
			charges[source]=(charges.get(source,0)+1)%4
			if charges[source]==0:
				b.mp=minf(b.max_mp,b.mp+16)
				b.effect(at,"arc",.4,Vector2(0,-360))
				blast(b,k,at,160,attack)

static func on_spell(b,s,f):
	var at=b.foe_center(f)
	match s.get("kind",-1):
		31:
			if s.center and f.hp>0 and not f.boss and not b.armored(f):
				flash(b,31,at)
				f.push=s.face*820
		34:
			flash(b,34,at)
			for other in b.foes:
				if at.distance_to(b.foe_center(other))<200:
					bind(b,other,"木",1.15)
		38:
			if b.slow>0 and s.hits.size()==1:
				blast(b,38,at,205,roundi(s.power*.6))
		3:
			if f.get("wick",0)>0:
				var stacks=f.wick
				f.wick=0
				blast(b,3,at,180,roundi(s.power*.38*stacks))
		8:
			f.seeded=true
		24:
			flash(b,24,at)
			b.slow=maxf(b.slow,1.5)
		27:
			f.lit=true
		19:
			f.sand_timer=.7
			f.sand_power=roundi(s.power*.9)

static func on_dash(b,from_x,finished):
	var k=b.primary().kind
	if k==37 and finished:
		flash(b,37,b.hero)
		b.style.tempo=maxf(2.0,b.style.tempo)
	elif k==7 and finished:
		blast(b,k,b.hero-Vector2(0,70),205,b.attributes[3],true)
	elif k==11:
		for f in b.foes:
			if f.hp<=0 or f.seed in b.style.rammed or absf(f.y-b.hero.y)>155:
				continue
			if f.x>=minf(from_x,b.hero.x)-85 and f.x<=maxf(from_x,b.hero.x)+85:
				b.style.rammed.append(f.seed)
				flash(b,k,b.foe_center(f))
				b.strike(f,b.attributes[3]+b.attributes[4],true,"土",false)
