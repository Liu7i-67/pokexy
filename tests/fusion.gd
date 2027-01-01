extends SceneTree

const Battle=preload("res://src/battle.gd")
var failed=false
var g

func _initialize():
	run.call_deferred()

func check(ok,why):
	if not ok:
		failed=true
		push_error(why)

func talents():
	var seen=[]
	for kind in Battle.KINDS.size():
		for hidden in [false,true]:
			var b=Battle.new()
			b.rng.seed=100
			var u=b.individual(kind)
			u.hidden=hidden
			u.luck=0
			b.team[0]=u
			b.begin()
			b.spawn()
			var key=b.gift(u)
			check(not key in seen and b.talent(u).contains(key),key)
			seen.append(key)
			var f=b.foes[0]
			var other=b.foes[1]
			f.x=b.hero.x+80
			other.x=f.x+50
			f.hp=1000
			f.max=1000
			f.stats[4]=0
			var initial=other.hp
			b.grace=0
			b.attributes[4]=0
			var base=b.max_hp
			var element=b.ELEMENT[kind]
			f.kind=kind
			match key:
				"护珠","琥甲","蜕尾","浮冰":
					b.energy=60
					b.cooldown.call=5
					b.cooldown.dash=1
					if key=="蜕尾":
						b.mp=0
					b.hurt(40,"",0)
					match key:
						"护珠": check(b.hp==base-20,key)
						"琥甲": check(b.hp==base-28,key)
						"蜕尾": check(b.cooldown.dash==0 and b.mp==8,key)
						"浮冰": check(b.cooldown.call==3,key)
				"拾贝","桃香","封砂","灶心":
					b.mp=0
					b.hp=10
					b.basic_hit(f,2 if key=="拾贝" else 3,82,false,1)
					match key:
						"拾贝": check(b.mp==16,key)
						"桃香": check(b.hp>10,key)
						"封砂": check(f.get("bind",0)==1.2,key)
						"灶心": check(f.hp==875,key)
				"深潜","逐日":
					b.act("dash",1)
					b.hurt(10)
					check(b.grace==2 if key=="深潜" else b.style.tempo==5,key)
				"灯信","蜂拥":
					b.adopt(b.individual(0))
					b.mp=0
					b.act("call",1)
					check(b.mp>=25 if key=="灯信" else b.style.tempo==4,key)
				"星芒":
					b.frenzy=1
					b.strike(f,100,false)
					check(f.hp==837,key)
				"长明":
					b.energy=100
					b.act("call",1)
					check(b.frenzy==7,key)
				"追沙":
					b.cooldown.flare=2
					b.act("dash",1)
					check(b.cooldown.flare==1,key)
				"采蜜":
					b.cooldown.call=5
					b.strike(f,2000,true)
					check(b.cooldown.call==2,key)
				"花期":
					b.cooldown.call=5
					b.spawn()
					check(b.cooldown.call==0,key)
				"扬帆","冰心","天枢":
					b.cooldown.call=5
					u.move=11
					b.act("flare",1)
					var s=b.shots[0]
					s.element=element
					b.skill_hit(s,f)
					match key:
						"扬帆": check(b.energy==9,key)
						"冰心": check(f.hp==1000-roundi(s.power*1.35),key)
						"天枢": check(b.cooldown.call==0,key)
				"新芽","夜行","花雨","春神","莲心":
					b.hp=10
					if key=="春神":
						b.spawn()
					elif key in ["花雨","莲心"]:
						u.move=10
						b.act("flare",1)
					else:
						f.hp=50
						b.strike(f,100,false)
					check(b.hp>10 and (key!="夜行" or b.hp==14) and (key!="莲心" or b.grace==2),key)
				"岩壁","山魂","瓦盾","厚脂","沙甲","寒壁","炉心","铜甲":
					b.cooldown.flare=3
					if key=="炉心":
						# Isolate talent energy from the close-range quill counter.
						for enemy in b.foes:
							enemy.x=b.hero.x+500
					b.hurt(40,"冰" if key=="厚脂" else "",0)
					match key:
						"岩壁": check(b.hp==base-33,key)
						"山魂": check(b.hp==base-20 and b.mp==b.max_mp-20,key)
						"瓦盾","厚脂": check(b.hp==base-20,key)
						"沙甲": check(b.slow==2,key)
						"寒壁": check(f.get("bind")==1.5,key)
						"炉心": check(b.energy==30 and b.cooldown.flare==0,key)
						"铜甲": check(f.hp==960,key)
				"心火","沧浪","雷狱","天游":
					u.move=11
					b.act("flare",1)
					check(b.shots[0].element==b.CONVERT[key] and b.MOVES[11][1]=="土",key)
					if key=="心火":
						b.strike(f,100,false)
						check(f.hp==875,key)
					if key=="沧浪":
						check(b.mp==b.max_mp-13,key)
					if key=="雷狱":
						check(b.shots[0].chain_power==2*roundi(b.attributes[3]*.78),key)
					if key=="天游":
						b.foes.clear()
						b.phase=b.Phase.ROAD
						for s in b.shots:
							s.p.x=b.width
						b.tick(.01,0,false)
						check(b.shots.size()==3 and b.shots.all(func(s):return s.returning),key)
				"乘风":
					b.act("flare",1)
					var middle=b.shots[1]
					var power=middle.power
					middle.p.x=b.width
					middle.start_x=b.width
					b.tick(.01,0,false)
					check(middle.returning and middle.power==power,key)
				"暖羽","雷震","追云","踏雪":
					b.hp=10
					b.cooldown.call=5
					if key=="追云":
						b.jumps=2
						b.act("leap",0)
					b.act("dash",1)
					b.hurt(100)
					match key:
						"暖羽": check(b.hp>10,key)
						"雷震": check(b.cooldown.call==0 and b.energy==100,key)
						"追云": check(b.jumps==3 and b.cooldown.dash<1,key)
						"踏雪": check(b.slow==1,key)
				"快剪","地脉","轻羽","炭火":
					f.stats[4]=60 if key=="快剪" else 0
					b.basic_hit(f,3,82,key=="轻羽",1)
					match key:
						"快剪": check(f.hp==900,key)
						"地脉": check(b.grace==.6,key)
						"轻羽": check(f.hp==865,key)
						"炭火": check(other.hp<initial,key)
				"金身":
					b.spawn()
					check(b.grace>4,key)
				"长生":
					u.lv=30
					b.begin(false,true)
					b.grace=0
					b.hurt(9999)
					check(b.revived and not b.ended,key)
					var restored=Battle.new()
					restored.restore(b.export_data())
					check(restored.resume_run() and restored.revived,"revive persists")
					restored.grace=0
					restored.hurt(9999)
					check(restored.ended,"no second revive")
				"蓄露": check(b.cost()==17,key)
				"叶伞","余温","吞炭","泼墨","菌衣","厚土":
					b.mp=0
					b.jumps=1
					if key=="菌衣":
						b.hp=roundi(base*.4)
					var health=b.hp
					b.hurt(40,"火" if key=="吞炭" else "",0)
					match key:
						"叶伞": check(b.hp==health-28,key)
						"余温": check(b.mp==15,key)
						"吞炭": check(b.hp==health-20 and b.energy==20,key)
						"泼墨": check(f.get("bind")==1,key)
						"菌衣": check(b.hp==health-30,key)
						"厚土": check(is_equal_approx(b.grace,1.28),key)
				"燕返":
					b.act("dash",1)
					b.hurt(10)
					check(b.cooldown.dash==0 and b.perfect,key)
				"墨池","夜灯":
					b.mp=0
					b.energy=0
					b.spawn()
					check(b.mp==35 if key=="墨池" else b.energy==20,key)
				"共生","筑堤":
					b.adopt(b.individual(3))
					b.hp=5
					b.act("call",1)
					check(b.hp>5 if key=="共生" else b.grace==3,key)
				"凝光":
					b.act("flare",1)
					check(b.energy==35,key)
				"寻宝","探穴":
					b.cooldown.dash=1
					b.basic_hit(f,1 if key=="寻宝" else 3,20,false,1)
					check(b.energy==11 if key=="寻宝" else b.cooldown.dash==0,key)
				"秋收","破财","穿云","凿冰","蓄电","过载":
					b.mp=0
					f.flying=true
					if key=="秋收":
						f.hp=10
					if key=="蓄电":
						f.kind=4
					b.strike(f,100,false)
					match key:
						"秋收": check(b.mp==34,key)
						"破财": check(f.hp==840,key)
						"穿云": check(f.hp==865,key)
						"凿冰": check(f.hp==880,key)
						"蓄电": check(b.mp==14,key)
						"过载": check(f.hp==855,key)
				_:
					b.mp=0
					b.cooldown.call=2
					b.cooldown.dash=2
					b.cooldown.flare=2
					if key=="月华":
						b.slow=1
					if key=="流金":
						f.hp=350
					if key=="丹霞":
						f.hp=1
					if key=="鸣雷":
						f.kind=4
					if key=="甲壳":
						f.armor=1
					b.strike(f,100,false,element)
					match key:
						"轻蹄": check(b.cooldown.dash<2,key)
						"长歌": check(b.cooldown.call<2,key)
						"流沙": check(b.cooldown.flare<2,key)
						"余烬": check(f.hp==882,key)
						"泉涌": check(b.mp==8,key)
						"雷嗅","丹霞": check(other.hp<initial,key)
						"月华": check(f.hp==850,key)
						"流金": check(f.hp==150,key)
						"鸣雷": check(b.energy==18,key)
						"甲壳": check(f.hp==913,key)
						_: check(false,key+" untested")
	check(seen.size()==80,"all talents")

