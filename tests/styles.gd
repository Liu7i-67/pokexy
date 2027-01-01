extends SceneTree

const Battle=preload("res://src/battle.gd")
var failed=false
var game

func _initialize():
	run.call_deferred()

func check(ok,msg):
	if not ok:
		push_error(msg)
		failed=true

func shot(name=""):
	game.until=0
	game.queue_redraw()
	await process_frame
	await process_frame
	if name!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/017_"+name+".png")

func tap(key):
	check(game.buttons.has(key),"missing "+key)
	if game.buttons.has(key):
		game.pointer(0,game.buttons[key].get_center()+Vector2(0,game.offset_y),true)

func gear_rules():
	var b=Battle.new()
	b.rng.seed=135
	var idx=b.give_item(0)
	var item=b.gear[idx]
	item.perks=[]
	b.plans=[0,500,500,500,500]
	var base=b.combat_power(b.primary())
	b.equip(0,idx)
	check(b.combat_power(b.primary())==base+b.gear_score(item),"no double counting stats")
	for rank in range(1,5):
		var seen={}
		for i in 500:
			var slot=i%3
			var old=item.perks.duplicate()
			var result=b.inscribe(idx,rank,slot if old.size()==3 else -1)
			check(result>=0 and result<2*(rank+1),"tier ceiling")
			seen[result]=true
			check(item.perks[slot]==result and item.perks.size()==mini(3,old.size()+1),"append or overwrite")
			for j in old.size():
				if j!=slot:
					check(item.perks[j]==old[j],"unselected perk preserved")
		check(seen.size()==2*(rank+1) and b.plans[rank]==0,"all tiers reachable and cost exact")
	check(not b.can_inscribe(idx,1,1),"zero inventory")
	b.plans[2]=1
	var before=b.export_data()
	check(b.inscribe(idx,2)==-1 and b.inscribe(idx,2,3)==-1 and b.export_data()==before,"no implicit overwrite")
	item.locked=true
	check(b.inscribe(idx,2,1)==-1 and b.plans[2]==1,"lock blocks inscription")
	item.locked=false
	item.perks=[0,0,1]
	check(b.perk_count(0)==2 and b.perk_count(1)==1,"all perks count including repeats")
	b.equip(0,idx)
	check(b.materials(0)[0]==-1,"keep inscribed common gear out of automatic forge")
	var data=b.export_data()
	check(game.saves.readable(data),"valid save")
	data.gear[0].perks=[0,1,2,3]
	check(not game.saves.readable(data),"reject overflow")
	data.gear[0].erase("perks")
	data.gear[0].perk=7
	check(game.saves.readable(data) and b.restore(data) and b.gear[0].perks==[7],"old single perk")
	b.sell(0)
	check(b.inscribe(idx,2)==-1,"sold item")
	var u=b.primary()
	base=b.combat_power(u)
	u.move_levels[u.move]=3
	check(b.combat_power(u)>base,"move growth")
	base=b.combat_power(u)
	b.star_ranks[4]+=1
	check(b.combat_power(u)==base+18,"star ranks")

func rewards():
	var b=Battle.new()
	b.primary().lv=30
	b.rng.seed=5061
	b.begin(false,true)
	var guardians=0
	var plan_count=0
	var counts=[0,0,0,0,0]
	var restored=false
	for n in 50000:
		b.wave=n%10
		b.phase=b.Phase.FIGHT
		b.offer_rewards()
		if b.rift.has("prize"):
			check((b.wave+1)%5==0 and b.rift.prize.has("rare"),"guardian-only gear")
			guardians+=1
		if b.rift.plan>0:
			plan_count+=1
			counts[b.rift.plan]+=1
			if not restored:
				var data=b.export_data()
				var copy=Battle.new()
				check(game.saves.readable(data),"save with a plan")
				copy.restore(data)
				copy.resume_run()
				copy.offer_rewards()
				check(copy.plans==b.plans and copy.rift==b.rift,"no reroll or double credit on reload")
				restored=true
	print("void equipment ",guardians,"/10000, plans ",plan_count,"/50000 ",counts)
	check(absf(guardians/10000.0-.35)<.02 and absf(plan_count/50000.0-.05)<.005,"reward frequencies")
	check(counts==b.plans and counts[4]>0 and restored,"permanent plans")
	var old=b.export_data()
	old.run.wave=0
	old.run.rift.prize=b.roll_void_item(1)
	old.run.rift.prize.erase("perks")
	old.run.rift.prize.perk=1
	old.run.rift.erase("plan")
	old.run.erase("style")
	check(game.saves.readable(old),"legacy choice readable")
	b.restore(old)
	check(b.resume_run() and b.take_reward(2) and b.gear.back().perks==[1],"honor previously offered gear")

