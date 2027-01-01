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
	scene.action("isle0")
	scene.action("hard")
	check(scene.mode=="stage","trial locked before completion")
	scene.action("back")
	b.complete()
	for i in 3:
		scene.action("isle0")
		scene.action("hard")
		scene.action("boon"+str(i))
		check(b.trial and b.blessing==i,"boon")
		var tokens=b.tokens[2]
		for wave in 3:
			advance(b)
			for foe in b.foes:
				b.strike(foe,9999,true)
			b.tick(.016,1,false)
		b.finish_looting()
		check(b.ended and b.tokens[2]>tokens and b.haul.has("试炼玄令"),"trial drops")
		scene.action("world")
	map_navigation(scene)
	field_controls(scene)
	tower_and_sales(scene)
	new_species(scene)
	attack_animations(scene)
	scene.queue_free()
	await process_frame
	var loser = Battle.new()
	loser.begin()
	advance(loser)
	loser.act("leap",0)
	for i in 3600:
		loser.tick(dt,0,false)
	check(loser.ended and loser.hp==0,"lose to unattended enemies")
	for width in [1440,1800,1920]:
		var player = Battle.new()
		player.width = width
		player.rng.seed=width
		player.team.clear()
		player.adopt(player.individual(3))
		player.adopt(player.individual(0))
		for map in player.CHAPTERS.size():
			player.stage = map
			player.begin()
			for frame in 7200:
				if player.ended:
					break
				if player.phase!=player.Phase.FIGHT:
					var dir=1.0
					if player.phase==player.Phase.LOOT and not player.ground.is_empty():
						var gap=player.ground.back().x-player.scroll_x-player.hero.x
						dir=signf(gap) if absf(gap)>24 else 0.0
					player.tick(dt,dir,false)
					continue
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
			print("width ",width," map ",map+1," time ",snappedf(player.now,.1)," lv ",player.level," hp ",player.hp," coins ",player.coins," wave ",player.wave+1)
			check(player.ended and player.hp>0 and player.wave==2,"full stage "+str(map))
			check(player.completed(map),"completion unlocks trial")
			for slot in 3:
				var idx=player.materials(player.gear_region(map))[slot]
				if idx>=0:
					player.equip(0,idx)
			check(player.pills<=map+1 and player.gain>0 and player.level>=map*2+3,"natural progression")
		check(player.cleared,"all maps completed")
	route_and_loot()
	growth()
	combat()
	ranged_attacks()
	projectile_direction()
	progression_and_luck()
	lottery()
	systems()
	print("FAILED" if failed else "PASS")
	quit(1 if failed else 0)

func map_touch(scene,id,point,pressed):
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=point+Vector2(0,scene.offset_y)
	event.pressed=pressed
	scene._input(event)

