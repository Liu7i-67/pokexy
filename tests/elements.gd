extends SceneTree
# A slowed tour of eight primary skills in a memory-only training fight.
const CASTERS=[3,6,2,0,4,7,5,9]
const FRAMES=84
var game
var tick=0

func _initialize():
	start.call_deferred()

func start():
	game=load("res://main.tscn").instantiate()
	game.readonly=true
	root.add_child(game)
	game.set_physics_process(false)
	game.quiet=true
	game.go("play")
	game.b.rng.seed=1234

func _process(_delta):
	if game==null:
		return false
	if tick>=CASTERS.size()*FRAMES:
		return true
	var b=game.b
	var frame=tick%FRAMES
	if frame==0:
		var k=CASTERS[floori(tick/float(FRAMES))]
		var u=b.individual(k)
		u.scale=1.0
		u.luck=0
		b.team[0]=u
		b.stage=k%6
		b.begin()
		b.hero.x=255
		b.spawn()
		b.effects.clear()
		b.foes.resize(3)
		for j in b.foes.size():
			var f=b.foes[j]
			f.x=860+j*171
			f.state="rest"
			f.timer=4
			f.hp=500
			f.max=500
			f.unit.scale=1.0
		b.effect(Vector2(game.W*.5,159),"notice",2.2,b.NAMES[k]+"   ·   "+b.spell()[0]+"   ·   "+b.IMPACT[b.spell()[1]])
	if frame==10:
		b.act("flare",1)
	var dt=1.0/54
	game.clock+=dt
	b.tick(dt,0,false)
	game.queue_redraw()
	tick+=1
	return false
