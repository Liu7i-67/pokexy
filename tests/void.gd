extends SceneTree
## Tests use disposable slots and never touch player data.
var game
var failed=false

func _initialize():
	run.call_deferred()

func check(ok,description):
	if not ok:
		failed=true
		push_error(description)

func capture(file):
	if DisplayServer.get_name()=="headless":
		return
	game.until=0
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/void_"+file+".png")

func reload_slot():
	var entry=game.saves.read_slot(1)
	check(entry.has("data"),"serialized save is valid")
	game.start_journey(1,false)
	return game.b

func clear_wave(b):
	for f in b.foes:
		b.strike(f,999999,false)
	b.hit_pause=0
	b.tick(.016,0,false)
	check(game.mode=="choices" and b.phase==b.Phase.CHOICE,"one draft per wave")
	check(not b.withdraw(),"no exit before draft")
	if b.rift.has("prize"):
		check((b.wave+1)%5==0 and b.rift.prize.value>b.span(b.rift.prize.id)[1],"guardian gear")
		check(b.rift.prize.affixes.size()==3,"three affixes")
	else:
		check(not b.take_reward(2),"missing gear cannot be selected")
	var dust=b.stardust
	b.tick(2,0,true)
	game.toggle_pause()
	check(b.stardust==dust and game.mode=="choices","draft freezes battle")