func map_navigation(scene):
	scene.b=Battle.new()
	scene.go("world")
	var chart=scene.chart
	chart.reset()
	var first=chart.screen_point(chart.PLACES.valley)
	var gate=chart.screen_point(chart.PLACES.gate)
	map_touch(scene,0,gate,true)
	map_touch(scene,0,gate,false)
	check(scene.mode=="world" and scene.notice.contains("枫溪古道"),"locked map")
	map_touch(scene,0,first,true)
	var drag=InputEventScreenDrag.new()
	drag.position=first+Vector2(83,scene.offset_y)
	scene._input(drag)
	map_touch(scene,0,first+Vector2(83,0),false)
	check(scene.mode=="world" and chart.screen_point(chart.PLACES.valley).is_equal_approx(first+Vector2(83,0)),"drag without entering")
	chart.reset()
	map_touch(scene,0,first,true)
	map_touch(scene,1,first+Vector2(200,0),true)
	drag.index=1
	drag.position=first+Vector2(300,scene.offset_y)
	scene._input(drag)
	map_touch(scene,1,first+Vector2(300,0),false)
	map_touch(scene,0,first,false)
	check(is_equal_approx(chart.zoom,1.5) and chart.screen_point(chart.PLACES.valley).is_equal_approx(first),"pinch anchor")
	check(scene.mode=="world" and chart.fingers.is_empty(),"pinch does not select")
	var mouse=InputEventMouseButton.new()
	mouse.position=first+Vector2(0,scene.offset_y)
	mouse.pressed=true
	mouse.button_index=MOUSE_BUTTON_WHEEL_DOWN
	scene._input(mouse)
	check(chart.zoom<1.5 and chart.zoom>1.0,"mouse wheel")
	mouse.button_index=MOUSE_BUTTON_LEFT
	scene._input(mouse)
	var motion=InputEventMouseMotion.new()
	motion.position=mouse.position+Vector2(40,25)
	scene._input(motion)
	mouse.position=motion.position
	mouse.pressed=false
	scene._input(mouse)
	check(scene.mode=="world" and chart.screen_point(chart.PLACES.valley).is_equal_approx(first+Vector2(40,25)),"mouse drag")
	mouse.pressed=true
	scene._input(mouse)
	mouse.pressed=false
	scene._input(mouse)
	check(scene.mode=="stage" and scene.b.stage==0,"tap transformed island")
	scene.go("world")
	chart.zoom_at(first,50)
	check(chart.zoom==chart.MAX_ZOOM,"zoom in limit")
	chart.zoom_at(first,.001)
	check(chart.zoom==chart.MIN_ZOOM,"zoom out limit")
	chart.reset()
	map_touch(scene,0,first,true)
	scene.clear_input()
	map_touch(scene,0,first,false)
	check(scene.mode=="world","interrupted gesture")
	check(scene.b.RECOMMENDED.size()==scene.b.CHAPTERS.size(),"recommendations match chapters")
	for key in scene.b.SCENES:
		check(chart.PLACES.has(key),"map placement "+key)

func field_controls(scene):
	var b=Battle.new()
	scene.b=b
	b.width=scene.W
	b.adopt(b.individual(0))
	b.marks.append(b.individual(1))
	scene.go("seal")
	scene.pick=1
	var tokens=b.tokens.duplicate()
	scene.action("discard")
	check(scene.mode=="discard" and b.marks.size()==2,"discard requires confirmation")
	scene.action("back")
	check(scene.mode=="seal" and b.marks.size()==2,"cancel discard")
	scene.action("discard")
	scene.action("discard_yes")
	check(scene.pick==0 and b.marks.size()==1 and b.marks[0].kind==0,"discard selected individual")
	scene.action("discard")
	scene.action("discard_yes")
	check(b.marks.is_empty() and b.tokens==tokens and b.team.size()==2,"discard last, no token cost")
	scene.enter()
	advance(b)
	b.hp-=22
	b.mp-=18
	b.cooldown.call=2
	var snap=[b.hero,b.now,b.hp,b.mp,b.foes.duplicate(true),b.cooldown.duplicate()]
	var attack=b.attributes[3]
	var idx=b.give_item(0)
	var item=b.give_item(2)
	var relic=b.give_item(15)
	scene.pointer(7,Vector2(scene.W-scene.inset-177,68+scene.offset_y),true)
	scene._physics_process(.6)
	check(scene.mode=="gear" and scene.bag_return=="play","touch opens bag")
	scene.action("wear"+str(idx))
	check(b.attributes[3]==attack+b.gear[idx].value,"weapon applies immediately")
	scene.action("wear"+str(item))
	check(b.max_hp==b.stats(b.primary())[0] and b.hp==snap[2],"health item cannot heal")
	scene.action("swap_target")
	scene.action("wear"+str(relic))
	check(b.cost()==15 and b.assist==scene.who,"change assistant relic")
	scene.action("supply")
	var key=InputEventKey.new()
	key.keycode=KEY_B
	key.pressed=true
	scene._input(key)
	check(scene.mode=="play" and scene.bag_return=="","B closes materials")
	check(snap==[b.hero,b.now,b.hp,b.mp,b.foes,b.cooldown],"bag freezes state")
	scene._input(key)
	scene.action("wear"+str(idx))
	scene.action("back")
	check(scene.mode=="play" and b.attributes[3]==attack+b.extra_stat(b.gear[item],3),"B opens bag and unequip, accessory bonuses remain")
	scene.toggle_pause()
	scene.action("bag")
	scene.toggle_pause()
	check(scene.mode=="pause","bag opened from pause returns to pause")
	scene.toggle_pause()
	b.wave=2
	b.spawn(1)
	for f in b.foes:
		b.strike(f,9999,true)
	b.tick(.02,0,false)
	b.scatter([{"type":"pill"}],Vector2(400,b.FLOOR_Y))
	scene.action("leave_loot")
	check(scene.mode=="leave_prompt" and not b.ended,"confirm unclaimed loot")
	scene.action("back")
	check(scene.mode=="play" and not b.ground.is_empty(),"cancel exit keeps drops")
	scene.action("leave_loot")
	scene.action("settle")
	check(b.ended and b.pills==0,"leaving does not award floor loot")

