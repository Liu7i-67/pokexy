extends "res://src/journey.gd"

signal cue(name: String)
signal settled(won: bool)
signal intermission
const Styles=preload("res://src/spirit_styles.gd")
var style=new_style()

func new_style():
	return {"charges":{},"rammed":[],"dive":false,"tempo":0.0}

const VOID_LEVEL=30
const VOID_GEAR_CHANCE=35
const VOID_PLAN_CHANCE=5
const CARDS=[
	["焚星","攻击 +20%","sword"],
	["金身","防御 +25%","armor"],
	["回春","立即回复 40% 生命","hp"],
	["流霞","每秒额外回复 5 法力","mp"],
	["逐月","战技冷却缩短 15%","move6"],
	["长明","生命上限 +25% 并回血","move8"],
	["燎原","战意积累 +40%","rage"],
	["血月","命中吸取 3% 实际伤害","hp"],
	["雷渡","命中有 18% 概率雷击另一敌人","move13"],
	["流风","闪避冷却缩短 18%","dash"],
	["镇星","每波开场护盾延长 1 秒","armor"],
	["逐魂","击杀回复 4% 生命","move8"],
	["碎甲","对霸体敌人增伤 40%","sword"],
	["落日","生命低于一半时增伤 35%","rage"],
	["归潮","完美闪避回复 8% 生命","move16"],
	["烬火","击杀爆炸，造成 60% 攻击伤害","move3"],
	["灵海","法力上限 +30%，补足增量","mp"],
	["疾爪","普攻间隔缩短 12%","claw"],
	["回响","召唤冷却缩短 15%","team"],
	["猎王","对守门者增伤 35%","boss"],
	["凌空","空中普攻增伤 30%","move6"],
	["战鼓","每波开场增加 15 战意","rage"],
	["破阵","第三击增伤 40%","sword"],
	["续燃","爆发延长 1.5 秒","move3"],
]
const VOID_TRAITS=["强体","蛮力","迅足","坚甲","不屈"]
# Snapshot only gameplay data. Visual effects and input are transient.
const VOID_KEYS=["rift","wave","hp","mp","phase","hero","face","vy","jumps","dash","grace",
	"cooldown","energy","frenzy","pulse","perfect","now","kills","best","slow","chain","combo",
	"step","attack_window","swing","swing_face","shot_face","recoil","trap_time","start_level","ally_start","hp_carry"]
var rift={}
var pending_run={}
var revived=false
var hp_carry=0.0
var ally_start=0
var tower_level=1
const FLOOR_Y = 514.0
const REUSE = {"claw":0.26, "leap":0.17, "dash":1.45, "flare":3.0, "call":9.0}
var width := 1440.0
var hero := Vector2.ZERO
var face := 1.0
var hp := 140
var max_hp := 140
var mp := 100.0
var jumps := 0
var vy := 0.0
var dash := 0.0
var grace := 0.0
const SWING_TIME = .2
var swing := 0.0
var swing_face := 1.0
var swing_stop := 0.0
var shot_face := 1.0
var recoil := 0.0
var step := 0
var attack_window := 0.0
var chain := 0
var combo := 0.0
var moving := false
var ready := true
var ended := false
var now := 0.0
var shake := 0.0
var cooldown := {}
var foes: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var traps: Array[Dictionary] = []
var trap_time := 0.0
var effects: Array[Dictionary] = []
enum Phase { ROAD, FIGHT, LOOT, CHOICE, GATE }
var phase := Phase.ROAD
var scroll_x := 0.0
var ground: Array[Dictionary] = []
var loot_time := 0.0
var wave := 0
var pack := 0
const REINFORCEMENTS=[
	[[0,10],[4,1],[0,10]],
	[[11,5],[12,3],[0,11]],
	[[13,7],[17,1],[6,13]],
	[[14,15,4],[5,6,14],[15,4]],
	[[16,19,7],[4,16,1],[19,16]],
	[[18,3,9],[7,18,6],[1,18,5]],
	[[14,30],[24,30],[30,14]],
	[[10,32],[17,21,32],[33,32]],
	[[8,35],[0,15,34],[35,25]],
	[[36,22],[19,11,37],[36,23]],
	[[7,38],[16,26,27],[38,4]],
	[[28,39],[18,37,9],[33,31,30]]]
const WEATHER=["木","火","雷","水","冰","雷","水","火","木","风","冰","雷"]
# Lane offsets point towards the roomier side of the arena. Delay is in seconds.
const PATTERNS=[
	[[0,1.0],[198,1.35],[396,1.70]],
	[[-185,1.0],[185,1.0],[0,1.58]],
	[[-300,1.0],[0,1.0],[300,1.0],[-150,1.65],[150,1.65]],
	[[0,.9],[158,1.15],[316,1.4],[474,1.65]],
	[[0,.95],[-190,1.55],[190,1.55]],
	[[0,.9],[185,1.18],[370,1.46],[555,1.74],[0,2.20]]]

func weather():
	return "雷" if in_void() else WEATHER[stage]

func forecast():
	trap_time=4.3 if stage==1 or stage>=6 else 3.4
	var direction=1 if hero.x<width/2 else -1
	if stage>=6:
		for point in PATTERNS[stage-6]:
			var x=hero.x+direction*point[0]
			if x>=20 and x<=width-20:
				traps.append({"time":point[1],"x":x})
	else:
		traps.append({"time":1.0,"x":hero.x})
		if stage>=2 and wave==2:
			traps.append({"time":1.2,"x":hero.x+266*direction})

const POISE_TIME=1.35
const POISE_HITS=4
var gain := 0
var start_level := 1
var xp_gain := 0
var ally_xp_gain := 0
var frenzy := 0.0
var hit_pause := 0.0
const FRENZY_TIME = 5.0
var attributes=[]
var max_mp=100
var best=0
var slow=0.0
var trial=false
var tower=false
var kills=0
var difficulty:int:
	get:
		if in_void():
			return 2+mini(6,floori(wave/5.0))
		return mini(5,floori((tower_level-1+wave)/5.0)) if tower else stage
var blessing=-1
var pulse=0.0
var energy=0
var perfect=false

func relic(region):
	for id in [leader,assist]:
		if id>=0:
			var idx=team[id].worn[3]
			if idx>=0 and gear[idx].id==region*4+3:
				return true
	return false

func cost():
	return skill_cost(primary())

func skill_cost(unit,preview_level=0):
	var lv=preview_level if preview_level>0 else move_level(unit,unit.move)
	var base=(15 if relic(3) else 25)+MOVE_MANA_STEP*(lv-1)
	match gift(unit):
		"蓄露": return base-8
		"沧浪": return ceili(base*.5)
	return base

# Local emission anchors relative to each 220-unit figure's foot pivot.
const EMIT=[Vector2(123,-79),Vector2(126,-112),Vector2(148,-73),Vector2(145,-68),
	Vector2(138,-129),Vector2(136,-71),Vector2(134,-142),Vector2(141,-75),
	Vector2(134,-79),Vector2(155,-112),
	Vector2(128,-79),Vector2(148,-146),Vector2(126,-82),Vector2(127,-74),
	Vector2(79,-96),Vector2(104,-161),Vector2(133,-81),Vector2(132,-118),
	Vector2(144,-102),Vector2(143,-112),
	Vector2(120,-84),Vector2(139,-125),Vector2(126,-62),Vector2(153,-114),
	Vector2(128,-73),Vector2(97,-105),Vector2(115,-87),Vector2(107,-168),
	Vector2(152,-140),Vector2(143,-127),
	Vector2(104,-79),Vector2(128,-92),Vector2(114,-77),Vector2(86,-99),Vector2(96,-108),
	Vector2(124,-74),Vector2(124,-71),Vector2(122,-186),Vector2(117,-100),Vector2(123,-99)]