func swapped_projectile():
	var b=Battle.new()
	b.adopt(b.individual(1))
	b.team[1].hidden=false
	b.leader=1
	b.assist=0
	b.begin()
	b.spawn()
	b.act("claw",1)
	var s=b.shots[0]
	b.swap_roles()
	var f=b.foes[0]
	f.x=s.p.x+10
	f.y=s.p.y+72
	f.stats[4]=0
	f.hp=500
	b.hp=10
	b.tick(.01,0,false)
	check(b.hp>10 and f.hp<500,"leech follows original shooter after swap")

func fusion():
	var sizes=[]
	var b=Battle.new()
	b.adopt(b.individual(0))
	var old=b.export_data()
	old.erase("fusion_stones")
	b.fusion_stones=4
	b.restore(old)
	check(b.fusion_stones==0 and b.fuse(0,1)==-1 and b.fuse(0,0)==-1,"legacy and invalid inputs")
	var reward=b.stone_yield(b.team[1],true)
	check(b.release_unit(1) and b.fusion_stones==reward and not b.release_unit(0) and b.fusion_stones==reward,"release once")
	b.adopt(b.individual(3))
	for u in b.team:
		u.size=0
		u.bless=-1
	b.coins=99
	b.fusion_stones=2
	check(b.fuse(0,1)==-1 and b.fusion_stones==2,"not enough coins")
	b.coins=100
	check(b.fuse(0,1)==0 and b.coins==0 and b.fusion_stones==0 and b.assist==-1,"normal cost")
	var outcomes={}
	for n in 96:
		b=Battle.new()
		b.rng.seed=n*51+1
		b.adopt(b.individual(3))
		b.adopt(b.individual(4))
		b.coins=300
		b.fusion_stones=5
		var u=b.team[1]
		var v=b.team[0]
		u.size=1
		u.scale=1.3
		u.boost=0
		u.bless=-1
		u.iv=[1,1,1,1,1]
		v.size=-1 if n>0 else 0
		v.scale=.7
		v.boost=1
		v.bless=3
		v.halo="123456"
		v.hidden=true
		v.iv=[10,10,10,10,10]
		v.lv=19
		v.xp=12
		v.learned=[15]
		b.rename_unit(1,"  灯芯  ")
		b.equip(0,b.give_item(0))
		b.equip(1,b.give_item(4))
		b.equip(2,b.give_item(8))
		var before=b.export_data()
		check(b.fuse(1,0)==-1 and b.export_data()==before,"insufficient stones atomic")
		b.fusion_stones=6
		check(b.fuse(1,0)==0 and b.coins==0 and b.fusion_stones==0,"special price")
		check(b.leader==0 and b.assist==-1 and b.team.size()==2 and b.gear[0].owner==-1 and b.gear[1].owner==0 and b.gear[2].owner==1,"remap")
		check(u.lv==19 and u.xp==12 and u.hidden and u.bless==3 and u.halo=="123456" and b.display_name(u)=="灯芯" and u.learned==[15],"inherit")
		check((u.size==1 and u.scale==1.3 and u.boost==0) or (n>0 and u.size==-1 and u.scale==.7 and u.boost==1),"body stays paired")
		if n==0:
			check(b.form(u)=="巨灵圣","independent blessing")
		sizes.append(u.size)
		check(u.iv.all(func(x):return x in [1,10]),"only parental IVs")
		outcomes[str(u.iv)]=true
	check(1 in sizes and -1 in sizes and outcomes.size()>20,"independent rolls")