func route_and_loot():
	var b=Battle.new()
	b.begin()
	for i in 250:
		b.tick(.016,-1,true)
	check(b.foes.is_empty() and b.phase==b.Phase.ROAD,"no spawns while moving left")
	advance(b)
	var camera=b.scroll_x
	b.grace=20
	for i in 210:
		b.tick(.016,1,false)
	check(b.wave==0 and b.scroll_x==camera and not b.foes.is_empty(),"cannot bypass live foes")
	b.begin()
	check(b.foes.is_empty() and b.shots.is_empty() and b.traps.is_empty(),"retry clears arena")
	advance(b)
	var origin=Vector2(b.width*.8,b.FLOOR_Y-60)
	var u=b.individual(2)
	u.size=0
	u.bless=-1
	var eq=b.roll_item(1)
	var items=[{"type":"gear","item":eq},{"type":"mark","unit":u},{"type":"stone","move":13},
		{"type":"token","rank":2},{"type":"essence"},{"type":"pill"},{"type":"coin","count":60}]
	var snapshot=b.export_data()
	b.scatter(items,origin)
	b.scatter([{"type":"pill"}],origin)
	b.gather(.5)
	check(b.ground.size()==8 and b.export_data()==snapshot and b.haul.is_empty(),"no remote collection")
	for i in b.ground.size():
		for j in i:
			var a=b.ground[i]
			var c=b.ground[j]
			check(a.row!=c.row or absf(a.x-c.x)>=62,"overlapping drops are separated")
	for item in b.ground.duplicate():
		b.hero.x=item.x-b.scroll_x
		b.gather(.016)
	b.gather(.016)
	check(b.ground.is_empty() and b.gear==[eq] and b.marks.back()==u and b.tokens[2]==2,"individual and item preserved")
	check(b.essence==1 and b.stones[1]==1 and b.pills==2 and b.gain==60 and b.coins==60,"one pickup per drop")
	for f in b.foes:
		b.strike(f,9999,true)
	b.tick(.016,0,false)
	check(b.phase==b.Phase.FIGHT and b.pack==1 and b.wave==0,"reinforcements before travel")
	for f in b.foes:
		b.strike(f,9999,true)
	for i in 150:
		b.tick(.016,0,false)
	check(b.phase==b.Phase.ROAD and b.foes.is_empty() and b.wave==1,"clear waits for forward movement")
	advance(b)
	check(b.wave==1 and b.scroll_x>camera,"next arena")
	b.begin()
	check(b.ground.is_empty() and b.pills==2,"replay keeps inventory, clears field")

func advance(b):
	for i in 900:
		if b.phase==b.Phase.FIGHT:
			return
		b.tick(1.0/60,1,false)
	check(false,"road never reached encounter")

