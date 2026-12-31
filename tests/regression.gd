extends SceneTree

const Battle = preload("res://src/battle.gd")
var failed := false

func check(condition, msg):
	if not condition:
		failed = true
		push_error(msg)

func _initialize():
	run.call_deferred()

func run():
	var dt = 1.0/60
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.quiet = true
	scene.set_physics_process(false)
	var b = scene.b
	b.begin()
	for i in 360:
		b.tick(dt,0,false)
	check(b.ready and b.hp==b.max_hp,"opening state")
	var start = b.hero
	for id in [0,1,2]:
		var input = InputEventScreenTouch.new()
		input.index=id
		input.position = [scene.stick+Vector2(60,0),Vector2(scene.W-123,704),Vector2(scene.W-293,717)][id]+Vector2(0,scene.offset_y)
		input.pressed=true
		scene._input(input)
	for i in 20:
		scene._physics_process(dt)
	print('touch ',scene.touch,' pos ',b.hero,' start ',start,' step ',b.step,' jump ',b.jumps,' offset ',scene.offset_y,' size ',scene.size)
	check(b.hero.x>start.x+90 and b.hero.y<start.y-100 and b.step==2,"multitouch")
	scene.clear_input()
	b.act("leap",0)
	check(b.jumps==2,"double jump")
	for i in 28:
		b.tick(dt,0,false)
	b.act("leap",0)
	check(b.jumps==2 and b.vy>0,"prevent third jump")
	b.act("dash",1)
	var health = b.hp
	b.hurt(60)
	check(b.hp==health,"dash immunity")
	check(scene.hero_pose()==15,"dash pose")
	b.begin()
	for energy in [0,24,25,49,50,74,75,99,100]:
		b.mp=energy
		check(scene.lit_rings()==floori(energy/25.0),"ring threshold "+str(energy))
	b.act("flare",0.0)
	check(scene.hero_pose()==17 and scene.lit_rings()==3,"cast and tail")
	b.begin()
	for n in 3:
		b.act("claw",0)
		check(scene.hero_pose()==19+4*n,"staff swing "+str(n))
		for tick in 16:
			b.tick(dt,0,false)
	b.begin()
	b.act("leap",0)
	check(scene.hero_pose()==13,"takeoff")
	b.hurt(1)
	check(scene.hero_pose()==16,"hit")
	scene.mode="guide"
	scene.toggle_pause()
	check(scene.mode=="play","leave field guide")
	scene.queue_free()
	await process_frame
	var loser = Battle.new()
	loser.begin()
	loser.act("leap",0)
	for i in 3600:
		loser.tick(dt,0,false)
	check(loser.ended and loser.hp==0,"lose to unattended enemies")
	for width in [1440,1800,1920]:
		var player = Battle.new()
		player.width = width
		for map in 3:
			player.stage = map
			player.begin()
			for frame in 7200:
				if player.ended:
					break
				var target = player.nearest()
				var dx = target.x-player.hero.x if target!=null else 0
				var axis = signf(dx) if absf(dx)>96 else 0.0
				if frame%15==0:
					player.act("flare",axis)
				if frame%60==0 and player.partner>=0 and player.hp<player.max_hp-30:
					player.act("call",axis)
				if target and absf(dx)<170 and target.kind==1 and player.jumps==0:
					player.act("leap",axis)
				player.tick(dt,axis,true)
			print("width ",width," map ",map+1," time ",snappedf(player.now,.1)," hp ",player.hp," coins ",player.coins," wave ",player.wave+1)
			check(player.ended and player.hp>0 and player.wave==2,"full stage "+str(map))
			check(player.collected==7,"collect every ally")
			while player.level<10 and player.coins>=player.price():
				player.upgrade()
		check(player.cleared,"all maps completed")
	print("FAILED" if failed else "PASS")
	quit(1 if failed else 0)
