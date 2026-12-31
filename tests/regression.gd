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
	scene.readonly=true
	root.add_child(scene)
	scene.go("play")
	scene.quiet = true
	scene.set_physics_process(false)
	var b = scene.b
	b.team[0].iv[1]=10
	b.team[0].hidden=false
	b.team[0].boost=-1
	b.team[0].bless=-1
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
	b.mp=100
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
	scene.b=Battle.new()
	b=scene.b
	b.marks[0].hidden=true
	scene.action("seal")
	scene.action("rank0")
	scene.action("contract")
	check(scene.confirm_mark and b.tokens[0]==5 and b.marks.size()==1,"rare warning")
	scene.action("rank4")
	scene.action("contract")
	check(b.assist==1 and b.tokens[4]==0 and b.team[1].hidden,"rare contract")
	scene.action("lead")
	check(b.leader==1 and b.partner==3,"swap squad roles")
	scene.action("world")
	scene.action("isle5")
	check(scene.mode=="world","locked")
	scene.action("isle0")
	scene.action("start")
	check(scene.mode=="play","stage start")
	scene.b.act("dash",1)
	scene.b.hurt(32)
	check(b.perfect and b.energy==28,"perfect dodge")
	b.dash=0
	b.energy=100
	b.cooldown["call"]=8.2
	b.act("call",0.0)
	check(b.energy==0 and b.cooldown["call"]==9.0,"resonance")
	scene.action("retry")
	check(b.energy==0 and b.wave==0,"retry")
	scene.action("world")
	for i in 3:
		scene.action("isle0")
		scene.action("hard")
		scene.action("boon"+str(i))
		check(b.trial and b.blessing==i,"boon")
		var tokens=b.tokens[2]
		for wave in 3:
			for foe in b.foes:
				b.strike(foe,9999,true)
			b.tick(.016,1,false)
		check(b.ended and b.tokens[2]>tokens and b.haul.has("试炼玄令"),"trial drops")
		scene.action("world")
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
		player.rng.seed=width
		player.team[0]=player.individual(3)
		player.adopt(player.individual(0))
		for map in 6:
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
				if frame%12==0 and target and target.state=="warn" and target.timer<.16:
					player.act("dash",axis)
				if target and absf(dx)<170 and target.flying and player.jumps==0:
					player.act("leap",axis)
				player.tick(dt,axis,true)
			print("width ",width," map ",map+1," time ",snappedf(player.now,.1)," hp ",player.hp," coins ",player.coins," wave ",player.wave+1)
			check(player.ended and player.hp>0 and player.wave==2,"full stage "+str(map))
			check(player.stars[map]>0,"star rank")
			for slot in 3:
				var idx=player.materials(map)[slot]
				if idx>=0:
					player.equip(0,idx)
			while player.level<20 and player.coins>=player.price():
				player.upgrade()
		check(player.cleared,"all maps completed")
	systems()
	print("FAILED" if failed else "PASS")
	quit(1 if failed else 0)

func systems():
	var b=Battle.new()
	b.rng.seed=444
	var huge=0
	var small=0
	var hidden=0
	var holy=0
	var mark=0
	var count=100000
	var sample=b.individual(4)
	for i in count:
		var u=b.individual(i%10)
		huge+=int(u.size==1)
		small+=int(u.size==-1)
		hidden+=int(u.hidden)
		holy+=int(u.bless>=0)
		for v in u.iv:
			check(v>=1 and v<=10,"iv bounds")
		b.drops(u,false)
	mark=b.marks.size()-1
	print("100k trials  giant/tiny/hidden/holy/mark ",[huge,small,hidden,holy,mark])
	check(abs(huge-1000)<140 and abs(small-1000)<140 and abs(hidden-5000)<400 and abs(holy-100)<46 and abs(mark-10000)<470,"probabilities")
	b=Battle.new()
	b.rng.seed=21
	b.marks=[sample]
	b.tokens=[0,0,0,0,1]
	check(b.contract(0,1)==-1 and b.marks.size()==1,"insufficient token")
	check(b.contract(0,4)==1 and b.team[1]==sample and b.tokens[4]==0 and b.marks.is_empty(),"exact individual")
	check(b.contract(0,4)==-1,"no duplication")
	b.adopt(b.individual(0))
	b.adopt(b.individual(1))
	check(not b.evolve(2) and not b.evolve(3),"requirements")
	b.coins=999
	for i in 3:
		b.train(2)
	b.essence=1
	check(b.evolve(2) and b.team[2].kind==8 and b.evolve(3) and b.essence==0,"evolutions")
	check(not b.set_move(0,2) and not b.set_move(0,10),"signature and level")
	b.train(0)
	check(b.set_move(0,10),"level unlock")
	b.stones[3]=1
	check(b.set_move(0,15) and b.stones[3]==0 and b.set_move(0,15),"stones")
	check(b.factor("水","火")==1.5 and b.factor("木","金")==.75 and b.factor("雷","风")==1.5,"elements")
	for i in 6:
		for j in 3:
			var item=b.give_item(4*i+j)
			check(b.equip(0,item) and not b.equip(1,item),"unique owner")
			check(b.forge(i)==-1,"protect equipped items")
			b.equip(0,item)
		var relic=b.forge(i)
		check(relic>=0 and b.forge(i)==-1 and b.equip(1,relic),"forge")
	check(b.catalog.size()==24,"all gear seen")
	for i in 6:
		var id=b.give_item(i*4+3)
		b.equip(0,id)
		b.begin()
		check(b.relic(i),"artifact match")
		if i==2:
			check(b.grace==2,"mirror shield")
		if i==3:
			check(b.cost()==15,"water cost")
		if i==1:
			b.act("dash",1)
			check(b.cooldown.dash<1.1,"shoes")
	b.stars=[3,3,3,3,3,3]
	b.claim(5)
	b.claim(5)
	check(b.claims.size()==1 and b.tokens[4]==1,"one claim")
	var cfg=ConfigFile.new()
	cfg.set_value("game","journey",b.export_data())
	var fresh=ConfigFile.new()
	check(fresh.parse(cfg.encode_to_text())==OK,"save parse")
	var c=Battle.new()
	c.restore(fresh.get_value("game","journey"))
	check(c.team==b.team and c.gear==b.gear and c.claims==b.claims and c.tokens==b.tokens,"save round trip")
	c=Battle.new()
	c.restore({"coins":83,"level":4,"collected":7,"partner":2,"stage":2,"unlocked":2,"cleared":true})
	check(c.coins==83 and c.level==4 and c.partner==2 and c.unlocked==3 and c.seen.size()==4,"upgrade save")
	for k in 10:
		var test=Battle.new()
		test.team[0]=test.individual(k)
		test.begin()
		test.act("flare",0)
		check(test.shots.size()>0,"playable species")