func growth():
	var b=Battle.new()
	b.coins=999
	b.adopt(b.individual(0))
	b.adopt(b.individual(5))
	check(b.use_pill(1)==0 and b.team[1].lv==1,"coins cannot replace pills")
	b.trial=true
	b.blessing=0
	b.begin()
	advance(b)
	b.hp-=18
	var foe=b.foes[0]
	var hp_before=b.max_hp
	b.strike(foe,9999,true)
	b.strike(foe,9999,true)
	check(b.xp_gain==12 and b.ally_xp_gain==12 and b.team[2].xp==0,"one reward per defeat, party only")
	for i in 4:
		var f=b.foes[1].duplicate(true)
		b.strike(f,9999,true)
	check(b.level==2 and b.primary().xp==0 and b.allowed(b.primary()).has(10),"immediate level and unlock")
	var stats=b.stats(b.primary())
	check(b.max_hp>hp_before and b.max_hp-b.hp==18 and b.max_mp==stats[1],"level refresh")
	check(b.max_hp==roundi(stats[0]*.75) and b.attributes[3]==roundi(stats[3]*1.35),"keep trial modifiers")
	b.hurt(9999)
	b.begin()
	check(b.level==2 and b.team[1].lv==2 and b.xp_gain==0,"keep levels after death")
	b.pills=2
	var coins=b.coins
	check(b.use_pill(1)==90 and b.team[1].lv==3 and b.team[1].xp==18 and b.coins==coins,"pill rollover")
	check(b.use_pill(1)==90 and b.evolve(1) and b.team[1].xp==24,"evolution preserves overflow")
	var u=b.team[2]
	check(b.add_xp(u,147)==147 and u.lv==3 and u.xp==15,"multiple levels")
	u.lv=b.MAX_LEVEL-1
	u.xp=b.xp_needed(u)-2
	b.pills=2
	check(b.use_pill(2)==2 and u.lv==b.MAX_LEVEL and u.xp==0,"cap overflow")
	check(b.use_pill(2)==0 and b.use_pill(-1)==0 and b.pills==1,"no wasted pills")
	var data=b.export_data()
	var restored=Battle.new()
	restored.restore(data.duplicate(true))
	check(restored.team==b.team and restored.pills==1,"persist XP and pills")
	data.erase("pills")
	for unit in data.team+data.marks:
		unit.erase("xp")
	restored.restore(data)
	check(restored.level==2 and restored.team[1].xp==0 and restored.marks[0].xp==0 and restored.pills==0,"old save migration")
	var idx=b.give_item(0)
	b.gear[idx].value=b.span(0)[1]-1
	b.equip(0,idx)
	check(b.temper(0,0) and not b.temper(0,0) and b.coins==coins-30,"bounded tempering")

func combat():
	var b=Battle.new()
	b.begin()
	advance(b)
	var f=b.foes[0]
	f.x=b.hero.x+92
	f.hp=10000
	f.state="warn"
	b.step=2
	b.attack_window=.5
	b.act("claw",0)
	check(f.lift>0 and f.state=="rest" and b.hit_pause>0,"launcher interrupts warning")
	b.act("leap",0)
	for i in 20:
		b.tick(1.0/60,0,false)
	var hp=f.hp
	b.act("claw",0)
	var base=roundi((b.attributes[3]+1-f.stats[4]*.33)*b.factor("火","木"))
	check(f.lift>80 and hp-f.hp>base,"air pursuit")
	for i in 76:
		b.tick(1.0/60,0,false)
	check(f.lift==0 and f.y==b.FLOOR_Y,"landing")
	b.wave=2
	b.spawn(1)
	f=b.foes[0]
	f.x=b.hero.x+80
	b.step=2
	b.attack_window=.5
	b.act("claw",0)
	check(f.lift==0,"boss resists launch")
	b.energy=100
	b.act("call",0)
	check(b.frenzy>0 and b.energy==0 and b.partner<0,"solo burst")
	b.cooldown.claw=0
	b.act("claw",0)
	check(b.cooldown.claw<b.REUSE.claw and b.energy==0,"burst attack cadence")
	for i in 330:
		b.tick(1.0/60,0,false)
	check(b.frenzy==0,"burst expires")