func emission(k,feet,direction,height):
	if k==3:
		return feet+Vector2(145*direction,-68)
	return feet+EMIT[k]*Vector2(direction,1)*height/220.0

# Visual sockets at contact, by combo step. Gameplay continues to use the
# horizontal lane in player_emission, even for a banked wing or a raised horn.
const BASIC_TIPS={
	"whale":[Vector2(137,-87),Vector2(124,-119),Vector2(145,-97)],
	"gecko":[Vector2(124,-71),Vector2(116,-86),Vector2(132,-78)],
	"owl":[Vector2(109,-96),Vector2(96,-121),Vector2(125,-104)],
	"bee":[Vector2(132,-61),Vector2(115,-94),Vector2(139,-52)],
	"sealion":[Vector2(122,-89),Vector2(116,-112),Vector2(125,-92)],
	"dragon":[Vector2(126,-86),Vector2(119,-117),Vector2(132,-94)],
	"maple":[Vector2(113,-73),Vector2(113,-82),Vector2(125,-84)],
	"swift":[Vector2(157,-105),Vector2(144,-146),Vector2(167,-111)],
	"snail":[Vector2(116,-68),Vector2(124,-77),Vector2(137,-65)],
	"moth":[Vector2(104,-161),Vector2(88,-187),Vector2(115,-152)],
	"eel":[Vector2(156,-103),Vector2(133,-177),Vector2(152,-106)],
	"dusk":[Vector2(101,-108),Vector2(123,-135),Vector2(90,-98)],
	"volt":[Vector2(124,-115),Vector2(136,-126),Vector2(131,-105)],
	"koi":[Vector2(157,-126),Vector2(143,-177),Vector2(159,-140)],
	"crane":[Vector2(154,-131),Vector2(119,-191),Vector2(159,-130)],
	"bloom":[Vector2(139,-38),Vector2(123,-80),Vector2(110,-110)],
	"kite":[Vector2(122,-76),Vector2(121,-114),Vector2(137,-68)],
	"lotus":[Vector2(79,-90),Vector2(76,-85),Vector2(84,-107)],
	"reed":[Vector2(104,-151),Vector2(64,-165),Vector2(42,-172)],
	"fanbird":[Vector2(137,-103),Vector2(129,-132),Vector2(141,-120)],
	"sand":[Vector2(157,-112),Vector2(107,-147),Vector2(154,-118)],
}

func basic_tip(k,step_number,feet,direction,height):
	var offset=BASIC_TIPS[KINDS[k]][step_number-1]
	return feet+offset*Vector2(direction,1)*height/220.0

func enemy_emission(f):
	var feet=Vector2(f.x,f.y)
	var height=(232 if f.boss else 137)*f.unit.scale
	if f.kind==3:
		return feet+Vector2(165*f.dir,-70)*height/206.0
	if f.kind in RANGED_BASIC and not (f.boss and f.turn%2==0):
		return basic_tip(f.kind,1+posmod(f.turn-1,3),feet,f.dir,height)
	return emission(f.kind,feet,f.dir,height)

func primary():
	return team[leader]

func spell():
	return effective_move(primary(),primary().move)

func loadout_stats(unit,in_battle):
	var result=stats(unit)
	if in_battle and blessing==0:
		result[3]=roundi(result[3]*1.35)
		result[0]=roundi(result[0]*.75)
	if in_battle and blessing==1:
		result[2]=roundi(result[2]*1.17)
	if in_battle and in_void() and not ended:
		result[3]=roundi(result[3]*(1+.20*rift.cards[0]))
		result[4]=roundi(result[4]*(1+.25*rift.cards[1]))
		result[0]=roundi(result[0]*(1+.25*rift.cards[5]))
		result[1]=roundi(result[1]*(1+.30*rift.cards[16]))
	return result

func refresh_stats():
	attributes=loadout_stats(primary(),true)
	max_hp=attributes[0]
	max_mp=attributes[1]

func begin(endless=false,chaos=false):
	if chaos and level<VOID_LEVEL:
		return false
	rift={}
	if chaos:
		var counts=[]
		counts.resize(CARDS.size())
		counts.fill(0)
		rift={"cards":counts,"choices":[],"dust":0,"items":0,"lost":[],"new_team":false}
	style=new_style()
	revived=false
	hp_carry=0.0
	ally_start=team[assist].lv if assist>=0 else 0
	tower=endless and not chaos
	kills=0
	if tower or chaos:
		trial=false
	if not trial:
		blessing=-1
	ended=false
	refresh_stats()
	energy=0
	perfect=false
	tower_level=level
	start_level=level
	xp_gain=0
	ally_xp_gain=0
	frenzy=0
	hit_pause=0
	hp=max_hp
	mp=max_mp
	haul.clear()
	best=0
	slow=0
	pulse=0
	wave = 0
	pack = 0
	phase=Phase.ROAD
	scroll_x=0
	loot_time=0
	ground.clear()
	foes.clear()
	shots.clear()
	traps.clear()
	gain = 0
	ready = true
	hero = Vector2(width * 0.235, FLOOR_Y)
	face = 1
	dash = 0
	vy = 0
	jumps = 0
	shake = 0
	combo = 0
	swing = 0
	swing_face=1
	swing_stop=0
	recoil = 0
	grace = 0
	moving = false
	step = 0
	attack_window = 0
	now = 0
	chain = 0
	effects.clear()
	cooldown = REUSE.duplicate()
	for key in cooldown:
		cooldown[key] = 0.0
	if tower or chaos:
		spawn()
	return true

func in_void():
	return not rift.is_empty()

func export_data() -> Dictionary:
	var data=super.export_data()
	if not pending_run.is_empty():
		data.run=pending_run.duplicate(true)
	elif in_void() and not ended:
		var run={"style":style,"revived":revived,"width":width,"foes":foes,"traps":traps,"shots":shots}
		for key in VOID_KEYS:
			run[key]=get(key)
		data.run=run.duplicate(true)
	return data

func restore(data:Dictionary) -> bool:
	pending_run=data.get("run",{})
	if not pending_run.is_empty():
		var r=pending_run.rift
		while r.cards.size()<CARDS.size():
			r.cards.append(0)
		if r.has("prize"):
			migrate_perks(r.prize)
			if not r.prize.has("grade"):
				r.prize.grade=0
	return super.restore(data)

func resume_run():
	if pending_run.is_empty():
		return false
	var run=pending_run
	revived=run.get("revived",false)
	style=run.get("style",new_style())
	pending_run={}
	for key in VOID_KEYS:
		set(key,run[key])
	foes.assign(run.foes)
	traps.assign(run.traps)
	shots.assign(run.shots)
	var ratio=width/run.width
	hero.x*=ratio
	for entry in foes+traps:
		entry.x*=ratio
	for s in shots:
		s.p.x*=ratio
		if s.has("start_x"):
			s.start_x*=ratio
		if s.has("muzzle"):
			s.muzzle.x*=ratio
	ready=false
	refresh_stats()
	return true

