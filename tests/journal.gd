extends SceneTree
const Battle=preload("res://src/battle.gd")
var g
var failed=false

func _initialize():
	run.call_deferred()

func check(ok,message):
	if not ok:
		failed=true
		push_error(message)

func frame(name=""):
	g.until=0
	g.queue_redraw()
	await process_frame
	await process_frame
	if name!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/016_"+name+".png")

func tap(key):
	check(g.buttons.has(key),"missing button "+key+" in "+g.mode)
	if g.buttons.has(key):
		g.pointer(0,g.buttons[key].get_center()+Vector2(0,g.offset_y),true)

func loot():
	var b=Battle.new()
	b.rng.seed=616
	b.primary().luck=0
	var u=b.individual(1)
	u.size=0
	u.bless=-1
	b.stage=1
	for boss in [false,true]:
		var hits=0
		var ranks=[0,0,0,0,0]
		var plans=[0,0,0,0,0]
		var seen={}
		for i in 100000:
			var items=b.drops(u,boss)
			check(items.size()<=1,"single loot slot")
			if items.is_empty():
				continue
			hits+=1
			var d=items[0]
			seen[d.type]=true
			if d.type=="token":
				ranks[d.rank]+=1
			elif d.type=="plan":
				plans[d.rank]+=1
			elif d.type=="stone":
				check(d.move==13,"species stone")
			elif d.type=="ore":
				check(d.count==1,"one ore")
		print("boss=",boss," hits=",hits," tokens=",ranks," plans=",plans)
		check(absf(hits/100000.0-(.45 if boss else .20))<.006,"first roll")
		check(seen.size()==(8 if boss else 6) and seen.has("essence")==boss,"loot pool")
		for i in 4:
			check(ranks[i]>ranks[i+1],"rarer tokens")
		check(not seen.has("plan"),"no plans in field or boss loot")
	u.size=1
	check(b.drops(u,true)==[{"type":"mark","unit":u}],"special form reserves only slot")
	b.begin()
	b.spawn()
	var f=b.foes[0]
	f.unit.size=1
	b.strike(f,99999,true)
	b.strike(f,99999,true)
	check(b.kills==1 and b.coins==8 and b.gain==8 and b.ground.size()==1 and b.ground[0].type=="mark","one payment and one item")

func training():
	var b=Battle.new()
	b.rng.seed=16
	var u=b.primary()
	u.hidden=true
	b.coins=1000
	b.stones.fill(10)
	check(not b.upgrade_move(0,15) and not b.upgrade_move(0,10),"unlearned moves blocked")
	check(b.effective_move(u,12)[1]=="火" and b.effective_move(u,12)[2]==39,"conversion gives no affinity")
	check(b.effective_move(u,3)[2]==51 and b.effective_move(u,15)[2]==63,"same-element stone only")
	check(b.set_move(0,15),"learn fire")
	var other=b.individual(3)
	b.adopt(other)
	check(b.set_move(1,15),"second learner")
	for lv in range(1,5):
		var coins=b.coins
		var count=b.stones[3]
		var power=b.spell()[2]
		check(b.upgrade_move(0,15) and b.coins==coins-lv*50 and b.stones[3]==count-1,"upgrade payment")
		check(b.spell()[2]>power and b.cost()==25+3*lv,"mana and damage scale")
	check(b.spell()[2]==113 and b.move_level(other,15)==1 and b.move_level(u,3)==1,"independent per unit and move")
	var data=b.export_data()
	check(not b.upgrade_move(0,15) and b.export_data()==data,"cap atomic")
	b.begin()
	b.spawn()
	b.act("flare",0)
	check(b.mp==b.max_mp-37 and b.shots[0].power==int(113+b.attributes[3]*.81),"actual projectile and mana")
	b.fusion_stones=6
	check(b.fuse(1,0)==0 and b.move_level(b.primary(),15)==5,"fusion keeps higher level")
	b.adopt(b.individual(0))
	b.team[1].lv=4
	b.coins=50
	check(b.upgrade_move(1,0) and b.evolve(1) and b.move_level(b.team[1],8)==2,"evolution transfers signature")
	data=b.export_data()
	check(not b.upgrade_move(1,8) and not b.combine_tokens(0) and b.export_data()==data,"short on coins")
	b.coins=900
	b.stones[0]=0
	data=b.export_data()
	check(not b.upgrade_move(1,8) and b.export_data()==data,"short on stones")
	data.team[0].move_levels[15]=6
	check(not g.saves.readable(data),"reject invalid level")
	data.team[0].erase("move_levels")
	data.erase("play_seconds")
	b.restore(data)
	check(b.move_level(b.primary(),15)==1 and b.play_seconds==0,"old save defaults")
	b.tokens=[3,2,2,2,0]
	for i in 4:
		var before=b.coins
		check(b.combine_tokens(i) and b.tokens[i]==0 and b.coins==before-b.TOKEN_COST[i],"token recipe")
	data=b.export_data()
	check(b.tokens==[0,0,0,0,1] and not b.combine_tokens(4) and not b.combine_tokens(0) and b.export_data()==data,"no invalid crafting")