func ranged_attacks():
	for k in Battle.KINDS.size():
		var b=Battle.new()
		b.rng.seed=39
		b.team[0]=b.individual(k)
		b.begin()
		advance(b)
		var near=b.foes[0]
		var far=b.foes[2]
		b.foes.remove_at(1)
		for f in b.foes:
			f.hp=1000
			f.x=b.hero.x+(480 if f==near else 560)
			f.state="rest"
			f.timer=5
		b.mp=0
		b.act("claw",0)
		if k not in b.RANGED_BASIC:
			check(b.shots.is_empty() and near.hp==1000,"melee stays close "+b.NAMES[k])
			continue
		check(b.shots.size()==1 and near.hp==1000 and b.mp==0,"ranged projectile "+b.NAMES[k])
		for i in 26:
			b.tick(1.0/60,0,false)
		check(near.hp<1000 and far.hp==1000 and b.shots.is_empty() and b.energy>0 and b.mp>=4,"single impact "+b.NAMES[k])
		b.step=2
		b.attack_window=.5
		b.act("claw",0)
		for i in 22:
			b.tick(1.0/60,0,false)
		check(near.lift>0 and (far.hp<1000 if k==32 else far.hp==1000),"ranged launcher "+b.NAMES[k])
		b.begin()
		advance(b)
		b.foes.resize(1)
		near=b.foes[0]
		near.x=b.hero.x-38
		var health=near.hp
		b.act("claw",1)
		b.tick(1.0/60,0,false)
		check(near.hp==health and b.shots.size()==1 and b.shots[0].v==Vector2(1060,0),"ignore foe behind "+b.NAMES[k])
		b.cooldown.claw=0
		b.act("claw",-.4)
		b.tick(1.0/60,0,false)
		check(near.hp<health and b.shots.size()==1,"turn to hit close foe "+b.NAMES[k])

func projectile_direction():
	var b=Battle.new()
	b.team[0]=b.individual(1)
	b.begin()
	advance(b)
	var bat=b.foes[1]
	b.foes.assign([bat])
	bat.x=b.hero.x+320
	bat.timer=4
	var health=bat.hp
	b.act("claw",0)
	var shot=b.shots[0]
	check(shot.v==Vector2(1060,0),"ground attacks do not tilt toward flying enemies")
	for i in 23:
		b.tick(1.0/60,-1,false)
	check(shot.v==Vector2(1060,0) and bat.hp==health,"changing direction does not steer a shot")
	b.act("claw",0)
	check(b.shots.back().v==Vector2(-1060,0),"stationary attack keeps last direction")
	b.act("flare",0)
	check(b.shots.back().v==Vector2(-915,0) and bat.hp==health,"no lightning damage on a missed cast")
	b.cooldown.flare=0
	b.primary().move=6
	b.act("flare",.3)
	for i in 3:
		check(b.shots[-3+i].v.is_equal_approx(Vector2(915,0).rotated((i-1)*.29)),"fan follows movement")
	b.shots.clear()
	bat.state="warn"
	bat.timer=0
	b.update_foe(bat,1.0/60)
	var enemy=b.shots[0]
	var velocity=enemy.v
	var origin=enemy.p
	check(velocity.normalized().is_equal_approx(origin.direction_to(b.hero-Vector2(0,55))),"enemy aims once on release")
	b.act("leap",0)
	for i in 12:
		b.tick(1.0/60,1,false)
	check(enemy.v==velocity and enemy.p.distance_to(origin+velocity*.2)<.01,"enemy projectile keeps original course")

	# A directional chain skill needs a real hit before its secondary effect.
	b.begin()
	advance(b)
	b.primary().move=1
	b.foes[0].x=b.hero.x+360
	b.foes[1].x=b.hero.x+650
	var secondary=b.foes[1]
	health=secondary.hp
	b.act("flare",1)
	check(secondary.hp==health,"casting does not hit instantly")
	for i in 18:
		b.tick(1.0/60,0,false)
	check(secondary.hp<health,"first projectile impact triggers chain")