func swap_roles():
	if ended or assist<0 or assist==leader or phase in [Phase.CHOICE,Phase.GATE]:
		return false
	var life=minf(1.0,(hp+hp_carry)/max_hp)
	var mana=mp/max_mp
	style.dive=false
	var old=leader
	leader=assist
	assist=old
	var xp=xp_gain
	xp_gain=ally_xp_gain
	ally_xp_gain=xp
	var lv=start_level
	start_level=ally_start
	ally_start=lv
	refresh_stats()
	hp=clampi(roundi(life*max_hp),1,max_hp)
	hp_carry=life*max_hp-hp
	mp=mana*max_mp
	swing=0
	step=0
	attack_window=0
	if in_void():
		for f in foes:
			if f.hp>0 and f.unit.lv!=level:
				var fraction=float(f.hp)/f.max
				scale_void_enemy(f)
				f.hp=maxi(1,roundi(fraction*f.max))
	effect(hero-Vector2(0,151),"label",.72,display_name(primary())+" 出战")
	cue.emit("jump")
	return true

func card_count(i):
	return rift.cards[i] if in_void() else 0

func trait_count(depth:int) -> int:
	return clampi(floori((depth-1)/5.0),0,3)

func roll_traits(depth:int) -> Array:
	var pool=VOID_TRAITS.duplicate()
	var traits=[]
	for i in trait_count(depth):
		traits.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	return traits

func void_pressure(depth):
	var guard="守门者 · " if depth%5==0 else ""
	if depth>=6:
		return guard+("连环落雷" if depth>=11 else "落雷")+" · 加速 · %d 词条"%trait_count(depth)
	return "守门者" if depth==5 else "敌人逐波强化"

func scale_void_enemy(f):
	f.unit.lv=level
	f.stats=stats(f.unit,false)
	var base=3.4 if f.boss else (.82 if f.flying else 1.18)
	f.max=roundi(f.stats[0]*base*(1+.085*wave+.002*wave*wave))
	f.stats[3]=roundi(f.stats[3]*(1+.055*wave+.001*wave*wave))
	# Derive from fresh stats on swaps. Only spawning rolls traits.
	for affix in f.get("traits",[]):
		match affix:
			"强体": f.max=roundi(f.max*1.25)
			"蛮力": f.stats[3]=roundi(f.stats[3]*1.3)
			"迅足": f.stats[2]=roundi(f.stats[2]*1.35)

func offer_rewards():
	if not in_void() or ended or phase!=Phase.FIGHT:
		return
	phase=Phase.CHOICE
	var depth=wave+1
	var amount=8 if depth%5==0 else 2+floori(depth/5.0)
	stardust+=amount
	rift.dust+=amount
	rift.drop=amount
	void_best=maxi(void_best,depth)
	var pool=range(CARDS.size())
	if hp==max_hp:
		pool.erase(2)
	for i in [4,7,8,9,10,11,14,17,18,21,23]:
		if card_count(i)>=(5 if i!=10 else 3):
			pool.erase(i)
	rift.choices=[]
	for i in 2:
		rift.choices.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	rift.erase("prize")
	if depth%5==0 and rng.randi_range(1,100)<=VOID_GEAR_CHANCE:
		rift.prize=roll_void_item(depth)
	rift.plan=0
	if rng.randi_range(1,100)<=VOID_PLAN_CHANCE:
		var drop=roll_plan()
		collect(drop,false)
		rift.plan=drop.rank
		rift.plans=rift.get("plans",0)+1
	cue.emit("coin")
	intermission.emit()

func take_reward(index:int):
	if ended or phase!=Phase.CHOICE or index not in [0,1,2]:
		return false
	if index==2:
		if not rift.has("prize"):
			return false
		store_item(rift.prize)
		rift.items+=1
	else:
		var card=rift.choices[index]
		rift.cards[card]+=1
		var old_max=max_hp
		var old_mana=max_mp
		refresh_stats()
		mp=minf(max_mp,mp+max_mp-old_mana)
		hp=mini(max_hp,hp+max_hp-old_max+(roundi(.40*max_hp) if card==2 else 0))
	rift.choices.clear()
	rift.erase("prize")
	wave+=1
	phase=Phase.GATE
	if wave%5!=0:
		next_wave()
	return true

func next_wave():
	if ended or phase!=Phase.GATE:
		return
	effects.clear()
	spawn()

func withdraw():
	if ended or phase!=Phase.GATE or wave%5!=0:
		return false
	ended=true
	settled.emit(true)
	return true

func update_equipment():
	refresh_stats()
	# Swapping gear cannot heal the player or generate mana.
	hp=mini(max_hp,hp)
	mp=minf(max_mp,mp)

func arena_start():
	return width*(.42+wave*1.22)

func travel(dx):
	var world_x=maxf(85,hero.x+scroll_x+dx)
	var limit=arena_start()
	if phase==Phase.ROAD and world_x>=limit+width*.36:
		scroll_x=limit
		hero.x=width*.36
		spawn()
		return
	world_x=minf(world_x,limit+width-85)
	var old=scroll_x
	if dx>0 and world_x-scroll_x>width*.36:
		scroll_x=minf(limit,minf(world_x-width*.36,scroll_x+dx*2.35))
	elif dx<0 and world_x-scroll_x<width*.23:
		scroll_x=maxf(0,world_x-width*.23)
	hero.x=world_x-scroll_x
	for fx in effects:
		if fx.kind not in ["notice","pickup"]:
			fx.p.x-=scroll_x-old

func endless_wave():
	var group=[]
	for i in (3 if wave<4 else 4):
		group.append(rng.randi_range(0,KINDS.size()-1))
	return group

func patrol():
	return not (trial or tower or in_void())

func spawn(part=0):
	style.rammed.clear()
	energy=mini(100,energy+15*card_count(21))
	pack=part if patrol() else 0
	phase=Phase.FIGHT
	ready=false
	grace=maxf(grace,(2.0 if relic(2) else 1.15)+card_count(10))
	match gift(primary()):
		"花期": cooldown.call=0
		"墨池": mp=minf(max_mp,mp+35)
		"夜灯": energy=mini(100,energy+20)
		"春神": heal_player(.15*max_hp)
		"金身": grace+=3
	var types: Array = endless_wave() if tower or in_void() else WAVES[stage][wave]
	var extra=patrol() and pack==(0 if wave==2 else 1)
	if extra:
		types=REINFORCEMENTS[stage][wave]
	var title=NAMES[types[0]] if wave==2 and not extra else "第%d阵"%(wave+1)
	if patrol():
		title+="  ·  第 %d / 2 波"%(pack+1)
	if tower:
		title="通天塔  ·  第 %d 层"%(wave+1)
	if in_void():
		title="混沌虚空  ·  第 %d 波"%(wave+1)+("   守门者" if (wave+1)%5==0 else "")
	effect(Vector2(width/2,652),"notice",1.15,title)
	foes.clear()
	shots.clear()
	traps.clear()
	trap_time = 2.2
	for j in types.size():
		var kind=types[j]
		var u=individual(kind)
		var boss=j==0 and not tower and not extra and ((wave+1)%5==0 if in_void() else wave==2)
		if in_void():
			u.lv=level
		elif tower:
			u.lv=mini(MAX_LEVEL,tower_level+wave)
		else:
			u.lv=RECOMMENDED[stage].y if boss else RECOMMENDED[stage].x+wave
		var flying=kind in FLYING
		var x=width*(.50+.35*j/maxi(1,types.size()-1)) if not boss else width*(.55 if types.size()>1 else .74)
		if tower or in_void() or pack==1:
			x=width*(.60+.29*j/maxi(1,types.size()-1))
			if hero.x>width*.5:
				x=width-x
		var foe={"kind":kind,"x":x,"y":FLOOR_Y-(146 if flying else 0),
			"timer":.88+j*.38,"state":"walk","dir":1.0 if x<hero.x else -1.0,"hurt":0.0,"seed":j*2.1,"turn":0,"push":0.0,
			"lift":0.0,"air_v":0.0,"release":0.0,"charged":false,"unit":u,"boss":boss,"flying":flying,"ranged":kind in RANGED_BASIC or kind in [3,7]}
		if in_void():
			foe.traits=roll_traits(wave+1)
			scale_void_enemy(foe)
		else:
			foe.stats=stats(u,false)
			foe.max=roundi(foe.stats[0]*(5.0 if boss else (.68 if flying else 1.04))*(1+.39*mini(5,difficulty)+.12*maxi(0,difficulty-5))*(1.48 if trial else 1.0))
		foe.hp=foe.max
		foes.append(foe)