func shot(file):
	g.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/015-"+file+".png")

func tap(key):
	check(g.buttons.has(key),"missing "+key)
	if g.buttons.has(key):
		g.pointer(0,g.buttons[key].get_center()+Vector2(0,g.offset_y),true)

func run():
	talents()
	swapped_projectile()
	fusion()
	g=load("res://main.tscn").instantiate()
	var temp=DirAccess.create_temp("fusion")
	g.saves.directory=temp.get_current_dir()
	root.add_child(g)
	await shot("title")
	check(g.buttons.has("author") and g.title_menu.HISTORY[0][0]==g.title_menu.updates.version,"title links")
	tap("history")
	await shot("history")
	tap("older")
	await shot("older")
	for i in range(2,g.title_menu.history_pages()):
		tap("older")
		await shot("oldest")
	check(not g.buttons.has("older") and g.title_menu.history_page==g.title_menu.history_pages()-1,"last page")
	tap("back")
	g.action("new_game")
	g.action("save1")
	g.quiet=true
	var b=g.b
	b.adopt(b.individual(3))
	b.coins=450
	b.fusion_stones=8
	b.team[0].size=1
	b.team[0].scale=1.25
	b.team[0].boost=4
	b.team[1].bless=2
	b.team[1].halo="ffe488"
	b.team[1].size=0
	b.team[1].hidden=true
	b.team[1].lv=42
	g.action("team")
	await shot("team")
	tap("rename")
	await shot("nickname")
	g.name_input.text="枫溪第一盏灯"
	tap("rename_yes")
	check(b.display_name(b.primary())=="枫溪第一盏灯","renamed")
	g.action("back")
	await shot("world")
	tap("fusion")
	await shot("base")
	tap("base0")
	await shot("pick")
	tap("material1")
	await shot("fusion")
	tap("fuse")
	await shot("confirm")
	g.result_delay=0
	tap("fuse_yes")
	g.until=0
	await shot("merged")
	var saved=g.saves.read_slot(1).data
	var live=b.export_data()
	check(saved.play_seconds<=live.play_seconds or is_equal_approx(saved.play_seconds,live.play_seconds),"play time advances after save")
	live.play_seconds=saved.play_seconds
	check(b.team.size()==1 and b.primary().lv==42 and saved==live,"save after fusion")
	b.give_item(0)
	tap("gear")
	await shot("gear")
	tap("smith0")
	check(g.mode=="upgrade_gear","direct upgrade")
	g.action("back")
	g.action("back")
	g.action("supply")
	await shot("supply")
	g.action("lottery")
	await shot("pool")
	g.prizes=[{"type":"coin","count":20},{"type":"fusion"}]
	g.show_pool=false
	g.spin_start=-5
	await shot("prizes")
	b.rename_unit(0," ")
	check(b.display_name(b.primary())=="焰灵","clear nickname")
	g.queue_free()
	await process_frame
	print("FUSION FAILED" if failed else "80 TALENTS AND FUSION PASS")
	quit(int(failed))