func progression_and_luck():
	var b=Battle.new()
	check(b.MAX_LEVEL==99,"level cap")
	b.add_xp(b.primary(),1000000)
	check(b.level==99 and b.primary().xp==0,"overflow at 99")
	for i in b.CHAPTERS.size():
		b.stage=i
		check(b.RECOMMENDED[i]==Vector2i(i*5+1,i*5+5),"five-level bands")
		b.begin()
		for wave in 3:
			b.wave=wave
			b.spawn()
			for f in b.foes:
				check(f.unit.lv>=i*5+1 and f.unit.lv<=i*5+5,"enemy level within chapter")
		check(not b.completed(i),"trial locked")
		var expected=b.export_data()
		expected.unlocked=mini(i+1,b.CHAPTERS.size()-1)
		expected.cleared=i==b.CHAPTERS.size()-1
		expected.wins=i+1
		b.complete()
		check(b.completed(i) and b.export_data()==expected and b.haul.is_empty(),"first clear grants no items")
	check(not b.export_data().has("stars") and not b.export_data().has("claims"),"no star data")
	check(not b.marks[0].has("luck"),"no luck before contract")
	b.primary().luck=20
	check(is_equal_approx(b.drop_rate(.05),.10),"solo luck")
	b.contract(0,4)
	var luck=b.team[1].luck
	check(luck>=0 and luck<=20,"luck assigned at contract")
	b.team[1].lv=4
	check(b.evolve(1) and b.team[1].luck==luck,"evolution retains luck")
	b.team[1].luck=0
	check(is_equal_approx(b.drop_rate(.05),.075),"average luck")
	b.team[1].luck=19
	check(is_equal_approx(b.drop_rate(.05),.09875),"fractional mean")
	b.team[1].luck=20
	check(is_equal_approx(b.drop_rate(.05),.10) and b.drop_rate(.60)==1.0,"double rate capped at 100%")
	b.adopt(b.individual(6))
	b.team[2].luck=0
	b.rng.seed=77
	var counts={}
	b.primary().size=0
	b.primary().bless=-1
	for i in 30000:
		for drop in b.drops(b.primary(),false):
			counts[drop.type]=counts.get(drop.type,0)+1
	var rates={"mark":.048,"token":.10,"stone":.072,"gear":.036,"fusion":.012,"ore":.132}
	for key in rates:
		check(absf(counts[key]/30000.0-rates[key])<.006,"max luck "+key)
	b.assist=2
	check(is_equal_approx(b.drop_rate(.05),.075),"new partner updates chance")

func lottery():
	var b=Battle.new()
	b.rng.seed=7
	b.coins=10*b.DRAW_COST-1
	var before=b.export_data()
	check(b.draw_prizes(10).is_empty() and b.draw_prizes(-1).is_empty() and b.export_data()==before,"reject invalid purchase")
	b.unlocked=3
	b.coins=1001*b.DRAW_COST
	var loot=b.draw_prizes(1)
	check(loot.size()==1 and b.coins==1000*b.DRAW_COST+loot[0].get("count",0),"single draw")
	for i in 100:
		loot.append_array(b.draw_prizes(10))
	var refunds=loot.filter(func(d): return d.type=="coin")
	check(refunds.size()>0 and refunds.all(func(d): return d.count>0 and d.count<b.DRAW_COST),"loss prize")
	check(loot.size()==1001 and b.coins==refunds.size()*20 and b.haul.is_empty(),"ten draws and exact cost")
	var total=b.pills+b.gear.size()+refunds.size()+b.fusion_stones
	total+=b.ore
	check(b.ore>0 and b.fusion_stones>0 and b.plans==before.plans,"ore and fusion stones, no plans in lottery")
	for count in b.stones:
		total+=count
	for rank in [2,3,4]:
		total+=b.tokens[rank]-before.tokens[rank]
		check(b.tokens[rank]>before.tokens[rank],"token prize")
	for item in b.gear:
		check(item.id in [12,13,14] and item.owner==-1,"equipment follows unlocked chapter")
	check(total==loot.size() and b.pills>0 and not b.gear.is_empty(),"all prizes credited exactly once")
	var restored=Battle.new()
	restored.restore(b.export_data())
	check(restored.export_data()==b.export_data(),"persist lottery rewards")