func advance(b,n):
	for i in n:
		b.tick(1.0/60,0,false)

func techniques():
	for k in Battle.KINDS.size():
		var b=Battle.new()
		b.rng.seed=2017
		b.team[0]=b.individual(k)
		b.primary().hidden=false
		b.primary().lv=30
		b.begin(false,true)
		b.foes.resize(2)
		var f=b.foes[0]
		var other=b.foes[1]
		for foe in b.foes:
			foe.x=b.hero.x+(110 if foe==f else 510)
			foe.y=b.FLOOR_Y
			foe.flying=false
			foe.kind=0
			foe.hp=10000
			foe.max=10000
			foe.timer=10.0
			foe.stats[4]=0
			foe.state="rest"
		b.grace=0
		b.hp=100
		var ok=false
		match k:
			30,32,33,35,36,39:
				b.grace=1
				b.mp=0
				b.cooldown.call=6
				f.hp=4000
				other.x=f.x+190
				for j in (4 if k==39 else 1):
					b.basic_hit(f,2 if k==36 else 3,50,true,1,"","",k,b.leader)
				match k:
					30,36: ok=b.chain==2
					32: ok=other.hp<10000
					33: ok=b.mp==12
					35: ok=b.cooldown.call==4
					39: ok=b.mp>=32 and b.style.charges[b.leader]==0
			31,34,38:
				other.x=f.x+95
				b.act("flare",1)
				b.skill_hit(b.shots[1] if k==31 else b.shots[0],f)
				match k:
					31: ok=f.push==820
					34: ok=other.get("bind",0)>1
					38: ok=other.hp<10000
			37:
				b.act("dash",1)
				advance(b,14)
				ok=b.style.tempo>1
			0,3,9,13:
				for i in 3:
					b.act("claw",1)
					if i<2 or k!=3:
						advance(b,16)
				if k==0:
					ok=f.get("bind",0)>0 and b.hp>100
				elif k==3:
					ok=f.get("wick",0)==3
					b.act("flare",1)
					advance(b,8)
					ok=ok and f.get("wick")==0 and b.effects.any(func(e): return e.kind=="ring")
				elif k==9:
					ok=other.hp<10000 and b.style.charges[0]==0
				else:
					ok=b.chain==5
			1,2,6,17:
				b.act("leap",0)
				advance(b,6)
				if k==6:
					f.flying=true
					f.y=b.FLOOR_Y-146
					b.step=2
					b.attack_window=.5
					b.jumps=2
				b.act("claw",1)
				if k==17:
					ok=b.shots.size()==3 and b.shots[2].v.y>0
				advance(b,7)
				if k==1:
					ok=other.hp<10000
				if k==2:
					ok=b.jumps==0 and f.hp<10000 and b.effects.any(func(e): return e.kind=="slam")
				if k==6:
					ok=b.jumps==1 and b.vy<0
			4,12,14:
				b.step=2
				b.attack_window=.5
				b.cooldown.flare=2
				b.mp=0
				b.act("claw",1)
				advance(b,4)
				if k==4:
					ok=b.mp>=16 and b.cooldown.flare<1
				elif k==12:
					ok=b.shots.any(func(s): return s.get("echo",false) and s.v.x<0)
				else:
					ok=b.mp>=29
			5,7,11:
				b.act("dash",1)
				if k==5:
					b.hurt(100)
					ok=other.hp<10000 and b.grace>=1.6
				advance(b,20)
				if k==7:
					ok=f.get("bind",0)>0
				if k==11:
					ok=b.chain==1 and f.hp<10000
			8,19:
				b.act("flare",1)
				advance(b,8)
				if k==8:
					b.hp=10
					b.act("claw",1)
					advance(b,4)
					ok=b.hp>10 and f.get("seeded",true)==false
				else:
					var data=b.export_data()
					b=Battle.new()
					b.restore(data)
					b.resume_run()
					advance(b,50)
					ok=b.slow>0 and b.chain>=2
			10:
				b.hurt(15)
				ok=f.hp<10000 and other.hp==10000
			15:
				b.energy=100
				b.act("call",1)
				b.act("claw",1)
				ok=b.style.tempo>0 and b.cooldown.claw<b.REUSE.claw*.7
			16:
				b.slow=1
				b.act("claw",1)
				ok=b.chain==2 and f.get("shatter_at",0)>0
			18:
				f.armor=1
				b.act("claw",1)
				ok=not b.armored(f) and b.energy>=18
			20,21,22,23,25,26,28,29:
				if k==22:
					f.state="warn"
				if k==26:
					f.flying=true
				if k==25:
					other.x=f.x+65
				var step=3 if k in [21,25,28] else 1
				b.basic_hit(f,step,30,k==20,1,"","",k,b.leader,450)
				match k:
					20: ok=f.get("bind")==1
					21: ok=b.hp>100
					22: ok=f.state=="rest" and b.chain==2
					25: ok=other.hp<10000
					_: ok=b.chain==2
			24,27:
				b.act("flare",1)
				advance(b,8)
				if k==24:
					ok=b.slow>1
				else:
					b.mp=0
					b.act("claw",1)
					advance(b,5)
					ok=b.mp>=24 and f.get("lit",true)==false
		check(ok,b.NAMES[k]+" "+b.Styles.hint(k))