func award_xp(boss):
	var reward=(12+4*difficulty)*(4 if boss else 1)
	if not tower and stage>=6:
		# Help a team coming straight from the inner sea catch the new level bands.
		reward*=3
	var old_level=level
	var gained=add_xp(primary(),reward)
	xp_gain+=gained
	var ally_gain=0
	if assist>=0 and assist!=leader:
		ally_gain=add_xp(team[assist],reward)
		ally_xp_gain+=ally_gain
	if level!=old_level:
		var lost_hp=max_hp-hp
		var spent_mp=max_mp-mp
		refresh_stats()
		hp=max_hp-lost_hp
		mp=max_mp-spent_mp
		var skill="   领悟"+MOVES[10 if level==2 else 11][0] if level in [2,5] else ""
		effect(hero,"level",1.22,"升至 %d 级"%level+skill)
	elif gained>0:
		effect(hero-Vector2(0,178),"xp",.69,gained)
	elif ally_gain>0:
		effect(hero-Vector2(0,178),"xp",.69,ally_gain)

func special(u,ally=false):
	var skill=effective_move(u,u.move)
	var a=loadout_stats(u,true) if in_void() else stats(u)
	var k=skill[3]
	if k=="heal":
		var heal=roundi(a[0]*.19)
		hp=mini(max_hp,hp+heal)
		effect(hero-Vector2(0,187),"label",.72,"生命 +"+str(heal))
	if k=="guard":
		grace=maxf(grace,2.8 if ally else 1.25)
	if k=="slow":
		slow=2.2
	if ally:
		var extra=(a[1]+a[2]*.1+a[4]*2)*.10+(a[0]*.18 if blessing==2 else 0)
		var power=roundi(skill[2]*.9+a[3]+extra)
		for f in foes:
			if f.hp>0:
				effect(foe_center(f),"impact",.46,skill[1])
				strike(f,power,true,skill[1],true,gift(u))

func effect(pos: Vector2, kind: String, duration: float, data = "", angle = 0.0, tag = ""):
	# Group simultaneous rewards and hits so a full-screen attack stays legible.
	if kind in ["level","xp","notice","damage"]:
		for old in effects.duplicate():
			if kind=="level" and old.kind=="xp":
				effects.erase(old)
			if old.kind!=kind:
				continue
			if kind=="damage" and (old.angle!=angle or old.duration-old.ttl>.12):
				continue
			if kind in ["xp","damage"]:
				data+=old.data
				if tag!=old.tag:
					tag=""
			effects.erase(old)
	effects.append({"p":pos,"kind":kind,"ttl":duration,"duration":duration,"data":data,"angle":angle,"tag":tag})

func nearest():
	var distance := INF
	var best = null
	for foe in foes:
		var d = absf(foe.x-hero.x)
		if foe.hp > 0 and d < distance:
			best = foe
			distance = d
	return best

func player_emission(feet):
	var u=primary()
	var origin=emission(u.kind,feet,shot_face,166*u.scale)
	# Even a giant caster needs a horizontal lane that intersects ground enemies.
	origin.y=maxf(origin.y,feet.y-120)
	return origin

func fire_forward(axis,basic):
	if axis!=0:
		face=signf(axis)
	shot_face=face
	var u=primary()
	var origin=player_emission(hero)
	var dir=Vector2(face,0)
	if basic:
		shots.append({"p":origin,"v":dir*1060,"life":.78,"good":true,"element":ELEMENT[u.kind],
			"muzzle":basic_tip(u.kind,step,hero,face,166*u.scale),
			"kind":u.kind,"source":leader,"gift":gift(u),"basic":step,"power":attributes[3],"airborne":jumps>0,"face":face,"start_x":hero.x})
		if u.kind==17 and jumps>0:
			Styles.flash(self,u.kind,origin)
			for angle in [.28,.55]:
				shots.append({"p":origin,"start_x":hero.x,"face":face,"v":dir.rotated(angle*face)*970,
					"life":.8,"hits":[],"center":false,"good":true,"element":"火","echo":true,"power":roundi(attributes[3]*.65)})
	else:
		var move=spell()
		var key=gift(u)
		var chain_power=0
		if move[1]=="雷":
			chain_power=roundi(attributes[3]*.78)*(2 if key=="雷狱" else 1)
		var motif=str(u.kind) if u.kind>=30 and u.move==signature(u.kind) else ""
		effect(origin,"cast",.46,move[1],face,motif)
		for angle in ([-.29,0.0,.29] if move[3]=="fan" else [0.0]):
			shots.append({"p":origin,"v":dir.rotated(angle)*915,"start_x":hero.x,"face":face,
				"kind":u.kind,"good":true,"gift":key,"hits":[],"life":2.6,"element":move[1],"power":int(move[2]+attributes[3]*.81),
				"charged_spell":key=="冰心" and mp*2>max_mp,"chain_power":chain_power,"center":angle==0.0,"returning":false})
		special(u)
	cue.emit("fire")

# Cover the space between the caster and muzzle once, without hitting behind them.
func shot_distance(s,f):
	if (f.x-s.start_x)*s.face<0:
		return INF
	var ahead=maxf(0,(f.x-s.p.x)*s.face)
	return Vector2(ahead,f.y-72-s.p.y).length()

func basic_hit(f,hit_step,attack,airborne,direction,element="",key="",kind=-1,source=-1,distance=0.0):
	if f.hp<=0:
		return
	if key=="":
		key=gift(primary())
	var pursuit=airborne and (f.lift>0 or f.flying)
	var power=[0,1,5,18][hit_step]+attack
	if airborne:
		power=roundi(power*(1+.30*card_count(20)))
	if key=="灶心" and not airborne:
		power=roundi(power*1.25)
	if key=="轻羽" and airborne:
		power=roundi(power*1.35)
	strike(f,roundi(power*1.35) if pursuit else power,hit_step==3 or pursuit,element,true,key,hit_step)
	if kind>=0:
		Styles.on_basic(self,kind,f,hit_step,attack,airborne,direction,source,distance)
	if armored(f):
		return
	if f.hp>0 and hit_step==3 and not airborne and not f.boss and not f.flying and f.lift<=0:
		f.air_v=-710.0
		f.lift=1.0
		f.push=direction*175
		f.state="rest"
		f.timer=.25
		effect(Vector2(f.x,f.y-10),"launch",.35,"",direction)
	elif pursuit and f.lift>0:
		f.air_v=minf(f.air_v,-175) if f.lift<150 else maxf(f.air_v,0)
		f.push=direction*88

