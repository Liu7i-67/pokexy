extends SceneTree
# Reproducible capture. Only an in-memory profile is used.
var scene
var b
var frames=0
var phase=0
var bag_frames=0
var rest=0
var schedule={
	38:"gift",71:"discard",105:"back",124:"contract",164:"back",186:"isle0",229:"start"
}

func _initialize():
	start.call_deferred()

func start():
	scene=load("res://main.tscn").instantiate()
	scene.readonly=true
	root.add_child(scene)
	scene.set_physics_process(false)
	b=scene.b
	b.rng.seed=1440
	b.team[0]=b.individual(3)
	b.team[0].luck=10
	b.marks[0]=b.individual(0)
	b.begin()

func play(dt):
	if b.phase!=b.Phase.FIGHT:
		var dir=1.0
		if b.phase==b.Phase.LOOT and not b.ground.is_empty():
			var gap=b.ground.back().x-b.scroll_x-b.hero.x
			dir=signf(gap) if absf(gap)>24 else 0.0
		scene.joystick.x=dir*44
		b.tick(dt,dir,false)
		return
	var target=b.nearest()
	var dx=target.x-b.hero.x if target!=null else 0
	var axis=signf(dx) if absf(dx)>96 else 0.0
	scene.joystick.x=axis*44
	if b.now>.42 and b.cooldown.flare<=0 and b.mp>=b.cost():
		b.act("flare",axis)
	if b.energy==100 or (b.hp<b.max_hp-45 and b.cooldown.call==0):
		b.act("call",axis)
	if target and target.state=="warn" and target.timer<.15 and b.cooldown.dash<=0:
		b.act("dash",axis)
	if target and absf(dx)<170 and (target.flying or target.lift>0) and b.jumps==0:
		b.act("leap",axis)
	b.tick(dt,axis,true)

func _process(_delta):
	if scene==null:
		return false
	# Movie capture may lose OS focus when another preview window opens.
	if scene.mode=="pause":
		scene.toggle_pause()
	frames+=1
	scene.clock+=1.0/30
	if schedule.has(frames):
		scene.action(schedule[frames])
	if phase==1 and bag_frames<129 and b.now>=1.2 and not b.ended:
		bag_frames+=1
		match bag_frames:
			1: scene.action("bag")
			28:
				for i in b.gear.size():
					var item=b.gear[i]
					if item.owner==-1:
						scene.action("slot"+str(item.id%4))
						break
			51:
				var options=scene.matching()
				if not options.is_empty():
					scene.action("wear"+str(options[0]))
			83: scene.action("supply")
			129: scene.action("back")
	if scene.mode=="play":
		for i in 2:
			if not b.ended:
				play(1.0/60)
	elif b.ended:
		rest+=1
		if phase==0:
			match rest:
				49:scene.action("world")
				83:
					# Supply missing materials for the crafting demonstration.
					for slot in 3:
						if b.materials(0)[slot]<0:
							b.give_item(slot)
					scene.action("forge")
				88:scene.action("region0")
				139:scene.action("make")
				166:scene.action("wear"+str(b.gear.size()-1))
				218:scene.action("back")
				225:scene.action("lottery")
				243:scene.action("draw_one")
				273:scene.action("back")
				279:scene.action("team")
				291:scene.action("unit1")
				312:
					b.pills=maxi(1,b.pills)
					scene.action("pill")
				358:scene.action("evolve")
				405:scene.action("lead")
				429:scene.action("back")
				442:scene.action("dex")
				479:scene.action("kind2")
				520:scene.action("back")
				546:
					# Exhibition cut to the last island, with a different squad.
					b.adopt(b.individual(6))
					b.leader=2
					b.assist=1
					b.team[b.leader].lv=26
					b.stage=5
					b.unlocked=5
					scene.action("isle5")
				595:
					scene.enter()
					b.wave=2
					b.scroll_x=b.arena_start()
					b.spawn(1)
					b.ready=false
					phase=1
					rest=0
		elif rest>=61:
			return true
	scene.queue_redraw()
	return false
