extends SceneTree
## Cover save migration, both chart pages, six hazard sets and all new atlases.
const Battle=preload("res://src/battle.gd")
var failed=false
var game

func _initialize():
	run.call_deferred()

func check(ok,reason):
	if not ok:
		failed=true
		push_error(reason)

func capture(file):
	game.until=0
	game.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/020-"+file+".png")

func run():
	game=load("res://main.tscn").instantiate()
	var temp=DirAccess.create_temp("outer_sea")
	game.saves.directory=temp.get_current_dir()
	root.add_child(game)
	game.set_physics_process(false)
	await capture("home")
	var old=Battle.new()
	old.stage=5
	old.unlocked=5
	old.cleared=true
	old.primary().lv=31
	old.coins=888
	old.equip(0,old.give_item(20))
	var data=old.export_data()
	data.ascent_times={"0":31.4}
	var migrated=Battle.new()
	check(game.saves.readable(data) and migrated.restore(data),"read completed six-island save")
	check(migrated.unlocked==6 and migrated.completed(5) and not migrated.cleared,"open first new island only")
	check(migrated.gear==old.gear and migrated.coins==888 and not migrated.export_data().has("ascent_times"),"keep loot and retire records")
	data.cleared=false
	var unfinished=Battle.new()
	unfinished.restore(data)
	check(unfinished.unlocked==5 and not unfinished.completed(5),"keep final inner trial locked")
	game.start_journey(1,true)
	game.quiet=true
	var b=game.b
	await capture("inner")
	game.action("coast")
	game.action("isle6")
	check(game.mode=="world" and b.stage==0 and game.outer,"locked coast")
	b.unlocked=11
	b.stage=6
	b.primary().lv=60
	b.rng.seed=8831
	for k in range(30,40):
		b.adopt(b.individual(k))
		b.team.back().lv=60
	b.assist=1
	await capture("outer")
	check(game.visible_islands()==[6,7,8,9,10,11,12,13],"outer chart")
	for stage in range(6,12):
		game.go("world")
		await capture("chart")
		var point=game.chart.screen_point(game.chart.PLACES[b.SCENES[stage]])
		for down in [true,false]:
			var touch=InputEventScreenTouch.new()
			touch.position=point+Vector2(0,game.offset_y)
			touch.pressed=down
			game._input(touch)
		check(game.mode=="stage" and b.stage==stage,"touch island "+str(stage))
		await capture("stage"+str(stage))
		game.action("start")
		b.wave=2
		b.spawn(1)
		b.hero.x=b.width*.5
		b.forecast()
		check(b.traps.size()==b.PATTERNS[stage-6].size() and b.foes[0].boss,"forecast and boss")
		check(b.gear_region(stage) in range(6),"set ID")
		b.hero.x=345
		b.traps.clear()
		b.foes[0].x=935
		await capture("boss"+str(stage))
		b.trial=true
		b.begin()
		b.wave=2
		b.spawn()
		check(b.foes[0].boss and b.foes[0].unit.lv==5*(stage+1),"trial level")
		b.trial=false
	game.go("dex")
	for i in 3:
		game.action("next")
	check(game.page==3 and game.kind==30,"bestiary fourth page")
	for k in range(30,40):
		game.action("kind"+str(k))
		check(game.kind==k,"choose spirit")
		await capture(b.KINDS[k])
		game.action("show")
		game.clock+=.56
		await capture("spell"+str(k))
		game.action("combo")
		game.clock+=game.DEMO_BEAT*2.4
		await capture("combo"+str(k))
		game.preview_until=-1
		var u=b.team[k-29]
		check(game.motion_sheet(k).get_size()==Vector2(1440,1800),"atlas size")
		check(b.signature(k)==u.move and game.textures.has("move"+str(u.move)),"signature icon")
		b.leader=k-29
		b.assist=0
		b.begin()
		b.spawn()
		b.act("flare",1)
		b.swap_roles()
		for i in 45:
			b.tick(1.0/60,0,false)
		check(b.chain>0,"projectile survives swap "+b.NAMES[k])
	b.complete()
	check(game.saves.write_slot(1,b,true),"save late stage")
	game.start_journey(1,false)
	check(game.outer and game.b.stage==11 and game.b.cleared and game.b.team.size()==11,"load late stage")
	game.queue_free()
	await process_frame
	print("OUTER SEA FAILED" if failed else "OUTER SEA PASS")
	quit(int(failed))
