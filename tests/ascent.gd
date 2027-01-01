extends SceneTree
const Battle=preload("res://src/battle.gd")
var failed=false
var g

func _initialize():
	run.call_deferred()

func check(ok,reason):
	if not ok:
		push_error(reason)
		failed=true

func shot(key):
	g.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/019-"+key+".png")

func tap(key):
	check(g.buttons.has(key),"button "+key)
	if g.buttons.has(key):
		g.pointer(0,g.buttons[key].get_center()+Vector2(0,g.offset_y),true)

func jump(b,n):
	var a=b.ascent
	b.act("leap",0)
	for frame in 80:
		if frame==19:
			b.act("leap",0)
		var dx=a.point(b,n,b.now).x-b.hero.x
		b.tick(1.0/60,clampf(dx/10.0,-1,1),false)
		if not b.climbing() or (a.standing==n and absf(dx)<24):
			return true
	return false

func routes():
	for w in [1440,1920]:
		for i in 3:
			for secret in [false,true]:
				var b=Battle.new()
				b.width=w
				b.rng.seed=130+i
				b.stage=5
				b.primary().lv=25 if w>1500 else 1
				check(b.start_ascent(i),"start")
				var a=b.ascent
				var n=a.route.seal if secret else a.top()
				for j in range(1,n+1):
					if not jump(b,j):
						check(false,"route %d jump %d at width %d"%[i,j,w])
						return
				check(a.lights.size()==3 and b.energy==60,"three lights")
				if secret:
					b.act("claw" if i!=0 else "dash",0)
					check(b.climbing() and a.progress==0,"wrong key")
					for action in a.route.code:
						b.act(action,0)
				check(b.foes.size()==1 and b.foes[0].boss and a.secret==secret,"correct arena")
				var foe=b.foes[0]
				check(foe.kind==(a.route.keeper if secret else a.route.boss),"boss")
				if secret:
					check(foe.unit.hidden,"hidden talent")
					b.trap_time=.01
					b.tick(.02,0,false)
					check(b.traps.size()==(5 if i==2 else 3),"hazards")
				b.strike(foe,1000000,true)
				for k in 75:
					b.tick(1.0/60,0,false)
				check(b.ended and b.ascent_times.has(a.place()) and b.wins==0 and not b.cleared,"separate progress")
				check(b.fusion_stones==1 and (b.tokens[4]+b.tokens[2]==3 if secret else b.ore==2+i),"rewards")
				var restored=Battle.new()
				restored.restore(b.export_data())
				check(restored.ascent_times==b.ascent_times,"time saved")
				b.begin()
				check(b.ascent==null and b.patrol(),"return to patrol")
	var b=Battle.new()
	b.start_ascent(1)
	b.act("claw",0)
	check(b.climbing() and b.ascent.progress==0,"no seal at base")
	check(jump(b,1),"first ledge")
	for f in 70:
		b.tick(1.0/60,-1,false)
		if b.ascent.falls>0:
			break
	check(b.ascent.falls==1 and b.ascent.standing==1 and b.jumps==0,"rescue")
	b.begin()
	b.primary().lv=32
	b.begin(false,true)
	check(not b.start_ascent(0) and b.in_void(),"cannot leave void")
	var test=Battle.new()
	test.rng.seed=193
	test.start_ascent(0)
	test.ascent.secret=true
	var unit=test.individual(5)
	for i in 5000:
		test.ascent.reward(test,unit)
	check(test.tokens[4] in range(651,851) and test.tokens[4]+test.tokens[2]==5002,"rare drop")
	print("5000 reward rolls, rare ",test.tokens[4]-1)

func fight():
	for i in 3:
		for hidden in [false,true]:
			var b=Battle.new()
			b.rng.seed=334+i
			b.primary().lv=15
			b.adopt(b.individual(0))
			b.team[1].lv=15
			b.start_ascent(i)
			b.ready=false
			b.energy=60
			b.ascent.arena(b,hidden)
			for f in 3600:
				if b.ended:
					break
				var target=b.nearest()
				var dx=target.x-b.hero.x if target!=null else 0
				var axis=signf(dx) if absf(dx)>96 else 0.0
				if f%15==0:
					b.act("flare",axis)
				if b.energy==100:
					b.act("call",axis)
				if target and target.state=="warn" and target.timer<.12:
					b.act("dash",axis)
				if target and target.flying and absf(dx)<170 and b.jumps==0:
					b.act("leap",axis)
				b.tick(1.0/60,axis,true)
			print(b.ascent.place(),"  ",snappedf(b.now,.1),"s  hp ",b.hp)
			check(b.ended and b.hp>0 and b.ascent.record,"playable boss "+b.ascent.place())

func run():
	routes()
	fight()
	g=load("res://main.tscn").instantiate()
	var dir=DirAccess.create_temp("cloud_test")
	g.saves.directory=dir.get_current_dir()
	root.add_child(g)
	g.action("new_game")
	g.action("save1")
	g.quiet=true
	g.set_physics_process(false)
	await shot("world")
	tap("routes")
	await shot("routes")
	tap("climb2")
	await shot("start")
	var b=g.b
	check(b.climbing(),"route menu")
	if b.climbing():
		for n in range(1,9):
			check(jump(b,n),"touch route")
		for f in 30:
			b.tick(1.0/60,0,false)
		await shot("seal")
		for key in b.ascent.route.code:
			var c=g.controls[key]
			g.pointer(1,Vector2(c.x,c.y+g.offset_y),true)
			g.pointer(1,Vector2.ZERO,false)
		check(b.ascent.secret,"touch combo")
		await shot("secret")
		if b.foes.size()>0:
			b.strike(b.foes[0],9999999,true)
			for f in 100:
				b.tick(1.0/60,0,false)
			g.result_delay=0
			await shot("win")
			check(g.saves.read_slot(1).data.ascent_times.has(b.ascent.place()),"persist after victory")
			tap("retry")
			check(b.climbing() and b.ascent.index==2 and b.ascent.highest==0,"retry")
			g.toggle_pause()
			g.action("world")
	for i in 8:
		var v=b.individual(3)
		v.iv=[1+i,8,5,10,6]
		v.hidden=true
		v.size=-1
		v.boost=2
		v.scale=.8
		v.bless=4
		v.halo="ffe488"
		v.locked=true
		b.adopt(v)
		b.rename_unit(i+1,"同名的六个字")
	b.fusion_stones=10
	b.coins=999
	g.action("fusion")
	g.action("base0")
	await shot("same")
	tap("ivsort4")
	await shot("sorted")
	check(g.buttons.has("material8") and not g.buttons.has("material1"),"sort across pages")
	tap("material8")
	await shot("compare")
	tap("fuse")
	await shot("confirm")
	check(g.fusion_partner==8 and g.mode=="fuse_prompt","confirm actual selected ID")
	g.queue_free()
	await process_frame
	print("ASCENT FAILED" if failed else "ASCENT PASS")
	quit(int(failed))