func run():
	var temp=DirAccess.create_temp("lingshou-void")
	game=load("res://main.tscn").instantiate()
	game.saves.directory=temp.get_current_dir()
	root.add_child(game)
	game.set_physics_process(false)
	game.start_journey(1,true)
	game.quiet=true
	var b=game.b
	b.rng.seed=846
	check(not b.release_unit(0) and not b.swap_roles(),"last spirit protected")
	b.primary().lv=29
	game.action("void")
	game.action("risk")
	check(game.mode=="void" and not b.begin(false,true),"level 29 locked")
	b.primary().lv=30
	b.adopt(b.individual(9))
	b.adopt(b.individual(4))
	b.adopt(b.individual(7))
	b.team[1].lv=18
	for i in 4:
		b.equip(i,b.give_item(i*4))
	game.action("team")
	await capture("team")
	game.action("unit2")
	game.action("release")
	await capture("release")
	game.toggle_pause()
	check(b.team.size()==4,"cancel release")
	game.action("release")
	game.action("release_yes")
	check(b.gear[2].owner==-1 and b.gear[3].owner==2 and b.team[2].worn[0]==3,"release fixes gear indices")
	game.action("world")
	await capture("map")
	game.action("void")
	await capture("entry")
	game.action("risk")
	await capture("warning")
	game.action("challenge")
	check(b.in_void() and b.foes.size()==3 and game.mode=="play","level 30 entry")
	b.hp=297
	b.mp=46
	b.act("flare",0)
	var cd=b.cooldown.flare
	b.foes[0].hp=roundi(b.foes[0].max*.4)
	game.pointer(0,game.swap_button().get_center()+Vector2(0,game.offset_y),true)
	check(b.leader==1 and b.level==18 and b.cooldown.flare==cd,"touch swap preserves cooldown")
	check(b.foes.all(func(f): return f.unit.lv==18),"rescale to new leader")
	check(absf(float(b.foes[0].hp)/b.foes[0].max-.4)<.01,"enemy health preserved")
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_Q
	game._input(key)
	check(b.leader==0 and b.assist==1 and b.hp==297 and is_equal_approx(b.mp,21),"keyboard swap back")
	for i in 100:
		b.swap_roles()
	check(b.hp==297 and is_equal_approx(b.mp,21),"no healing by rapid swaps")
	b.effects.clear()
	await capture("fight")
	game.toggle_pause()
	game.action("world")
	game.action("retry")
	check(game.mode=="pause" and b.hp==297,"pause cannot bypass gate")
	b=reload_slot()
	check(game.mode=="pause" and b.hp==297 and b.shots.size()>0,"combat resume")
	game.toggle_pause()
	for depth in range(1,11):
		check(b.foes.all(func(f):return f.unit.lv==30),"level sync at wave "+str(depth))
		check(b.foes[0].boss==(depth%5==0),"guardian schedule")
		if depth%5==0:
			# Deterministic successful gear rolls for the exit and persistence path.
			b.rng.seed=2
		clear_wave(b)
		if depth==1:
			var draft=b.rift.duplicate(true)
			await capture("two_cards")
			b=reload_slot()
			check(game.mode=="choices" and b.stardust==2 and b.rift==draft,"reload keeps draft")
			var card=b.rift.choices[0]
			game.action("choose0")
			check(b.rift.cards[card]==1 and not b.take_reward(0),"exactly one choice")
		elif depth%5==0:
			await capture("draft")
			if not b.rift.has("prize"):
				check(false,"expected successful gear roll")
				quit(1)
				return
			check(b.rift.prize.has("rare"),"guaranteed rare")
			game.action("choose2")
			check(game.mode=="gate","gate after draft")
			b=reload_slot()
			check(game.mode=="gate" and b.wave==depth,"gate survives reload")
			await capture("gate")
			if depth==5:
				game.action("deeper")
			else:
				game.action("withdraw")
		else:
			game.action("choose1")
	check(game.mode=="void_result" and b.wave==10 and b.team.size()==3,"safe exit")
	await capture("safe")
	b=reload_slot()
	check(game.mode=="world" and b.void_best==10 and b.stardust==36,"persistent rewards")
	check(b.gear.size()==6 and b.gear[-1].has("rare"),"permanent gear")
	check(b.materials(5)==[-1,-1,-1],"void gear not consumed in forge")
	game.action("gear")
	game.inspect_item(5)
	await capture("gear")
	game.action("wear5")
	var before=b.stats(b.team[2])
	var enemy=b.stats(b.team[2],false)
	game.action("world")
	game.action("void")
	game.action("stars")
	for i in 5:
		game.action("upgrade"+str(i))
	await capture("stars")
	check(b.stardust==11 and b.stats(b.team[2],false)==enemy,"star costs and enemy isolation")
	for i in 5:
		check(b.stats(b.team[2])[i]==before[i]+b.STAR_STEP[i],"passive stat "+str(i))
	game.action("back")
	game.action("risk")
	game.action("challenge")
	b.swap_roles()
	b.grace=0
	b.hurt(1000000)
	await capture("loss")
	check(game.mode=="void_result","permadeath summary")
	b=reload_slot()
	check(b.team.size()==1 and b.primary().kind==7 and b.gear[3].owner==0,"only deployed spirits lost")
	check(b.assist==-1 and b.gear[5].owner==-1 and b.stardust==11 and b.star_ranks==[1,1,1,1,1],"gear and passives kept")
	b.primary().lv=30
	game.action("void")
	game.action("risk")
	game.action("challenge")
	b.grace=0
	b.hurt(1000000)
	b=reload_slot()
	check(b.team.size()==1 and b.level==1 and b.primary().kind==3,"empty team rescue")
	b.adopt(b.individual(6))
	b.team[1].lv=16
	b.begin(true)
	b.act("swap",0)
	check(b.leader==1 and b.assist==0,"tower swap")
	b.clear_arena()
	check(b.foes[0].unit.lv==2,"tower progression fixed to entry level")
	b.grace=0
	b.hurt(1000000)
	check(b.team.size()==2,"normal loss protected")
	b.begin()
	b.act("swap",0)
	check(b.leader==0,"road swap")
	check(b.release_unit(0) and b.primary().kind==6 and b.assist==-1,"release active leader")
	game.queue_free()
	await process_frame
	print("VOID FAIL" if failed else "VOID PASS")
	quit(int(failed))