func run():
	g=load("res://main.tscn").instantiate()
	var temp=DirAccess.create_temp("journal-test")
	g.saves.directory=temp.get_current_dir()
	root.add_child(g)
	g.set_physics_process(false)
	loot()
	training()
	g.action("new_game")
	g.action("save1")
	g.quiet=true
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var b=g.b
	g._physics_process(3661.25)
	g.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	g._physics_process(120)
	g.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g._physics_process(480)
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	g.go("pause")
	g._physics_process(135)
	g.go("world")
	check(g.title_menu.duration(b.play_seconds)=="01:01:01" and g.title_menu.duration(360000)=="100:00:00","foreground play time")
	await frame()
	tap("help")
	await frame("help")
	for i in g.Handbook.CHAPTERS.size():
		tap("chapter"+str(i))
		await frame()
		check(g.page==0 and not g.buttons.has("earlier"),"chapter starts on first page")
		for p in range(1,g.Handbook.pages(i)):
			tap("later_page")
			await frame("help"+str(i))
			check(g.page==p,"next")
		check(not g.buttons.has("later_page"),"stop at last page")
		for p in range(g.page-1,-1,-1):
			tap("earlier")
			await frame()
			check(g.page==p,"previous")
		check(not g.buttons.has("earlier"),"stop at first page")
	tap("back")
	g.action("dex")
	await frame("dex")
	tap("kind2")
	await frame("warden")
	g.action("back")
	g.action("forge")
	await frame("forge")
	b.coins=1000
	tap("recipes")
	await frame("recipes")
	tap("combine0")
	check(b.coins==980 and b.tokens[0]==2 and b.tokens[1]==3,"combine via UI")
	await frame()
	tap("region0")
	check(not g.token_recipes,"return to relics")
	g.action("back")
	b.stones[3]=2
	g.action("team")
	await frame()
	tap("moves")
	await frame()
	tap("skill15")
	await frame("moves")
	tap("upgrade_move")
	await frame("upgraded")
	check(not g.buttons.has("upgrade_move") and b.coins==930 and b.cost()==28,"upgrade via UI")
	g.action("back")
	g.action("back")
	g.action("help")
	await frame()
	tap("title")
	g._physics_process(90)
	g.action("continue")
	await frame("slots")
	g.action("save1")
	check(g.b.play_seconds==3661.25 and g.b.cost()==28 and g.b.stones[3]==0 and g.b.tokens[0]==2,"disk roundtrip")
	g._physics_process(2)
	g.return_to_title()
	check(g.saves.read_slot(1).data.play_seconds==3663.25,"resumed timer")
	g.action("new_game")
	g.action("save2")
	check(g.b.play_seconds==0 and g.b.cost()==25,"separate slot")
	g.queue_free()
	await process_frame
	print("JOURNAL FAILED" if failed else "JOURNAL PASS")
	quit(int(failed))
