extends SceneTree
var game
func _initialize():
	run.call_deferred()

func shot(screen,name=""):
	game.go(screen)
	game.until=0
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+(name if name else screen)+".png")

func run():
	game=load("res://main.tscn").instantiate()
	game.readonly=true
	root.add_child(game)
	game.quiet=true
	game.set_physics_process(false)
	var b=game.b
	await shot("world")
	await shot("tower")
	b.begin(true)
	await shot("play","tower_fight")
	await shot("loss","tower_result")
	b.begin()
	b.unlocked=3
	game.chart.zoom_at(game.chart.screen_point(game.chart.PLACES.moon),1.6)
	game.chart.center=Vector2(665,440)
	await shot("world","world_zoom")
	game.chart.reset()
	b.unlocked=0
	await shot("stage")
	b.stage=5
	await shot("stage","summit")
	b.stage=0
	game.action("seal")
	await shot("seal")
	game.action("discard")
	await shot("discard")
	game.action("back")
	game.action("contract")
	await shot("team")
	await shot("boon")
	await shot("moves")
	await shot("dex")
	await shot("help")
	var before=b.export_data()
	b.coins=550
	game.action("lottery")
	await shot("lottery")
	game.action("draw_one")
	game.clock+=.55
	await shot("lottery","capsule")
	game.clock+=1
	await shot("lottery","draw_one")
	game.action("draw_ten")
	game.clock+=1.45
	await shot("lottery","revealing")
	game.clock+=1
	await shot("lottery","draw_ten")
	b.give_item(0)
	game.slot=0
	await shot("gear","sale_bag")
	game.action("sell"+str(b.gear.size()-1))
	await shot("sell","sale_confirm")
	b.restore(before)
	b.rng.seed=143
	b.team[0].luck=10
	b.begin()
	await shot("play","road")
	b.spawn()
	await shot("play","start")
	b.act("flare",0)
	for i in 14:
		b.tick(1.0/60,1,true)
	await shot("play","action")
	await shot("pause")
	b.begin()
	b.spawn()
	b.hero.x=b.foes[0].x-106
	for i in 39:
		b.tick(1.0/60,0,true)
	b.act("leap",0)
	for i in 14:
		b.tick(1.0/60,0,true)
	await shot("play","pursuit")
	for wave in 6:
		if wave>0 and wave%2==0:
			b.spawn()
		for f in b.foes:
			b.strike(f,9999,true)
		for i in 32:
			b.tick(1.0/60,0,false)
		if wave==5:
			await shot("play","loot")
		for item in b.ground.duplicate():
			b.hero=Vector2(item.x-b.scroll_x,b.FLOOR_Y)
			b.gather(.5)
	b.finish_looting()
	await shot("win")
	game.who=1
	# Provide sample supplies even when the new loot roll misses.
	b.pills=maxi(1,b.pills)
	for i in 3:
		if b.materials(0)[i]<0:
			b.give_item(i)
	await shot("team","pills")
	game.action("pill")
	await shot("team","fed")
	b.equip(1,b.materials(0)[0])
	await shot("gear")
	await shot("supply")
	await shot("index")
	await shot("forge")
	b.adopt(b.individual(6))
	b.leader=2
	b.stage=2
	b.begin()
	b.ready=false
	b.spawn()
	b.energy=100
	b.act("call",0)
	for i in 14:
		b.tick(1.0/60,1,true)
	await shot("play","frenzy")
	b.stage=4
	b.begin()
	b.wave=2
	b.spawn(1)
	b.ready=false
	await shot("play","snowfield")
	b.give_item(0)
	b.give_item(4)
	game.action("bag")
	game.action("wear"+str(b.gear.size()-1))
	await shot("gear","fieldbag")
	game.action("supply")
	await shot("supply","fielditems")
	game.bag_return=""
	b.team[0]=b.individual(6)
	b.team[0].scale=1
	b.stage=0
	game.enter()
	b.spawn()
	b.hero.x=game.W*.20
	b.act("claw",0)
	for i in 9:
		b.tick(1.0/60,0,false)
	await shot("play","ranged")
	game.queue_free()
	await process_frame
	quit()