func systems():
	var b=Battle.new()
	b.primary().luck=0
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
		for item in b.drops(u,false):
			if item.type=="mark":
				mark+=1
	print("100k trials  giant/tiny/hidden/holy/mark ",[huge,small,hidden,holy,mark])
	check(abs(huge-1000)<140 and abs(small-1000)<140 and abs(hidden-5000)<400 and abs(holy-100)<46 and abs(mark-4448)<370,"probabilities")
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
	b.pills=4
	for i in 3:
		b.use_pill(2)
	b.essence=1
	check(b.evolve(2) and b.team[2].kind==8 and b.evolve(3) and b.essence==0,"evolutions")
	check(not b.set_move(0,2) and not b.set_move(0,10),"signature and level")
	b.use_pill(0)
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
			b.spawn()
			check(b.grace==2,"mirror shield")
		if i==3:
			check(b.cost()==15,"water cost")
		if i==1:
			b.act("dash",1)
			check(b.cooldown.dash<1.1,"shoes")
	var cfg=ConfigFile.new()
	cfg.set_value("game","journey",b.export_data())
	var fresh=ConfigFile.new()
	check(fresh.parse(cfg.encode_to_text())==OK,"save parse")
	var c=Battle.new()
	c.restore(fresh.get_value("game","journey"))
	# Text saves round fractional scales for randomly generated giant/tiny units.
	var expected=b.team.duplicate(true)
	for i in expected.size():
		check(absf(c.team[i].scale-expected[i].scale)<.000001,"saved scale")
		expected[i].scale=c.team[i].scale
	check(c.team==expected and c.gear==b.gear and c.tokens==b.tokens,"save round trip")
	c=Battle.new()
	c.restore({"coins":83,"level":4,"collected":7,"partner":2,"stage":2,"unlocked":2,"cleared":true})
	check(c.coins==83 and c.level==4 and c.partner==2 and c.unlocked==3 and c.seen.size()==4,"upgrade save")
	for k in Battle.KINDS.size():
		var test=Battle.new()
		test.team[0]=test.individual(k)
		test.begin()
		test.act("flare",0)
		check(test.shots.size()>0,"playable species")


func tower_and_sales(scene):
	var b=Battle.new()
	scene.activate(b,0,true)
	b.rng.seed=108
	b.stage=5
	b.unlocked=5
	b.trial=true
	b.blessing=2
	b.adopt(b.individual(12))
	scene.go("world")
	scene.chart.reset()
	var tower=scene.chart.screen_point(scene.chart.PLACES.tower)
	map_touch(scene,0,tower,true)
	map_touch(scene,0,tower,false)
	check(scene.mode=="tower","tower selected from chart")
	scene.action("start")
	check(b.tower and not b.trial and b.blessing==-1,"tower independent of trial")
	var before=b.export_data()
	var expected_marks=b.marks.duplicate(true)
	for floor_index in 125:
		check(b.phase==b.Phase.FIGHT and b.wave==floor_index and not b.foes.is_empty(),"continuous floors")
		for foe in b.foes:
			check(foe.unit.lv==mini(99,floor_index+1) and not foe.boss,"level scaling")
			if b.form(foe.unit)!="":
				expected_marks.append(foe.unit)
			b.strike(foe,999999,true)
		b.tick(.016,0,false)
		check(b.ground.is_empty() and b.haul.is_empty() and b.traps.is_empty(),"no tower loot or traps")
		check(b.gain==0 and b.xp_gain>0 and b.ally_xp_gain==b.xp_gain,"XP only")
	var after=b.export_data()
	for unit in after.team.size():
		after.team[unit].xp=before.team[unit].xp
		after.team[unit].lv=before.team[unit].lv
	before.marks=expected_marks
	check(after==before and b.wave==125 and not b.ended,"tower grants only special marks and XP")
	b.grace=0
	b.hurt(99999)
	check(scene.mode=="loss","tower defeat")
	var level_before=b.level
	scene.action("retry")
	check(b.tower and b.wave==0 and b.level==level_before and b.xp_gain==0,"restart keeps levels")
	scene.toggle_pause()
	scene.action("world")
	scene.action("isle5")
	scene.action("start")
	check(not b.tower and b.phase==b.Phase.ROAD,"normal battle after tower")
	scene.action("bag")
	for j in 5:
		b.give_item(0)
	var worn=b.give_item(4)
	b.equip(1,worn)
	var stats_before=b.stats(b.team[1])
	check(b.sell(-1)==0 and b.sell(99)==0 and b.sell(worn)==0,"reject invalid and equipped sales")
	scene.action("next")
	var idx=scene.matching().back()
	var price=b.sale_price(idx)
	scene.action("sell"+str(idx))
	scene.action("back")
	check(b.coins==0 and scene.mode=="gear" and scene.page==1,"cancel field sale")
	scene.action("sell"+str(idx))
	scene.action("sell_yes")
	scene.action("sell_yes")
	check(price>0 and b.coins==price and b.sell(idx)==0 and not b.equip(0,idx),"sell once only")
	check(scene.page==0 and scene.matching().size()==4 and b.stats(b.team[1])==stats_before,"last page and worn indices")
	scene.action("back")
	check(scene.mode=="play","resume field after selling")
	b.give_item(1)
	b.give_item(2)
	var mats=b.materials(0)
	var relic=b.forge(0)
	check(b.sell(mats[0])==0 and b.sell(relic)>=30 and b.catalog.has(3),"used materials protected and relic catalog retained")

