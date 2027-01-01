extends SceneTree
## Destructive actions are confined to this test's temporary save directory.
const Battle=preload("res://src/battle.gd")
var game
var failed=false

func _initialize():
	run.call_deferred()

func check(ok,reason):
	if not ok:
		failed=true
		push_error(reason)

func shot(file):
	game.until=0
	game.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/018-"+file+".png")

func tap(key):
	check(game.buttons.has(key),"missing "+key)
	if game.buttons.has(key):
		game.pointer(0,game.buttons[key].get_center()+Vector2(0,game.offset_y),true)

func growth():
	var b=Battle.new()
	b.rng.seed=218
	b.primary().lv=30
	b.primary().hidden=false
	b.adopt(b.individual(1))
	b.begin(false,true)
	var legacy=b.export_data()
	legacy.run.rift.cards.resize(16)
	legacy.run.rift.cards[15]=3
	for enemy in legacy.run.foes:
		enemy.erase("traits")
	var replay=Battle.new()
	check(game.saves.readable(legacy),"16 card save")
	replay.restore(legacy)
	check(replay.resume_run() and replay.card_count(15)==3 and replay.card_count(23)==0,"old stacks")
	for depth in [1,5,6,10,11,15,16,20,80]:
		b.wave=depth-1
		b.spawn()
		var count=0 if depth<=5 else (1 if depth<=10 else (2 if depth<=15 else 3))
		for f in b.foes:
			check(f.traits.size()==count and f.traits.all(func(t): return f.traits.count(t)==1),"wave "+str(depth))
		var original=b.foes[0].duplicate(true)
		b.swap_roles()
		b.swap_roles()
		check(original.stats==b.foes[0].stats and original.max==b.foes[0].max and original.traits==b.foes[0].traits,"no reroll or stacking")
		var save=b.export_data()
		check(game.saves.readable(save),"trait snapshot")
		replay=Battle.new()
		replay.restore(save)
		check(replay.resume_run() and replay.foes==b.foes,"enemy snapshot")
	var f=b.foes[0]
	f.traits=[]
	b.scale_void_enemy(f)
	var max_life=f.max
	var speed=f.stats[2]
	var attack=f.stats[3]
	f.traits=["强体","迅足","蛮力"]
	b.scale_void_enemy(f)
	check(f.max>max_life and f.stats[2]>speed and f.stats[3]>attack,"enemy stats")
	f.traits=["坚甲","不屈"]
	f.kind=3
	f.hp=10000
	f.stats[4]=0
	b.strike(f,100,false,"火",false)
	check(f.hp==9915,"armor")
	b.register_hit(f)
	check(not b.armored(f),"two hits")
	b.register_hit(f)
	check(b.armored(f),"early poise")
	b.begin(false,true)
	b.wave=4
	b.offer_rewards()
	b.rift.choices=[16,22]
	var old=b.max_mp
	check(b.take_reward(0) and b.max_mp>old and b.mp==b.max_mp,"mana capacity")
	for i in range(17,24):
		b.rift.cards[i]=1
	b.spawn()
	check(b.energy==15,"wave energy")
	f=b.foes[0]
	f.traits=[]
	f.hp=10000
	f.kind=3
	f.stats[4]=0
	f.boss=true
	f.flying=false
	b.basic_hit(f,3,82,true,1,"火","无")
	check(f.hp==10000-roundi(130*1.35*1.4),"air, finisher and guard damage")
	b.act("claw",1)
	check(b.cooldown.claw<b.REUSE.claw,"attack speed")
	b.energy=100
	b.act("call",1)
	check(b.cooldown.call<b.REUSE.call and b.frenzy==b.FRENZY_TIME+1.5,"call and burst")
	var pool={}
	for i in 250:
		b.phase=b.Phase.FIGHT
		b.hp=1
		b.offer_rewards()
		for id in b.rift.choices:
			pool[id]=true
	check(pool.size()==24,"all cards reachable")
	b.begin()
	check(b.max_mp==old and b.card_count(23)==0,"void buffs expire")