func act(key: String, axis: float):
	if ended or phase in [Phase.CHOICE,Phase.GATE]:
		return
	if key=="swap":
		swap_roles()
		return
	ready = false
	if (cooldown[key]>0 and not (key=="call" and energy==100)) or dash>0:
		return
	if key == "dash":
		if axis != 0:
			face = signf(axis)
		perfect=false
		style.rammed.clear()
		dash = 0.18
		grace = maxf(grace,0.32)
		cue.emit("slash")
	elif key == "leap":
		if jumps >= (3 if gift(primary())=="追云" else 2):
			return
		vy = -695 if jumps == 0 else -575
		jumps += 1
		effect(hero,"jump",0.36)
		cue.emit("jump")
	elif key == "claw":
		step = (step % 3 + 1) if attack_window>0 else 1
		attack_window = 0.65
		swing = SWING_TIME
		if primary().kind in RANGED_BASIC:
			fire_forward(axis,true)
		else:
			if primary().kind==2 and jumps>0 and hero.y<FLOOR_Y-40:
				style.dive=true
				vy=1120
			var target=nearest()
			if target!=null and (axis==0 or absf(target.x-hero.x)<146):
				face=1 if target.x>=hero.x else -1
			cue.emit("slash")
			var reach = 210 if step == 3 else 158
			for f in foes:
				var gap = (f.x-hero.x)*face
				if gap >= -50 and gap < reach + (64 if f.boss else 0) and absf(f.y-hero.y) < (205 if step == 3 or f.boss else 138):
					basic_hit(f,step,attributes[3],jumps>0,face,"","",primary().kind,leader)
		swing_face=face
		swing_stop=0.0 if primary().kind in RANGED_BASIC else hit_pause
	elif key == "flare":
		if mp < cost():
			effect(hero-Vector2(0,198),"label",0.65,"灵力不足")
			return
		match gift(primary()):
			"天枢":
				if mp>=max_mp:
					cooldown.call=0
			"凝光":
				if mp>=max_mp:
					energy=mini(100,energy+35)
			"花雨": heal_player(max_hp*.05)
			"莲心":
				if mp>=max_mp:
					heal_player(max_hp*.12)
					grace=maxf(grace,2.0)
		mp -= cost()
		fire_forward(axis,false)
	elif key == "call":
		var burst=energy==100
		if partner<0 and not burst:
			effect(hero-Vector2(0,196),"label",.9,"命中敌人积攒战意")
			return
		cue.emit("roar")
		if primary().kind==15 or partner==15:
			style.tempo=3.5
			Styles.flash(self,15,hero)
		if burst:
			frenzy=FRENZY_TIME+1.5*card_count(23)+(2 if gift(primary())=="长明" else 0)
			energy=0
			grace=maxf(grace,1.15)
			if partner<0:
				effect(Vector2(width*.5,179),"notice",.95,"灵焰爆发")
		if partner>=0:
			effect(hero-Vector2(0,184),"ally",.95,partner,face)
			special(team[assist],true)
			match gift(primary()):
				"灯信": mp=minf(max_mp,mp+25)
				"蜂拥": style.tempo=maxf(style.tempo,4.0)
				"共生": heal_player(.12*max_hp)
				"筑堤": grace=maxf(grace,3.0)
		if burst and partner>=0:
			var first=spell()[1]
			var second=effective_move(team[assist],team[assist].move)[1]
			effect(hero-Vector2(0,95),"burst",.69,[first,second])
			effect(Vector2(width*.5,189),"notice",1.18,first+" · "+second+"   双灵合鸣")
			for f in foes:
				strike(f,58+attributes[3],true,first)
				strike(f,50+loadout_stats(team[assist],in_void())[3],true,second,true,gift(team[assist]))
			shake=10
	cooldown[key] = REUSE[key]*(.6 if key=="dash" and blessing==1 else 1.0)*(.7 if key=="dash" and relic(1) else 1.0)

	if key=="dash":
		cooldown.dash*=pow(.82,card_count(9))
		match gift(primary()):
			"追沙": cooldown.flare=maxf(0,cooldown.flare-1)
			"踏雪": slow=maxf(slow,1.0)
			"追云": cooldown.dash*=.5
	if key=="flare" and in_void():
		cooldown.flare*=pow(.85,rift.cards[4])
	if key=="call":
		cooldown.call*=pow(.85,card_count(18))
	if key=="claw":
		cooldown.claw*=pow(.88,card_count(17))
		if frenzy>0:
			cooldown.claw*=.70
		if style.tempo>0:
			cooldown.claw*=.70

func armored(f):
	return f.get("armor",0.0)>0

func register_hit(f):
	if armored(f):
		return
	if not f.has("hits"):
		f.hits=[]
	while not f.hits.is_empty() and now-f.hits.front()>1.6:
		f.hits.pop_front()
	f.hits.append(now)
	if f.hits.size()<POISE_HITS-int("不屈" in f.get("traits",[])):
		return
	f.hits.clear()
	f.armor=POISE_TIME
	f.bind=0.0
	f.push=0.0
	f.lift=0.0
	f.air_v=0.0
	if not f.flying:
		f.y=FLOOR_Y
	if f.state=="rest":
		f.state="walk"
		f.timer=.1

func perk_count(id):
	var n=0
	for idx in primary().worn:
		if idx>=0:
			n+=gear[idx].perks.count(id)
	return n

func heal_player(amount):
	var gain=mini(max_hp-hp,roundi(amount))
	if gain>0:
		hp+=gain
		effect(hero-Vector2(0,155),"label",.55,"+"+str(gain))

# Secondary hits can finish enemies and award loot but never chain into another proc.
func trigger_perks(f,pos,damage):
	var leech=.04*perk_count(0)+.03*card_count(7)
	if leech>0:
		heal_player(damage*leech)
	mp=minf(max_mp,mp+3*perk_count(1))
	var arc_chance=.20*perk_count(2)+.18*card_count(8)
	if arc_chance>0 and rng.randf()<arc_chance:
		for other in foes:
			if other!=f and other.hp>0:
				effect(pos,"arc",.33,foe_center(other)-pos)
				strike(other,roundi(attributes[3]*.70),false,"雷",false)
				break
	if perk_count(3)>0 and rng.randf()<.15*perk_count(3):
		slow=maxf(slow,1.0)
		effect(pos,"impact",.4,"冰")
	if perk_count(5)>0 and rng.randf()<.25*perk_count(5):
		cooldown.flare=maxf(0,cooldown.flare-1.0)
	if f.hp>0:
		return
	var blast=perk_count(6)+.60*card_count(15)
	if blast>0:
		effect(pos,"nova",.43)
		for other in foes:
			if other.hp>0 and pos.distance_to(foe_center(other))<=220:
				strike(other,roundi(attributes[3]*blast),false,"火",false)

# Projectiles remember their caster even if the player swaps before impact.
# Secondary hits don't trigger talents again or generate a second kill.
func on_talent_hit(key,f,pos,dealt,mult,hit_step):
	match key:
		"拾贝":
			if hit_step==2:
				mp=minf(max_mp,mp+12)
		"桃香":
			if hit_step==3:
				heal_player(.03*max_hp)
		"采蜜":
			if f.hp<=0:
				cooldown.call=maxf(0,cooldown.call-3)
		"封砂":
			if hit_step==3:
				Styles.bind(self,f,"土",1.2)
		"新芽":
			if f.hp<=0:
				heal_player(.06*max_hp)
		"秋收":
			if f.hp<=0:
				mp=minf(max_mp,mp+30)
		"寻宝":
			if hit_step==1 and frenzy<=0:
				energy=mini(100,energy+6)
		"探穴":
			if hit_step==3:
				cooldown.dash=0
		"蓄电":
			if mult>1:
				mp=minf(max_mp,mp+10)
		"夜行": heal_player(.08*dealt)
		"泉涌": mp=minf(max_mp,mp+4)
		"鸣雷":
			if mult>1 and frenzy<=0:
				energy=mini(100,energy+10)
		"地脉":
			if hit_step==3:
				grace=maxf(grace,.6)
		"轻蹄": cooldown.dash=maxf(0,cooldown.dash-.2)
		"长歌": cooldown.call=maxf(0,cooldown.call-.6)
		"流沙": cooldown.flare=maxf(0,cooldown.flare-.4)
		"雷嗅":
			for other in foes:
				if other!=f and other.hp>0:
					effect(pos,"arc",.33,foe_center(other)-pos)
					strike(other,roundi(dealt*.4),false,"雷",false)
					break
		"炭火","丹霞":
			if (key=="炭火" and hit_step==3) or (key=="丹霞" and f.hp<=0):
				effect(pos,"nova",.43)
				var blast=roundi(dealt*.4) if key=="炭火" else roundi(f.max*.25)
				for other in foes:
					if other!=f and other.hp>0 and pos.distance_to(foe_center(other))<=220:
						strike(other,blast,false,"火",false)

