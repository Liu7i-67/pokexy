extends SceneTree
# Display all species without modifying the user's save.
var game
var failed=false
func _initialize():
	run.call_deferred()

func verify(condition,what):
	if not condition:
		failed=true
		push_error(what)

func screenshot(file):
	game.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/"+file+".png")

func check_cache():
	verify(game.motion_cache.size()<=game.MOTION_CACHE_SIZE,"bounded motion cache")

func run():
	game=load("res://main.tscn").instantiate()
	game.readonly=true
	root.add_child(game)
	game.quiet=true
	game.set_physics_process(false)
	var b=game.b
	b.rng.seed=9
	for i in b.KINDS.size():
		if i!=3:
			b.adopt(b.individual(i))
			verify(game.textures[game.portrait(i)].get_size()==Vector2(256,256),"portrait size")
			verify(game.motion_sheet(i).get_size()==Vector2(1440,1800),"atlas size")
	check_cache()
	game.action("dex")
	for k in b.KINDS.size():
		game.action("kind"+str(k))
		var snapshot=b.export_data()
		await screenshot("guide_"+b.KINDS[k])
		verify(game.buttons.has("show") and game.kind==k,"skill demo")
		game.pointer(0,game.pos(669,459)+Vector2(0,game.offset_y),true)
		verify(game.preview_until>game.clock,"preview hit area")
		game.clock+=.57
		await screenshot("pose_"+b.KINDS[k])
		game.clock+=1.3
		game.pointer(0,game.pos(669,509)+Vector2(0,game.offset_y),true)
		verify(game.preview_combo and game.preview_until>game.clock,"combo hit area")
		game.clock+=game.DEMO_BEAT*2.56
		await screenshot("combo_"+b.KINDS[k])
		verify(game.b.export_data()==snapshot,"preview leaves progress untouched")
		game.action("back")
		game.go("team")
		var i=0
		for u in b.team:
			if u.kind==k:
				break
			i+=1
		game.action("unit"+str(i))
		game.action("lead")
		b.stage=k%3
		game.enter()
		b.spawn()
		b.ready=false
		b.hero.x=game.W*.29
		game.until=0
		b.foes[0].flying=k in b.FLYING
		b.foes[0].ranged=k in b.RANGED_BASIC or k in [3,7]
		b.foes[0].y=b.FLOOR_Y-(146 if b.foes[0].flying else 0)
		b.foes[0].kind=k
		b.foes[0].dir=-1.0
		b.foes[0].turn=1
		b.foes[0].state="warn"
		b.foes[0].x=game.W*.62
		b.foes[0].unit=b.individual(k)
		b.foes[0].boss=true
		b.foes.resize(1)
		await screenshot("versus_"+b.KINDS[k])
		b.act("flare",0)
		b.tick(.045,0,false)
		verify(not b.shots.is_empty(),"spell shot")
		await screenshot("cast_"+b.KINDS[k])
		b.begin()
		b.hero.x=game.W*.42
		game.until=0
		for step in 3:
			b.act("claw",1)
			for j in 16:
				b.tick(1.0/60,0,false)
				if j==5:
					await screenshot("hit%d_"%(step+1)+b.KINDS[k])
		game.go("dex")
	check_cache()
	game.action("kind0")
	await screenshot("journal")
	game.queue_free()
	await process_frame
	print("MENAGERIE FAILED" if failed else "MENAGERIE PASS")
	quit(1 if failed else 0)
