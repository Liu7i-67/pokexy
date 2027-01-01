extends SceneTree
const Battle=preload("res://src/battle.gd")
var failed=false
var g

func _initialize():
	run.call_deferred()

func check(ok,msg):
	if not ok:
		failed=true
		push_error(msg)

func shot(file=""):
	g.queue_redraw()
	await process_frame
	await process_frame
	if file!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/exp_"+file+".png")

func tap(key):
	check(g.buttons.has(key),"Missing button "+key+" in "+g.mode)
	if g.buttons.has(key):
		g.pointer(0,g.buttons[key].get_center()+Vector2(0,g.offset_y),true)

func grades():
	var b=Battle.new()
	b.rng.seed=937
	var idx=b.give_item(0)
	b.equip(0,idx)
	var item=b.gear[idx]
	check(item.grade==0 and not b.upgrade_item(idx,1),"cannot forge without resources")
	b.plans=[0,1,1,1,1]
	check(not b.upgrade_item(idx,1) and b.plans[1]==1,"no partial charge")
	b.ore=70
	var original=item.perks.duplicate()
	for grade in range(1,5):
		var attack=b.stats(b.primary())[3]
		check(b.upgrade_item(idx,grade) and b.stats(b.primary())[3]>attack,"upgrade worn attack")
		check(item.perks==original and b.plans[grade]==1,"smithing preserves inscriptions and plans")
		check(not b.upgrade_item(idx,grade) and item.value<=b.gear_cap(item),"no repeat or overflow")
	check(b.ore==0 and item.grade==4 and b.primary().worn[0]==idx,"resources and owner")
	b.equip(0,idx)
	check(b.materials(0)[0]==-1,"preserve upgraded materials")
	var data=b.export_data()
	check(g.saves.readable(data),"save new equipment")
	var copy=Battle.new()
	copy.restore(data.duplicate(true))
	check(copy.export_data()==data,"grade roundtrip")
	data.gear[0].perks=[100]
	check(not g.saves.readable(data),"reject invalid perk")
	var found={}
	for n in 20000:
		for d in b.drops(b.individual(4),n%10==0):
			if d.type=="gear":
				check(d.item.grade==0,"only common drops")
			if d.type=="plan":
				found[d.rank]=true
	check(found.is_empty(),"plans excluded from islands")
	for n in 50:
		check(b.roll_void_item(n+1).grade==0,"common void reward")

func combat():
	var b=Battle.new()
	b.rng.seed=110
	b.begin()
	b.spawn()
	var f=b.foes[0]
	f.hp=10000
	f.max=10000
	for i in 3:
		b.strike(f,80,false)
	check(not b.armored(f),"three hits before armor")
	f.bind=.7
	f.lift=70.0
	b.basic_hit(f,3,80,false,1)
	check(b.armored(f) and f.bind==0 and f.lift==0 and f.push==0,"break crowd control")
	var before=f.hp
	b.strike(f,80,true)
	var reduced=before-f.hp
	check(f.push==0 and reduced>0,"super armor permits damage")
	b.update_foe(f,1.4)
	before=f.hp
	b.strike(f,80,true)
	check(not b.armored(f) and before-f.hp>reduced and f.push!=0,"armor expires")
	var idx=b.give_item(0)
	b.equip(0,idx)
	b.gear[idx].perks=[0]
	b.hp=10
	b.strike(f,80,false)
	check(b.hp>10,"life steal")
	b.gear[idx].perks=[6]
	b.foes[1].x=f.x
	b.foes[1].y=f.y
	b.foes[1].hp=1
	b.strike(f,99999,false)
	check(b.kills==2,"blast kills nearby enemy once")
	for mode in 3:
		b.primary().lv=30
		b.begin(mode==1,mode==2)
		if mode==0:
			b.spawn()
		f=b.foes[0]
		f.unit.size=-1
		f.unit.scale=.73
		f.unit.boost=2
		f.unit.bless=0
		var count=b.marks.size()
		b.strike(f,99999,false)
		b.gather(.4)
		check(b.marks.size()==count+1 and b.marks.back()==f.unit,"exact special mark in each mode")

func chaos():
	var b=Battle.new()
	b.primary().lv=30
	b.begin(false,true)
	var old=b.export_data()
	old.run.rift.cards.resize(7)
	old.run.rift.cards[1]=2
	check(g.saves.readable(old),"accept previous void save")
	var copy=Battle.new()
	copy.restore(old)
	check(copy.resume_run() and copy.rift.cards.size()==Battle.CARDS.size() and copy.card_count(1)==2,"migrate live run")
	b.wave=10
	b.rift.cards[10]=1
	b.spawn()
	b.trap_time=.01
	b.tick(.02,0,false)
	check(b.grace>2 and b.traps.size()==2,"wave 11 shield and double thunder")
	b.rift.cards[9]=1
	b.rift.cards[14]=1
	b.hp=10
	b.act("dash",1)
	b.hurt(10)
	check(b.hp>10 and b.cooldown.dash<b.REUSE.dash,"perfect dodge and card")
	b.rift.cards[7]=1
	var before=b.hp
	b.strike(b.foes[0],150,false)
	check(b.hp>before,"blood moon")

func menus():
	var b=g.b
	b.rng.seed=33
	b.plans=[0,1,1,1,1]
	b.ore=100
	for i in 6:
		b.give_item(4*i)
	b.upgrade_item(2,2)
	b.upgrade_item(4,3)
	b.equip(0,2)
	g.action("gear")
	await shot("bag")
	tap("detail4")
	await shot("detail")
	tap("upgrade_gear")
	await shot("smithy")
	tap("craft")
	check(b.gear[4].grade==4 and b.ore==34 and g.mode=="detail","upgrade through UI")
	await shot()
	tap("lock_item")
	check(b.sale_price(4)==0 and b.materials(4)[0]==-1,"lock protects item")
	await shot()
	tap("back")
	await shot()
	tap("filter")
	check(g.matching().size()==4,"grade filter")
	await shot()
	tap("sort")
	await shot()
	tap("batch")
	await shot()
	tap("select0")
	await shot()
	tap("select1")
	await shot("batch")
	var price=g.batch_total()
	tap("sell_many")
	await shot()
	tap("batch_yes")
	check(price>0 and b.coins==price and b.gear[0].owner==-2 and b.gear[1].owner==-2,"bulk sale")
	g.action("supply")
	await shot("materials")
	var u=b.individual(10)
	u.size=1
	u.scale=1.34
	u.boost=4
	u.bless=3
	u.halo="ffd073"
	b.marks.append(u)
	g.action("team")
	await shot("team")
	tap("marks")
	await shot("marks")
	tap("imprint1")
	check(g.mode=="seal" and b.marks[g.pick]==u,"mark opens exact individual")
	await shot("seal")
	g.action("back")
	check(g.mode=="marks","return to mark list")
	g.enter()
	b.spawn()
	var f=b.foes[0]
	f.hp=999
	f.max=999
	for n in 4:
		b.strike(f,1,false)
	b.effects.clear()
	await shot("armor")
	b.primary().lv=30
	b.begin(false,true)
	b.offer_rewards()
	b.rift.choices=[8,15]
	await shot("cards")

func run():
	g=load("res://main.tscn").instantiate()
	g.readonly=true
	root.add_child(g)
	g.quiet=true
	g.set_physics_process(false)
	grades()
	combat()
	chaos()
	await menus()
	g.queue_free()
	await process_frame
	print("EXPANSION FAILED" if failed else "EXPANSION PASS")
	quit(1 if failed else 0)
