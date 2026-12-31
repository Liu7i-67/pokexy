extends RefCounted

signal cue(name: String)
signal settled(won: bool)
const FLOOR_Y = 514.0
const CHAPTERS = ["枫溪古道", "暮云山门", "月下灵台"]
const NAMES = ["青芽兽", "夜翼蝠", "玄岩王"]
const KINDS = ["bud","dusk","warden"]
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
var swing := 0.0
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
var coins := 0
var level := 1
var stage := 0
var unlocked := 0
var wave := 0
var partner := -1
var collected := 0
var cleared := false
var gain := 0
var link := -1

func begin():
	max_hp = 140 + 18 * (level - 1)
	hp = max_hp
	mp = 100
	wave = 0
	gain = 0
	link = -1
	ready = true
	ended = false
	hero = Vector2(width * 0.235, FLOOR_Y)
	face = 1
	dash = 0
	vy = 0
	jumps = 0
	shake = 0
	combo = 0
	swing = 0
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
	spawn()

func spawn():
	foes.clear()
	shots.clear()
	traps.clear()
	trap_time = 2.2
	var sets = [[0,1,0],[1,0,1,0],[2]]
	var types: Array = sets[wave].duplicate()
	if stage > 0:
		types.append(0 if stage == 1 else 1)
	for j in types.size():
		var kind = types[j]
		var x = width * (0.51 + j * (0.33 / (types.size()-1.0))) if wave < 2 else width * (0.75 + j * 0.14)
		if not ready:
			x = width - x if hero.x > width * 0.5 else x
		var life = int([86,68,565][kind] * (1 + stage * 0.62))
		foes.append({"kind":kind,"x":x,"y":FLOOR_Y - (158 if kind == 1 else 0),"hp":life,"max":life,
			"timer":0.9+j*0.4,"state":"walk","dir":-1.0,"hurt":0.0,"seed":j*2.1,"turn":0,"push":0.0})

func price():
	return 20 + (level - 1) * 15

func upgrade():
	if coins < price() or level >= 10:
		return
	coins -= price()
	level += 1
	max_hp += 18
	hp = mini(max_hp, hp+36)
	cue.emit("coin")

func effect(pos: Vector2, kind: String, duration: float, data = "", angle = 0.0):
	effects.append({"p":pos,"kind":kind,"ttl":duration,"duration":duration,"data":data,"angle":angle})

func nearest():
	var distance := INF
	var best = null
	for foe in foes:
		var d = absf(foe.x-hero.x)
		if foe.hp > 0 and d < distance:
			best = foe
			distance = d
	return best

func act(key: String, axis: float):
	if ended:
		return
	ready = false
	if cooldown[key] > 0 or dash > 0:
		return
	var target = nearest()
	if key == "dash":
		if axis != 0:
			face = signf(axis)
		dash = 0.18
		grace = maxf(grace,0.32)
		cue.emit("slash")
	elif key == "leap":
		if jumps == 2:
			return
		vy = -695 if jumps == 0 else -575
		jumps += 1
		effect(hero,"jump",0.36)
		cue.emit("jump")
	elif key == "claw":
		if target != null and (axis == 0 or absf(target.x-hero.x)<146):
			face = 1 if target.x >= hero.x else -1
		step = (step % 3 + 1) if attack_window>0 else 1
		attack_window = 0.65
		swing = 0.2
		cue.emit("slash")
		var reach = 210 if step == 3 else 158
		for f in foes:
			var gap = (f.x-hero.x)*face
			if gap >= -50 and gap < reach + (64 if f.kind == 2 else 0) and absf(f.y-hero.y) < (205 if step == 3 or f.kind==2 else 138):
				strike(f,[0,16,20,32][step]+level*3,step == 3)
	elif key == "flare":
		if mp < 25:
			effect(hero-Vector2(0,198),"label",0.65,"灵力不足")
			return
		mp -= 25
		var origin = hero - Vector2(0,80)
		var dir := Vector2(face,0)
		if target != null:
			face = 1 if target.x >= hero.x else -1
			dir = (Vector2(target.x,target.y-58)-origin).normalized()
		shots.append({"p":origin,"muzzle":hero+Vector2(145*face,-68),"v":dir*915,"good":true,"hits":[],"life":2.6})
		cue.emit("fire")
	elif key == "call":
		if partner == -1:
			effect(hero-Vector2(0,196),"label",0.9,"击败精灵后可召唤")
			return
		cue.emit("roar")
		effect(hero-Vector2(0,180),"ally",0.95,partner)
		if partner == 0:
			hp = mini(max_hp,hp+40)
			effect(hero-Vector2(0,180),"label",0.75,"生命 +40")
		if partner == 2:
			grace = 4.0
		for f in foes:
			strike(f,[24,72,48][partner]+4*level,true)
	cooldown[key] = REUSE[key]

func strike(f: Dictionary, amount: int, strong: bool):
	if f.hp <= 0:
		return
	f.hp -= amount
	chain += 1
	combo = 1.8
	mp = minf(100,mp+4)
	f.hurt = 0.18
	f.push = signf(f.x-hero.x) * (420 if strong else 135) if f.kind != 2 else 0
	var pos = Vector2(f.x,f.y-(124 if f.kind == 2 else 68))
	effect(pos,"spark",0.26)
	effect(pos-Vector2(0,62),"crit" if strong else "label",0.57,str(amount))
	shake = 5 if strong else 2
	cue.emit("hit")
	if f.hp <= 0:
		var reward = [6,8,26][f.kind]+stage*3
		coins += reward
		gain += reward
		effect(pos,"loot",0.84,str(reward))
		if collected & (1 << f.kind) == 0:
			collected |= 1 << f.kind
			link = f.kind
			if partner < 0:
				partner = f.kind
			effect(Vector2(width/2,196),"notice",1.65,"结契成功   " + NAMES[f.kind])
		cue.emit("coin")