func new_species(scene):
	var b=Battle.new()
	scene.activate(b,0,true)
	scene.go("world")
	scene.action("dex")
	scene.action("next")
	check(scene.page==1 and scene.kind==10,"new bestiary page")
	for k in range(10,b.KINDS.size()):
		var found=false
		for island in b.WAVES:
			for group in island:
				found=found or k in group
		check(found,"wild habitat "+b.NAMES[k])
		b.marks.append(b.individual(k))
		b.tokens[4]=1
		check(b.contract(b.marks.size()-1,4)==1 and b.seen.has(k),"contract "+b.NAMES[k])
		var u=b.team.back()
		var i=b.team.size()-1
		check(u.move==b.signature(k) and b.MOVES[u.move][1]==b.ELEMENT[k] and scene.textures.has("move"+str(u.move)),"signature data")
		check(not b.set_move(0,u.move) and not b.set_move(i,10),"exclusive moves and levels")
		u.lv=5
		b.stones[b.STONE[k]-12]=1
		check(b.set_move(i,b.STONE[k]) and b.set_move(i,10) and b.set_move(i,b.signature(k)),"stone, level and signature swap")
		b.assist=i
		b.begin(true)
		b.act("call",0)
		check(b.cooldown["call"]>0,"new ally casts")
	var loaded=Battle.new()
	loaded.restore(b.export_data())
	check(loaded.team==b.team and loaded.seen==b.seen,"new contracts survive loading")


func attack_animations(scene):
	var b=Battle.new()
	scene.activate(b,0,true)
	for k in b.KINDS.size():
		b.team[0]=b.individual(k)
		b.begin()
		for step in range(1,4):
			var first=12+4*(step-1)
			var frames=[]
			b.act("claw",-1)
			for j in 16:
				if b.swing>0:
					var frame=scene.player_frame(scene.hero_pose())
					if not frames.has(frame):
						frames.append(frame)
				b.tick(1.0/60,0,false)
			check(frames==range(first,first+4),"combo frames "+b.NAMES[k]+str(step))
			var foe={"kind":k,"turn":step,"boss":false,"ranged":k in b.RANGED_BASIC,"state":"warn","release":.30}
			check(scene.enemy_attack_frame(foe)==(5 if k==3 else first),"wind-up")
			foe.state="rest"
			check(scene.enemy_attack_frame(foe)==(6 if k==3 else first+1),"contact")
			if k in b.RANGED_BASIC:
				var right=b.basic_tip(k,step,Vector2.ZERO,1,166)
				var left=b.basic_tip(k,step,Vector2.ZERO,-1,166)
				check(right.x>0 and right.y<0 and left==right*Vector2(-1,1),"mirrored shot origin")
			else:
				check(scene.TRAILS[b.KINDS[k]].size()==3,"melee trail assignment")
		for j in 42:
			b.tick(1.0/60,0,false)
		b.act("claw",0)
		check(b.step==1 and scene.player_frame(scene.hero_pose())==12,"combo reset")
		var facing=b.swing_face
		b.tick(.05,-facing,false)
		check(b.swing_face==facing,"swing keeps aim")
		b.act("flare",1)
		check(scene.hero_pose()==17,"special interrupts normal animation")
	var slam={"kind":2,"boss":true,"ranged":false,"state":"warn","turn":2}
	check(scene.enemy_attack_frame(slam)==16,"slam lifts both fists")
	slam.ranged=true
	check(scene.enemy_attack_frame(slam)==5,"boss spell wind-up")