func run():
	var temp=DirAccess.create_temp("lingshou-roster")
	game=load("res://main.tscn").instantiate()
	game.saves.directory=temp.get_current_dir()
	root.add_child(game)
	game.set_physics_process(false)
	growth()
	game.start_journey(1,true)
	game.quiet=true
	var b=game.b
	b.rng.seed=88
	for kind in range(20,30):
		b.adopt(b.individual(kind))
	b.primary().nickname="六个字的名字"
	b.team[1].size=-1
	b.team[1].boost=2
	b.team[1].bless=1
	b.team[1].halo="aaddff"
	b.team[1].hidden=true
	b.team[2].hidden=true
	b.team[10].size=1
	b.team[10].boost=0
	b.equip(1,b.give_item(0))
	b.equip(2,b.give_item(4))
	game.action("team")
	game.action("lock_unit")
	await shot("team")
	check(not game.buttons.has("release") and game.saves.read_slot(1).data.team[0].locked,"lock persisted")
	check(not b.release_unit(0) and b.release_units([1,0])==0 and b.release_units([1,1])==0 and b.release_units([1,32])==0,"reject entire invalid batch")
	check(b.team.size()==11 and b.fusion_stones==0,"no partial release")
	tap("release_list")
	await shot("list")
	check(not game.buttons.has("release_pick0"),"locked selection disabled")
	tap("release_pick1")
	await shot("picked")
	tap("next")
	await shot("next")
	tap("release_pick10")
	await shot("second")
	tap("release_review")
	await shot("confirm")
	tap("cancel_dialog")
	check(game.page==1 and game.selected==[1,10] and b.team.size()==11,"cancel retains selection")
	await shot("retry")
	tap("release_review")
	await shot("retry-confirm")
	var gain=b.release_value([1,10])
	check(gain==12,"dual form and giant")
	tap("batch_release_yes")
	game.action("batch_release_yes")
	check(b.team.size()==9 and b.fusion_stones==gain and b.gear[0].owner==-1 and b.gear[1].owner==1 and b.assist==-1,"one transaction and remap")
	game.action("lock_unit")
	check(not b.primary().locked and b.release_units(range(b.team.size()))==0,"unlock and last survivor")
	var mark=b.individual(24)
	mark.size=0
	mark.bless=2
	mark.halo="ffeecc"
	b.marks=[mark]
	var tokens=b.tokens.duplicate()
	b.coins=19
	check(b.convert_mark(0)==0 and b.coins==19 and b.marks.size()==1,"insufficient funds")
	b.coins=20
	game.action("seal")
	await shot("seal")
	tap("convert")
	await shot("convert")
	tap("cancel_dialog")
	check(b.coins==20 and b.marks.size()==1,"cancel conversion")
	game.action("convert")
	game.action("convert_yes")
	game.action("convert_yes")
	check(b.marks.is_empty() and b.tokens==tokens and b.coins==0 and b.fusion_stones==gain+5,"conversion once")
	mark.bless=-1
	b.marks=[mark]
	check(b.stone_yield(mark,false)==1 and b.contract(0,4)==1 and b.release_units([b.team.size()-1])==2,"ordinary contract bonus")
	game.go("world")
	game.return_to_title()
	game.start_journey(2,true)
	game.return_to_title()
	game.action("continue")
	await shot("slots")
	tap("delete_slot1")
	await shot("delete")
	game.action("delete_yes")
	check(game.saves.read_slot(1).has("data"),"double tap ignored")
	game.action("cancel")
	check(game.title_menu.screen=="continue" and game.saves.read_slot(1).has("data"),"cancel delete")
	game.action("delete_slot1")
	game.result_delay=0
	await shot("delete-again")
	tap("delete_yes")
	check(game.saves.read_slot(1).is_empty() and game.saves.read_slot(2).has("data"),"only selected file deleted")
	game.toggle_pause()
	game.action("new_game")
	game.action("delete_slot2")
	game.result_delay=0
	game.action("delete_yes")
	check(not game.title_menu.has_save and game.saves.read_slot(2).is_empty(),"delete last slot")
	game.start_journey(3,true)
	b=game.b
	b.primary().lv=30
	b.begin(false,true)
	b.wave=19
	b.rng.seed=73
	b.spawn()
	b.effects.clear()
	game.go("play")
	await shot("traits")
	game.queue_free()
	await process_frame
	print("ROSTER FAILED" if failed else "ROSTER AND VOID GROWTH PASS")
	quit(int(failed))