func strike(f: Dictionary, amount: int, strong: bool, elem="",direct=true,key="",hit_step=0):
	if ended or f.hp <= 0:
		return
	if elem=="":
		elem=ELEMENT[primary().kind]
	if direct and key=="":
		key=gift(primary())
	var mult=factor(elem,ELEMENT[f.kind])
	var defense=0 if key=="快剪" and hit_step==3 else f.stats[4]*.33
	var controlled=f.get("bind",0)>0 or (slow>0 and not armored(f))
	amount=maxi(1,roundi((amount*(1.25 if frenzy>0 else 1.0)-defense)*mult))
	register_hit(f)
	var power=.85 if "坚甲" in f.get("traits",[]) else 1.0
	if f.boss:
		power*=1+.35*card_count(19)
	if hit_step==3:
		power*=1+.40*card_count(22)
	match key:
		"星芒":
			if frenzy>0:
				power*=1.3
		"破财":
			if f.hp==f.max:
				power*=1.6
		"穿云":
			if f.flying or f.lift>0:
				power*=1.35
		"凿冰":
			if elem=="冰":
				power*=1.2
		"过载":
			if mp*10<max_mp*3:
				power*=1.45
		"余烬","心火":
			if elem=="火":
				power*=1.18 if key=="余烬" else 1.25
		"月华":
			if controlled:
				power*=1.5
		"流金":
			if f.hp*5<f.max*2:
				power*=2
		"甲壳":
			if armored(f):
				power*=1.45
	if armored(f):
		power*=.60*(1+.40*card_count(12))
	if hp*2<max_hp:
		power*=1+.35*card_count(13)
	if f.hp*10<f.max*3:
		power*=1+.25*perk_count(4)
	if frenzy>0:
		power*=1+.35*perk_count(7)
	var crit=direct and perk_count(8)>0 and rng.randf()<.20*perk_count(8)
	amount=maxi(1,roundi(amount*power*(2 if crit else 1)))
	var dealt=mini(f.hp,amount)
	f.hp -= amount
	chain += 1
	if frenzy<=0:
		energy=mini(100,energy+roundi((8 if mult>1 else 5)*(2 if blessing==2 else 1)*(1.5 if relic(5) else 1.0)*(1+.4*rift.cards[6] if in_void() else 1.0)))
	best=maxi(best,chain)
	combo = 1.8
	mp = minf(max_mp,mp+4)
	f.hurt = 0.0 if armored(f) else 0.18
	f.push = signf(f.x-hero.x) * (420 if strong else 135) if not f.boss and not armored(f) else 0
	var pos = foe_center(f)
	effect(pos,"spark",0.26)
	var tag=("克制" if mult>1 else "抵抗") if strong and mult!=1 else ""
	if crit:
		tag="天罚"
	effect(pos-Vector2(0,83),"damage",.62 if strong else .55,amount,wave*10+f.seed,tag)
	if strong and f.hp>0 and not armored(f):
		hit_pause=.045
	shake = 5 if strong else 2
	cue.emit("hit")
	if direct:
		if key!="雷嗅" or elem=="雷":
			on_talent_hit(key,f,pos,dealt,mult,hit_step)
		trigger_perks(f,pos,dealt)
	if f.hp <= 0:
		kills+=1
		heal_player(max_hp*(.06*perk_count(9)+.04*card_count(11)))
		energy=mini(100,energy+10*perk_count(9))
		if (tower or in_void()) and form(f.unit)!="":
			collect({"type":"mark","unit":f.unit.duplicate(true)},false)
			effect(pos,"label",1.0,form(f.unit)+NAMES[f.kind]+"印记入囊")
		if in_void():
			return
		award_xp(f.boss)
		if tower:
			return
		var reward=(24 if f.boss else 6)+stage*2
		if trial:
			reward*=2
		coins+=reward
		gain+=reward
		scatter(drops(f.unit,f.boss),pos)

func scatter(items,pos):
	var spacing=63.0
	var span=(items.size()-1)*spacing
	var left=clampf(pos.x-span*.5,86,width-86-span)
	for i in items.size():
		var drop=items[i]
		var center=left+i*spacing
		drop.x=scroll_x+center
		drop.row=0
		# Keep simultaneous defeats legible without moving loot far from the enemy.
		while true:
			var placed=false
			for offset in [0,1,-1,2,-2]:
				var x=center+spacing*offset
				if x<86 or x>width-86:
					continue
				var occupied=false
				for other in ground:
					if other.row==drop.row and absf(other.x-scroll_x-x)<spacing-1:
						occupied=true
						break
				if not occupied:
					drop.x=scroll_x+x
					placed=true
					break
			if placed:
				break
			drop.row+=1
		drop.reached=drop.type=="mark" and form(drop.unit)!=""
		drop.origin=pos+Vector2(scroll_x,0)
		drop.age=0.0
		ground.append(drop)

func gather(dt):
	var picked=false
	for i in range(ground.size()-1,-1,-1):
		var drop=ground[i]
		drop.age+=dt
		if absf(drop.x-scroll_x-hero.x)<=94 and hero.y>=FLOOR_Y-88:
			drop.reached=true
		if drop.age<.32 or not drop.reached:
			continue
		ground.remove_at(i)
		collect(drop)
		if drop.type=="coin":
			gain+=drop.count
		effect(Vector2(drop.x-scroll_x,FLOOR_Y-40-drop.row*63),"pickup",.72,drop)
		picked=true
	if picked:
		cue.emit("coin")

func clear_arena():
	shots.clear()
	traps.clear()
	if in_void():
		offer_rewards()
	elif tower:
		wave+=1
		spawn()
	elif patrol() and pack==0:
		spawn(1)
	elif wave<2:
		pack=0
		phase=Phase.ROAD
		wave+=1
	else:
		phase=Phase.LOOT
		complete()
		if trial:
			tokens[2]+=1
			record("试炼玄令")
		effect(Vector2(width/2,650),"notice",1.2,"首领已击败")

func finish_looting():
	if phase==Phase.LOOT and not ended:
		ended=true
		settled.emit(true)