func hurt(amount: int):
	if grace > 0 or ended:
		return
	grace = 0.78
	recoil = 0.14
	hp = maxi(0,hp-amount-stage*3)
	shake = 9
	effect(hero-Vector2(0,165),"hurt",0.65,"-"+str(amount+stage*3))
	cue.emit("hurt")
	if hp == 0:
		ended = true
		settled.emit(false)

func update_foe(f: Dictionary, dt: float):
	f.hurt = maxf(0,f.hurt-dt)
	f.timer -= dt
	var dx = hero.x-f.x
	var boss = f.kind == 2
	var flying = f.kind == 1
	if flying:
		f.y = FLOOR_Y-146+sin(now*3.8+f.seed)*20
	else:
		f.y = FLOOR_Y
	f.x += f.push*dt
	f.push *= exp(-dt*11)
	if f.state == "walk":
		f.dir = 1.0 if dx >= 0 else -1.0
		var dist = absf(dx)
		if dist > (540 if flying else (345 if boss else 116)):
			f.x += f.dir*dt*(114+stage*15+f.seed*4)
		elif flying and dist<265:
			f.x -= f.dir*dt*68
		if f.timer <= 0 and dist < (820 if flying else (470 if boss else 150)):
			f.state = "warn"
			f.timer = 0.83 if boss else 0.57
			f.turn += 1
	elif f.state == "warn" and f.timer <= 0:
		if flying:
			var pos = Vector2(f.x,f.y-66)
			var aim = (hero-Vector2(0,55)-pos).normalized()
			shots.append({"p":pos,"v":aim*(350+stage*38),"life":4.5,"good":false})
			f.state = "rest"
			f.timer = 1.75
		elif boss and f.turn % 2 == 0:
			effect(Vector2(f.x,FLOOR_Y),"slam",0.4)
			cue.emit("roar")
			if absf(dx)<365 and hero.y>FLOOR_Y-95:
				hurt(30)
			f.state = "rest"
			f.timer = 1.35
		else:
			f.state = "charge"
			f.timer = 0.46 if boss else 0.25
	elif f.state == "charge":
		f.x += dt*f.dir*(845 if boss else 565)
		if absf(dx)<(126 if boss else 79) and hero.y>FLOOR_Y-(148 if boss else 96):
			hurt(24 if boss else 13)
		if f.timer <= 0:
			f.timer = 1.1
			f.state = "rest"
	elif f.state == "rest" and f.timer <= 0:
		f.state = "walk"
		f.timer = 0.46
	f.x = clampf(f.x,85,width-85)

func tick(dt: float, axis: float, attacking: bool):
	if ended:
		return
	for fx in effects.duplicate():
		fx.ttl -= dt
		if fx.ttl<=0:
			effects.erase(fx)
	if axis != 0 or attacking:
		ready = false
	if ready:
		return
	now += dt
	shake = maxf(0,shake-38*dt)
	grace = maxf(0,grace-dt)
	dash = maxf(0,dash-dt)
	swing = maxf(0,swing-dt)
	recoil = maxf(0,recoil-dt)
	combo = maxf(0,combo-dt)
	if combo <= 0:
		chain = 0
	attack_window = maxf(0,attack_window-dt)
	mp = minf(100,mp+dt*4)
	for key in cooldown:
		cooldown[key] = maxf(0,cooldown[key]-dt)
	moving = axis != 0
	if dash > 0:
		hero.x += face*dt*1270
		if effects.is_empty() or effects.back().kind!="ghost" or effects.back().ttl<0.14:
			effect(hero,"ghost",0.19,"",face)
	elif moving:
		face = signf(axis)
		hero.x += axis*dt*409
	vy += 1950*dt
	hero.y += vy*dt
	if hero.y >= FLOOR_Y:
		hero.y = FLOOR_Y
		vy = 0
		jumps = 0
	hero.x = clampf(hero.x,85,width-85)
	if attacking:
		act("claw",axis)
	if stage>0 and (stage==2 or wave==2):
		trap_time -= dt
		if trap_time<=0:
			trap_time = 4.3 if stage==1 else 3.4
			traps.append({"time":1.0,"x":hero.x})
			if stage==2 and wave==2:
				traps.append({"time":1.2,"x":hero.x + (266 if hero.x<width/2 else -266)})
		for trap in traps.duplicate():
			trap.time -= dt
			if trap.time<=0 and absf(trap.x-hero.x)<76:
				hurt(16)
			if trap.time< -0.21:
				traps.erase(trap)
	for s in shots.duplicate():
		s.p += dt*s.v
		s.life -= dt
		if s.good:
			for f in foes:
				if not s.hits.has(f.seed) and s.p.distance_to(Vector2(f.x,f.y-72)) < (140 if f.kind==2 else 96):
					strike(f,48+level*6,true)
					s.hits.append(f.seed)
		elif s.p.distance_to(hero-Vector2(0,73)) < 67:
			hurt(11)
			s.life = 0
		if s.life<=0 or s.p.x < -60 or s.p.x > width+60:
			shots.erase(s)
	for f in foes.duplicate():
		if f.hp <= 0:
			foes.erase(f)
		else:
			update_foe(f,dt)
	if foes.is_empty() and not ended:
		if wave < 2:
			wave += 1
			spawn()
			grace = maxf(grace,1.15)
			effect(Vector2(width/2,142),"notice",1.7,"首领降临   玄岩王" if wave==2 else "第二波来袭")
		else:
			ended = true
			unlocked = maxi(unlocked,mini(2,stage+1))
			cleared = cleared or stage == 2
			settled.emit(true)

