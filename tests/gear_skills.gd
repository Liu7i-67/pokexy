extends SceneTree

const Battle=preload("res://src/battle.gd")
var game
var failed=false

func _initialize():
	run.call_deferred()

func check(ok,what):
	if not ok:
		failed=true
		push_error(what)

func frame(file=""):
	game.queue_redraw()
	await process_frame
	await process_frame
	if file!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/"+file+".png")

func tap(key):
	check(game.buttons.has(key),"missing "+key)
	if game.buttons.has(key):
		game.pointer(0,game.buttons[key].get_center()+Vector2(0,game.offset_y),true)

func rolls():
	var b=Battle.new()
	b.rng.seed=513
	var counts=[0,0,0,0]
	var dual=0
	for n in 4000:
		var item=b.roll_item(n%6*4+n%3)
		counts[item.affixes.size()]+=1
		for i in item.affixes:
			check(i!=b.GEAR_STAT[item.id%4] and item.affixes[i]>=b.AFFIX_LOW[i] and item.affixes[i]<=b.AFFIX_HIGH[i],"affix range")
		var relic=b.roll_item(n%6*4+3)
		dual+=int(relic.aspects.size()==2)
		check(relic.growth>=10 and relic.growth<=20,"growth range")
		for i in relic.aspects:
			check(relic.aspects.count(i)==1 and b.extra_stat(relic,i)>0,"distinct aspects")
	check(counts[1]>2600 and counts[2]>850 and counts[3]>140 and dual>700 and dual<900,"distribution")
	var found=false
	for i in 500:
		for d in b.drops(b.individual(3),true):
			if d.type=="gear":
				var before=d.item.duplicate(true)
				b.collect(d)
				check(b.gear.back()==before and before.has("affixes"),"drop keeps its roll")
				found=true
				break
		if found:
			break
	check(found,"boss equipment is available")
	var data=b.export_data()
	data.gear=[{"id":0,"value":5,"owner":0},{"id":7,"value":18,"owner":0}]
	data.team[0].worn=[0,-1,-1,1]
	check(game.saves.readable(data) and b.restore(data),"migrate previous gear")
	var upgraded=b.export_data()
	check(upgraded.gear[0].has("affixes") and upgraded.gear[1].has("growth"),"upgrade both item types")
	check(game.saves.readable(upgraded) and not b.restore(upgraded.duplicate(true)) and b.export_data()==upgraded,"no rerolls on reload")
	upgraded.gear[1].aspects=[2,2]
	check(not game.saves.readable(upgraded),"reject invalid aspects")

func loadouts():
	var b=game.b
	b.rng.seed=321
	b.coins=500
	var weapon=b.give_item(0)
	var other=b.give_item(4)
	b.gear[weapon].affixes={0:10,2:15}
	b.gear[other].affixes={0:8,1:10,4:2}
	var naked=b.stats(b.primary())
	b.equip(0,weapon)
	game.enter()
	b.spawn()
	game.action("bag")
	await frame("affixes")
	tap("detail"+str(other))
	await frame("compare")
	check(game.mode=="detail" and b.primary().worn[0]==weapon,"open without equipping")
	tap("wear"+str(other))
	check(game.mode=="gear" and b.attributes[4]==naked[4]+2 and b.attributes[0]==naked[0]+8,"replace in battle")
	await frame()
	tap("slot0")
	await frame()
	tap("back")
	check(game.mode=="gear" and b.primary().worn[0]==other,"inspect current item")
	game.action("back")
	check(game.mode=="play","return to field")
	game.go("world")
	var worn=b.give_item(3)
	b.equip(0,worn)
	for i in 3:
		b.give_item(20+i)
	game.action("forge")
	game.action("region5")
	await frame("forge_extras")
	tap("make")
	var idx=b.gear.size()-1
	var item=b.gear[idx]
	check(game.mode=="detail" and game.detail_index==idx and item.id==23 and item.has("aspects"),"inspect forged relic")
	item.aspects=[3,1]
	item.growth=19
	item.value=b.span(23)[0]
	game.until=0
	await frame("relic_compare")
	tap("wear"+str(idx))
	var before=b.stats(b.primary())
	check(b.relic(5) and not b.relic(0),"trait switched")
	check(before[1]==naked[1]+10+item.value+b.extra_stat(item,1),"water adds to base mana")
	for i in 5:
		check(b.temper(0,3),"temper")
	check(b.stats(b.primary())[3]>before[3] and item.aspects==[3,1] and item.growth==19,"aspects grow without rerolling")
	var save=ConfigFile.new()
	save.set_value("game","journey",b.export_data())
	var loaded=ConfigFile.new()
	check(loaded.parse(save.encode_to_text())==OK,"parse save")
	var restored=Battle.new()
	var data=loaded.get_value("game","journey")
	check(game.saves.readable(data) and not restored.restore(data) and restored.stats(restored.primary())==b.stats(b.primary()),"serialized bonuses survive")

func spells():
	var b=Battle.new()
	game.activate(b,0,true)
	game.go("play")
	game.until=0
	b.rng.seed=1042
	for k in range(8):
		var u=b.individual(k)
		u.scale=1.0
		u.luck=0
		b.team[0]=u
		b.begin()
		b.spawn()
		b.hero.x=288
		var f=b.foes[0]
		var next=b.foes[2]
		f.x=891
		next.x=1021
		for foe in b.foes:
			foe.hp=5000
			foe.timer=4
			foe.state="rest"
		b.mp=34
		b.act("flare",1)
		for i in 15:
			b.tick(1.0/60,0,false)
		check(f.hp==5000 and next.hp==5000,"no instant damage")
		await frame("flight_"+b.KINDS[k])
		for i in 35:
			b.tick(1.0/60,0,false)
			if f.hp<5000:
				break
		check(f.hp<5000,"impact "+b.ELEMENT[k])
		match k:
			0,7: check(f.bind>0,"immobilized")
			1: check(b.effects.any(func(fx):return fx.kind=="arc") and next.hp<5000,"chain")
			2: check(f.lift>0,"launch")
			3: check(next.hp<5000 and b.effects.any(func(fx):return fx.kind=="nova"),"splash")
			4: check(b.mp>=21,"mana")
			5: check(f.sword_delay>0,"sword armed")
		var health=f.hp
		for i in 11:
			b.tick(1.0/60,0,false)
		await frame("impact_"+b.KINDS[k])
		for i in 114:
			b.tick(1.0/60,0,false)
		if k in [5,6]:
			check(f.hp<health,"secondary impact "+b.ELEMENT[k])
		if k in [0,7]:
			check(f.bind<=0,"immobilization expires")
	game.go("moves")
	await frame("move_list")

func run():
	game=load("res://main.tscn").instantiate()
	game.readonly=true
	root.add_child(game)
	game.quiet=true
	game.set_physics_process(false)
	rolls()
	await loadouts()
	await spells()
	game.queue_free()
	await process_frame
	print("GEAR AND SKILLS FAILED" if failed else "GEAR AND SKILLS PASS")
	quit(int(failed))