func hurt(amount:int, elem="", attack=19):
	if ended or phase in [Phase.CHOICE,Phase.GATE]:
		return
	if grace>0:
		if dash>0 and not perfect:
			perfect=true
			if primary().kind==5:
				grace=maxf(grace,1.6)
				Styles.blast(self,5,hero-Vector2(0,75),width,attributes[3]+attributes[4]*2)
			match gift(primary()):
				"深潜": grace=maxf(grace,2.0)
				"逐日": style.tempo=maxf(style.tempo,5.0)
				"燕返": cooldown.dash=0
				"暖羽": heal_player(.1*max_hp)
				"雷震":
					cooldown.call=0
					energy=100
			heal_player(.08*max_hp*card_count(14))
			mp=minf(max_mp,mp+25)
			cooldown.flare=0.0
			if frenzy<=0:
				energy=mini(100,energy+28)
			slow=maxf(slow,.7)
			cue.emit("jump")
			effect(hero-Vector2(0,192),"crit",.85,"完美闪避")
		return
	grace = 0.78
	recoil = 0.14
	var mult=factor(elem,ELEMENT[primary().kind]) if elem!="" else 1.0
	amount=maxi(2,roundi((amount+difficulty*2+attack*.25-attributes[4]*.5)*mult*(1.33 if trial else 1.0)))
	var key=gift(primary())
	match key:
		"护珠":
			if mp>=max_mp:
				amount=ceili(amount*.5)
		"蜕尾":
			mp=minf(max_mp,mp+8)
			cooldown.dash=0
		"琥甲":
			if energy>50:
				amount=ceili(amount*.7)
		"浮冰": cooldown.call=maxf(0,cooldown.call-2)
		"叶伞":
			if jumps>0:
				amount=ceili(amount*.7)
		"余温": mp=minf(max_mp,mp+15)
		"吞炭":
			if elem=="火":
				amount=ceili(amount*.5)
				energy=mini(100,energy+20)
		"泼墨":
			for f in foes:
				if hero.distance_to(foe_center(f))<=300:
					Styles.bind(self,f,"木",1.0)
		"菌衣":
			if hp*2<max_hp:
				amount=ceili(amount*.75)
		"厚土": grace+=.5
		"岩壁": amount=roundi(amount*.82)
		"山魂":
			var absorbed=mini(floori(mp),floori(amount*.5))
			mp-=absorbed
			amount-=absorbed
		"瓦盾","厚脂":
			if (key=="瓦盾" and hp==max_hp) or (key=="厚脂" and elem in ["火","冰"]):
				amount=ceili(amount*.5)
		"炉心":
			energy=mini(100,energy+30)
			cooldown.flare=0
		"沙甲": slow=maxf(slow,2.0)
		"寒壁":
			for f in foes:
				if f.hp>0 and not f.boss and not armored(f) and hero.distance_to(foe_center(f))<=300:
					f.bind=1.5
					f.bound_by="冰"
					effect(foe_center(f),"impact",.46,"冰")
	hp=maxi(0,hp-amount)
	if hp==0 and key=="长生" and not revived:
		revived=true
		heal_player(.35*max_hp)
		grace=2.0
		effect(hero-Vector2(0,212),"label",1.0,"长生 · 花开再世")
	if hp>0 and primary().kind==10:
		Styles.blast(self,10,hero-Vector2(0,75),285,attributes[3]+roundi(amount*.5))
	if hp>0 and key=="铜甲":
		var target=nearest()
		if target!=null:
			effect(foe_center(target),"impact",.46,"金")
			strike(target,amount,false,"金",false)
	shake=9
	effect(hero-Vector2(0,165),"hurt",.65,"-"+str(amount))
	cue.emit("hurt")
	if hp == 0:
		ended = true
		if in_void():
			for id in [leader,assist]:
				if id>=0:
					rift.lost.append(display_name(team[id])+" Lv.%d"%team[id].lv)
			rift.new_team=team.size()==rift.lost.size()
			remove_units([leader,assist])
		settled.emit(false)

func foe_center(f):
	return Vector2(f.x,f.y-(124 if f.boss else 68))

func skill_hit(s,f):
	var at=foe_center(f)
	var first=s.hits.is_empty()
	s.hits.append(f.seed)
	effect(at,"impact",.46,s.element)
	if s.get("echo",false):
		strike(f,s.power,true,s.element,false)
		return
	var key=s.get("gift",gift(primary()))
	if key=="扬帆" and frenzy<=0:
		energy=mini(100,energy+4)
	strike(f,roundi(s.power*1.35) if s.get("charged_spell",false) else s.power,true,s.element,true,key)
	if relic(4):
		slow=maxf(slow,1.0)
	match s.element:
		"雷":
			if first:
				for other in foes:
					if other.hp<=0:
						continue
					if other!=f:
						effect(at,"arc",.33,foe_center(other)-at)
					strike(other,s.chain_power,true,s.element,true,key)
		"火":
			if first and s.center:
				effect(at,"nova",.43)
				for other in foes:
					if other.hp>0 and foe_center(other).distance_to(at)<=175:
						strike(other,roundi(s.power*.25),true,s.element,true,key)
		"水":
			if first:
				var gain_mp=mini(8,max_mp-int(mp))
				mp=minf(max_mp,mp+8)
				if gain_mp>0:
					effect(hero-Vector2(0,139),"label",.65,"法力 +%d"%gain_mp)
		"土":
			if f.hp>0 and not armored(f) and not f.boss and not f.flying:
				f.lift=1.0
				f.air_v=-630.0
				f.state="rest"
				f.timer=.25
		"冰","木":
			if f.hp>0 and not armored(f) and not f.boss:
				f.bind=.65 if s.element=="冰" else .85
				f.bound_by=s.element
				f.push=0.0
		"金":
			if f.hp>0:
				f.sword_delay=.34
				f.sword_power=roundi(s.power*.4)
				f.sword_gift=key
	Styles.on_spell(self,s,f)

func update_foe(f: Dictionary, dt: float):
	f.hurt = maxf(0,f.hurt-dt)
	f.armor=maxf(0,f.get("armor",0.0)-dt)
	if f.get("sand_timer",0)>0:
		f.sand_timer-=dt
		if f.sand_timer<=0:
			slow=maxf(slow,1.3)
			Styles.blast(self,19,foe_center(f),230,f.sand_power)
			if f.hp<=0:
				return
	if f.get("sword_delay",0)>0:
		f.sword_delay-=dt
		if f.sword_delay<=0:
			effect(foe_center(f),"impact",.4,"金")
			strike(f,f.sword_power,true,"金",true,f.get("sword_gift",""))
			if f.hp<=0:
				return
	if f.get("bind",0)>0:
		f.bind-=dt
		return
	if slow>0 and not armored(f):
		dt*=.45
	if in_void() and wave>=5:
		dt*=1+minf(.35,.055*floori(wave/5.0))
	if f.lift>0:
		f.air_v+=1800*dt
		f.lift=maxf(0,f.lift-f.air_v*dt)
		f.y=FLOOR_Y-f.lift
		f.x=clampf(f.x+f.push*dt,85,width-85)
		f.push*=exp(-dt*6)
		return
	f.timer -= dt
	f.release=maxf(0,f.release-dt)
	var dx = hero.x-f.x
	var boss = f.boss
	var flying = f.flying
	if boss and (stage>0 or trial or in_void()) and not f.charged and f.hp*2<f.max:
		f.charged=true
		cue.emit("roar")
		effect(Vector2(width/2,180),"notice",1.0,NAMES[f.kind]+"   破阵")
		effect(Vector2(f.x,FLOOR_Y),"slam",.43)
		for j in range(-1,2):
			traps.append({"time":1.2+abs(j)*.18,"x":hero.x+184*j})
	if flying:
		f.y = FLOOR_Y-146+sin(now*3.8+f.seed)*20
	else:
		f.y = FLOOR_Y
	f.x += f.push*dt
	f.push *= exp(-dt*11)
	if f.state == "walk":
		f.dir = 1.0 if dx >= 0 else -1.0
		var dist = absf(dx)
		if dist > (455 if f.ranged else (345 if boss else 116)):
			f.x += f.dir*dt*(f.stats[2]*.28+difficulty*8+f.seed*3)
		elif f.ranged and dist<238:
			f.x -= f.dir*dt*68
		if f.timer <= 0 and dist < (820 if f.ranged else (470 if boss else 150)):
			f.state = "warn"
			f.timer = (.63 if f.charged else .87) if boss else .57
			f.turn += 1
	elif f.state == "warn" and f.timer <= 0:
		f.release=.30
		if f.ranged:
			var pos = Vector2(f.x,f.y-76)
			var aim = (hero-Vector2(0,55)-pos).normalized()
			for a in ([-.4,-.2,0,.2,.4] if boss else [0.0]):
				shots.append({"p":pos,"muzzle":enemy_emission(f),"v":aim.rotated(a)*(345+difficulty*30),"life":4.5,"good":false,
					"element":ELEMENT[f.kind],"power":f.stats[3]})
			if boss and f.turn%2==0:
				if f.kind==8:
					f.hp=mini(f.max,f.hp+36)
					effect(pos,"label",.6,"花雨 +36")
				elif f.kind==6:
					f.x=width-f.x
					effect(pos,"jump",.4)
				elif stage>=6 and not in_void():
					# Keep the scheduled pattern readable. Do not stack a second
					# barrage on top of it.
					if traps.is_empty():
						forecast()
				else:
					for offset in [-165,0,165]:
						traps.append({"x":hero.x+offset,"time":.95})
			f.state="rest"
			f.timer=(.79 if f.charged else 1.16) if boss else 1.8
		elif boss and f.turn % 2 == 0:
			effect(Vector2(f.x,FLOOR_Y),"slam",0.4)
			cue.emit("roar")
			if absf(dx)<365 and hero.y>FLOOR_Y-95:
				hurt(30,ELEMENT[f.kind],f.stats[3])
			f.state = "rest"
			f.timer = 1.35
		else:
			f.state = "charge"
			f.timer = 0.46 if boss else 0.25
	elif f.state == "charge":
		f.x += dt*f.dir*(845 if boss else 565)
		if absf(dx)<(126 if boss else 79) and hero.y>FLOOR_Y-(148 if boss else 96):
			hurt(24 if boss else 13,ELEMENT[f.kind],f.stats[3])
		if f.timer <= 0:
			f.timer = 1.1
			f.state = "rest"
	elif f.state == "rest" and f.timer <= 0:
		f.state = "walk"
		f.timer = 0.46
	f.x = clampf(f.x,85,width-85)