func menus():
	game.start_journey(1,true)
	var b=game.b
	b.plans=[0,0,2,0,0]
	var idx=b.give_item(0)
	b.gear[idx].perks=[2,9]
	b.pills=4
	await shot("world")
	tap("gear")
	await shot()
	tap("detail0")
	await shot()
	tap("inscribe")
	await shot("add")
	tap("apply_plan")
	check(b.gear[idx].perks.size()==3 and b.plans[2]==1,"append via touch")
	await shot("three")
	tap("inscribe")
	await shot("full")
	check(not game.buttons.has("apply_plan"),"no preselected slot")
	tap("replace1")
	await shot("replace")
	tap("back")
	check(b.gear[idx].perks[1]==9 and b.plans[2]==1,"cancel without spending")
	await shot()
	tap("inscribe")
	await shot()
	tap("replace1")
	await shot()
	tap("apply_plan")
	var data=game.saves.read_slot(1).data
	check(data.gear[idx].perks[1]<=5 and data.gear[idx].perks[0]==2 and data.plans[2]==0,"selected overwrite saved")
	var u=b.individual(6)
	u.nickname="试试最长昵称"
	u.lv=99
	u.size=-1
	u.scale=.54
	u.boost=1
	u.bless=3
	u.halo="ff80d0"
	b.adopt(u)
	game.who=1
	game.go("team")
	await shot("forms")
	game.go("world")
	b.marks[0].size=0
	b.marks[0].bless=-1
	b.marks.append(u.duplicate(true))
	game.action("seal")
	await shot()
	tap("special_mark")
	check(game.pick==1,"special form shortcut")
	await shot("seal")

func run():
	game=load("res://main.tscn").instantiate()
	var temp=DirAccess.create_temp("styles")
	game.saves.directory=temp.get_current_dir()
	root.add_child(game)
	game.set_physics_process(false)
	gear_rules()
	rewards()
	techniques()
	await menus()
	game.queue_free()
	await process_frame
	print("STYLES FAILED" if failed else "STYLES PASS")
	quit(int(failed))
