extends RefCounted
## Heights are in world units. Only the camera offset changes when a ledge is reached.
const ROUTES=[
	{"name":"丹霞云栈","scene":"dawn","secret":"沉钟古庭","boss":20,"keeper":5,
	"steps":[-340,-110,120,340,110,-125,-360,-95,165],"rise":112,
	"drift":[],"seal":4,"code":["claw","flare"],"hint":"金钟回响，余音震地"},
	{"name":"流萤飞瀑","scene":"firefly","secret":"镜花水府","boss":14,"keeper":8,
	"steps":[320,70,-155,-395,-145,115,380,140,-120,-375,-115],"rise":136,
	"drift":[2,5,8],"seal":6,"code":["flare","dash"],"hint":"花雨愈伤，水柱追身"},
	{"name":"星落天阶","scene":"stair","secret":"裂星兽冢","boss":27,"keeper":29,
	"steps":[-400,-145,95,345,85,-170,-413,-176,87,350,108,-150,110],"rise":154,
	"drift":[1,3,5,7,9,11],"seal":8,"code":["dash","claw","flare"],"hint":"连环震波，从两侧合拢"}
]
const KEYS={"claw":"普攻 J","flare":"战技 U","dash":"闪避 L"}
const RARE_CHANCE=15
const LIGHTS=[1,2,3]
var index:int
var route:Dictionary
var secret=false
var standing=0
var highest=0
var camera_step=0
var entry_level:int
var offset=0.0
var lights=[]
var progress=0
var message=""
var until=0.0
var record=false
var falls=0
var rare=false
var buffer=0.0

func _init(i:int,level:int):
	entry_level=level
	index=i
	route=ROUTES[i]

func top():
	return route.steps.size()-1

func place():
	return route.secret if secret else route.name

func span(i):
	return 255 if i in [0,route.seal,top()] else 222-index*22

func point(b,i,time):
	var move=sin(time*1.8+i)*60 if i in route.drift else 0.0
	return Vector2(b.width*.5+route.steps[i]+move,b.FLOOR_Y+offset-i*route.rise)

func note(b,words):
	message=words
	until=b.now+1.4

func input(b,key):
	if key=="leap":
		# Queue an early second jump or the next takeoff just before landing.
		if b.cooldown.leap>0 or b.dash>0 or b.jumps>=(3 if b.gift(b.primary())=="追云" else 2):
			buffer=.13
			return true
		standing=-1
		progress=0
		buffer=0
		return false
	if standing==route.seal and key in KEYS:
		if key==route.code[progress]:
			progress+=1
			until=0
			b.cue.emit("coin")
			b.effect(b.hero,"jump",.35)
			if progress==route.code.size():
				arena(b,true)
		else:
			progress=0
			note(b,"符文熄灭，再试一次")
		return true
	# Keep the dash available in midair. Attacks are only used to play the seals.
	return key!="dash"

func tick(b,dt,axis):
	if buffer>0:
		buffer=maxf(0,buffer-dt)
		if b.cooldown.leap<=0 and b.dash<=0 and b.jumps<(3 if b.gift(b.primary())=="追云" else 2):
			buffer=0
			b.act("leap",axis)
	if standing>=0:
		b.hero.x+=point(b,standing,b.now).x-point(b,standing,b.now-dt).x
	if b.dash>0:
		b.hero.x+=b.face*dt*1270
	elif axis!=0:
		b.face=signf(axis)
		b.hero.x+=axis*dt*clampf(b.attributes[2],435,520)
	b.hero.x=clampf(b.hero.x,85,b.width-85)
	var previous=b.hero.y
	b.vy+=1950*dt
	b.hero.y+=b.vy*dt
	standing=-1
	if b.vy>=0:
		for i in range(top(),-1,-1):
			var p=point(b,i,b.now)
			if previous>p.y+.01 or b.hero.y<p.y or absf(p.x-b.hero.x)>span(i)*.5+9:
				continue
			standing=i
			camera_step=i
			b.hero.y=p.y
			b.vy=0
			b.jumps=0
			highest=maxi(highest,i)
			if i==top():
				arena(b,false)
				return
			if i in LIGHTS and i not in lights and absf(p.x-b.hero.x)<52:
				lights.append(i)
				b.energy=mini(100,b.energy+20)
				b.cue.emit("coin")
				note(b,"集齐三盏灯，胜利额外得融灵石" if lights.size()==3 else "点灯  ·  战意 +20")
			break
	if standing!=route.seal:
		progress=0
	if b.hero.y>745:
		falls+=1
		standing=highest
		camera_step=highest
		offset=highest*route.rise
		b.hero=point(b,highest,b.now)
		b.jumps=0
		b.vy=0
		b.dash=0
		buffer=0
		note(b,"云风托起，回到第 %d 阶"%highest)
		b.cue.emit("jump")
	# Ease up after landing, without moving the world at the apex of a jump.
	var shift=(camera_step*route.rise-offset)*(1-exp(-9*dt))
	offset+=shift
	b.hero.y+=shift
	for fx in b.effects:
		fx.p.y+=shift

func arena(b,hidden):
	secret=hidden
	b.hero=Vector2(b.width*.25,b.FLOOR_Y)
	b.face=1
	b.dash=0
	b.vy=0
	b.jumps=0
	b.effects.clear()
	b.cooldown.dash=0
	b.cooldown.leap=0
	b.wave=2
	b.spawn()
	b.cue.emit("roar")

func hazard(b):
	# Mark the lanes before the hit. From half health these patterns come faster.
	var enraged=b.foes[0].get("charged",false)
	b.trap_time=3.2 if enraged else 4.3
	var x=b.hero.x
	match index:
		0:
			for j in [-1,0,1]:
				b.traps.append({"time":.95+.35*abs(j),"x":x+220*j})
		1:
			for j in 3:
				b.traps.append({"time":.92+.33*j,"x":x+192*j*b.face})
		2:
			for j in range(-2,3):
				b.traps.append({"time":1.62-.37*abs(j),"x":x+180*j})

func reward(b,unit):
	var payout=45+index*15+(25 if secret else 0)+(20 if falls==0 else 0)
	b.coins+=payout
	b.gain+=payout
	if lights.size()==LIGHTS.size():
		b.collect({"type":"fusion"})
	if secret:
		rare=b.rng.randi_range(1,100)<=RARE_CHANCE
		b.collect({"type":"token","rank":4 if rare else 2})
	else:
		b.collect({"type":"ore","count":2+index})
	if b.form(unit)!="" or b.rng.randi_range(1,100)<=25:
		b.collect({"type":"mark","unit":unit.duplicate(true)})
	b.cue.emit("coin")

func complete(b):
	var best=b.ascent_times.get(place(),INF)
	record=b.now<best
	if record:
		b.ascent_times[place()]=b.now
	b.phase=b.Phase.LOOT
	b.effect(Vector2(b.width/2,625),"notice",1.1,"稀有掉落  ·  天令" if rare else "秘境已破" if secret else "登顶成功")