func tick(dt: float, axis: float, attacking: bool):
	if ended or phase in [Phase.CHOICE,Phase.GATE]:
		return
	if hit_pause>0:
		var paused=minf(dt,hit_pause)
		hit_pause-=paused
		dt-=paused
		if dt<=0:
			return
	frenzy=maxf(0,frenzy-dt)
	for fx in effects.duplicate():
		fx.ttl -= dt
		if fx.ttl<=0:
			effects.erase(fx)
	if axis != 0 or attacking:
		ready = false
	if ready:
		return
	if phase!=Phase.LOOT:
		now += dt
	shake = maxf(0,shake-38*dt)
	grace = maxf(0,grace-dt)
	var was_dashing=dash>0
	style.tempo=maxf(0,style.tempo-dt)
	dash = maxf(0,dash-dt)
	swing = maxf(0,swing-dt)
	recoil = maxf(0,recoil-dt)
	combo = maxf(0,combo-dt)
	if combo <= 0:
		chain = 0
	attack_window = maxf(0,attack_window-dt)
	mp = minf(max_mp,mp+dt*(4+5*rift.cards[3] if in_void() else (10 if blessing==1 else 4)))
	slow=maxf(0,slow-dt)
	pulse+=dt
	if pulse>=6.0 and relic(0):
		pulse=0
		hp=mini(max_hp,hp+roundi(.08*max_hp))
		effect(hero-Vector2(0,175),"label",.75,"葫芦回春")
	for key in cooldown:
		cooldown[key] = maxf(0,cooldown[key]-dt)
	moving = axis != 0
	var start_x=hero.x
	if dash > 0:
		hero.x += face*dt*1270
		if effects.is_empty() or effects.back().kind!="ghost" or effects.back().ttl<0.14:
			effect(hero,"ghost",0.19,"",face)
	elif moving:
		face = signf(axis)
		hero.x += axis*dt*attributes[2]
	vy += 1950*dt
	hero.y += vy*dt
	if hero.y >= FLOOR_Y:
		hero.y = FLOOR_Y
		vy = 0
		jumps = 0
		if style.dive:
			style.dive=false
			if phase==Phase.FIGHT:
				effect(hero,"slam",.4)
				Styles.blast(self,2,hero-Vector2(0,60),305,attributes[3]+attributes[4]*2)
	if phase==Phase.FIGHT:
		hero.x=clampf(hero.x,85,width-85)
		if was_dashing:
			Styles.on_dash(self,start_x,dash<=0)
	else:
		var dx=hero.x-start_x
		hero.x=start_x
		travel(dx)
	gather(dt)
	if phase==Phase.LOOT:
		loot_time+=dt
		if ground.is_empty() and loot_time>.8 and not effects.any(func(fx): return fx.kind=="pickup"):
			finish_looting()
		return
	if attacking:
		act("claw",axis)
	var hazards=in_void() or trial or (stage>=6 and wave>0) or (stage>0 and (stage%3==2 or wave==2))
	if not tower and phase==Phase.FIGHT and hazards:
		if in_void() and wave>=5:
			trap_time-=dt
			if trap_time<=0:
				trap_time=maxf(1.8,4.6-wave*.09)
				traps.append({"time":1.05,"x":hero.x})
				if wave>=10:
					traps.append({"time":1.35,"x":hero.x+200*(1 if hero.x<width*.5 else -1)})
		elif not in_void():
			trap_time -= dt
		if not in_void() and trap_time<=0:
			forecast()
		for trap in traps.duplicate():
			trap.time -= dt
			if trap.time<=0 and absf(trap.x-hero.x)<76:
				hurt(16,weather())
				if ended:
					return
			if trap.time< -0.21:
				traps.erase(trap)
	for s in shots.duplicate():
		s.p += dt*s.v
		s.life -= dt
		if s.has("basic"):
			# Basic shots stop on the first living enemy, unlike piercing skills.
			var victim=null
			var closest=INF
			for f in foes:
				var distance=shot_distance(s,f)
				if f.hp>0 and distance<(116 if f.boss else 74) and distance<closest:
					victim=f
					closest=distance
			if victim!=null:
				basic_hit(victim,s.basic,s.power,s.airborne,s.face,s.element,s.get("gift",""),s.get("kind",-1),s.get("source",-1),absf(victim.x-s.start_x))
				s.life=0
		elif s.good:
			for f in foes:
				if f.hp>0 and not s.hits.has(f.seed) and shot_distance(s,f) < (140 if f.boss else 96):
					skill_hit(s,f)
			# The middle wind blade turns once and can strike each foe again.
			if s.element=="风" and not s.get("echo",false) and (s.center or s.get("gift")=="天游") and not s.returning and (s.p.x<=20 or s.p.x>=width-20):
				s.p.x=clampf(s.p.x,0,width)
				s.returning=true
				s.hits.clear()
				s.face*=-1
				s.v=-s.v
				if s.get("gift")!="乘风":
					s.power=roundi(s.power*.45)
				s.life=width/915.0+.1
		elif s.p.distance_to(hero-Vector2(0,73)) < 67:
			hurt(11,s.element,s.power)
			if ended:
				return
			s.life = 0
		if s.good:
			s.start_x=s.p.x
		if s.life<=0 or s.p.x < -60 or s.p.x > width+60:
			shots.erase(s)
	for f in foes.duplicate():
		if f.hp>0:
			update_foe(f,dt)
			if ended:
				return
		if f.hp<=0:
			foes.erase(f)
	if phase==Phase.FIGHT and foes.is_empty() and not ended:
		clear_arena()
