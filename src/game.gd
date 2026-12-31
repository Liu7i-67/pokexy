extends Control

const Battle = preload("res://src/battle.gd")
const FONT = preload("res://art/ZCOOLKuaiLe-Regular.ttf")
const SAVE = "user://journey.cfg"
const GOLD = Color("ffdb80")
const INK = Color("152337")
const PAPER = Color("fff5d5")
const KEYS = {KEY_J:"claw",KEY_K:"leap",KEY_SPACE:"leap",KEY_L:"dash",KEY_SHIFT:"dash",KEY_U:"flare",KEY_I:"call"}
const LABELS = {"claw":"普攻","leap":"跳跃","dash":"闪避","flare":"炎弹","call":"召唤"}
var b = Battle.new()
var textures := {}
var sounds := {}
var channels := []
var audio_id := 0
var quiet := false
var mode := "play"
var touch := {}
var held := {}
var clock := 0.0
var W := 1440.0
var H := 810.0
var inset := 0.0
var offset_y := 0.0
var stick := Vector2.ZERO
var joystick := Vector2.ZERO
var controls := {}
var buttons := {}
var result_delay := 0.0

func _ready():
	for key in ["valley","gate","moon","garden","ember","portrait","poses","tails","bud","dusk","warden","icon","coin","leaf","dash","claw","leap","flare","call"]:
		textures[key] = load("res://art/"+key+".png")
	for key in ["tap","hit","slash","roar","jump","fire","coin","hurt"]:
		sounds[key] = load("res://sound/"+key+".wav")
	for i in 10:
		var player = AudioStreamPlayer.new()
		add_child(player)
		player.volume_db = -6
		channels.append(player)
	b.cue.connect(sound)
	b.settled.connect(finish)
	resized.connect(layout)
	layout()
	get_tree().quit_on_go_back = false
	var cfg = ConfigFile.new()
	if cfg.load(SAVE)==OK:
		for key in ["coins","level","partner","collected","stage","unlocked","cleared"]:
			b.set(key,cfg.get_value("game",key,b.get(key)))
		quiet = cfg.get_value("game","quiet",false)
	b.begin()

func save_game():
	var cfg = ConfigFile.new()
	for key in ["coins","level","partner","collected","stage","unlocked","cleared"]:
		cfg.set_value("game",key,b.get(key))
	cfg.set_value("game","quiet",quiet)
	cfg.save(SAVE)

func sound(key):
	if quiet:
		return
	var channel = channels[audio_id]
	channel.stream = sounds[key]
	channel.pitch_scale = randf_range(0.92,1.08)
	channel.play()
	audio_id = (audio_id+1)%channels.size()

func layout():
	W = size.x
	H = size.y
	offset_y = (H-810)/2
	inset = maxf(0,(W-1980)/2)
	if OS.has_feature("mobile"):
		var safe = DisplayServer.get_display_safe_area()
		var full = DisplayServer.screen_get_size()
		if full.x>0 and safe.size.x>0:
			inset = maxf(inset,maxf(safe.position.x,full.x-safe.end.x)*W/full.x)
	b.hero.x *= W/b.width
	for f in b.foes:
		f.x *= W/b.width
	b.width = W
	stick = Vector2(inset+173,658)
	var edge = W-inset
	controls = {"claw":Vector3(edge-123,704,91),"leap":Vector3(edge-293,717,68),
		"dash":Vector3(edge-271,570,64),"flare":Vector3(edge-118,548,63),"call":Vector3(edge-421,642,61)}
	clear_input()

func clear_input():
	touch.clear()
	held.clear()
	joystick = Vector2.ZERO

func finish(won):
	mode = "win" if won else "loss"
	result_delay = 0.42
	clear_input()
	save_game()

func toggle_pause():
	if mode=="guide":
		mode="play"
	elif mode=="play":
		mode="pause"
		save_game()
	elif mode=="pause":
		mode="play"
	clear_input()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		toggle_pause()
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_node_ready() and mode=="play" and not b.ready:
			toggle_pause()
		clear_input()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		save_game()

func axis():
	var key = int(held.has(KEY_D) or held.has(KEY_RIGHT))-int(held.has(KEY_A) or held.has(KEY_LEFT))
	if key:
		return float(key)
	return clampf(joystick.x/40,-1,1) if absf(joystick.x)>8 else 0.0

func _input(event):
	if event is InputEventKey and not event.echo:
		if event.pressed:
			if event.keycode in [KEY_ESCAPE,KEY_P]:
				toggle_pause()
			elif mode!="play":
				if event.keycode in [KEY_ENTER,KEY_SPACE] and result_delay<=0:
					action("main")
			else:
				held[event.keycode] = true
				if KEYS.has(event.keycode):
					b.act(KEYS[event.keycode],axis())
		else:
			held.erase(event.keycode)
	if event is InputEventScreenTouch:
		pointer(event.index,event.position,event.pressed and not event.canceled)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		pointer(-1,event.position,event.pressed)
	elif event is InputEventScreenDrag:
		drag(event.index,event.position)
	elif event is InputEventMouseMotion:
		drag(-1,event.position)

func drag(id, pos):
	if touch.get(id)=="stick":
		joystick = (pos-Vector2(0,offset_y)-stick).limit_length(64)

func pointer(id,pos,down):
	if not down:
		if touch.get(id)=="stick":
			joystick = Vector2.ZERO
		touch.erase(id)
		return
	var pt = pos-Vector2(0,offset_y)
	if mode!="play":
		if result_delay <= 0:
			for key in buttons:
				if buttons[key].has_point(pt):
					action(key)
					return
		return
	if pt.distance_to(Vector2(inset+88,76))<68:
		sound("tap")
		clear_input()
		save_game()
		mode="guide"
		return
	if pt.distance_to(Vector2(W-73-inset,68))<55:
		sound("tap")
		toggle_pause()
		return
	if pt.x < inset+374 and pt.y>438 and not touch.values().has("stick"):
		touch[id]="stick"
		drag(id,pos)
		return
	for key in controls:
		var c = controls[key]
		if pt.distance_to(Vector2(c.x,c.y)) <= c.z+8:
			touch[id]=key
			b.act(key,axis())
			return

func action(key):
	sound("tap")
	if key=="main":
		if mode in ["pause","guide"]:
			toggle_pause()
		else:
			if mode=="win":
				b.stage = (b.stage+1)%3
			mode="play"
			b.begin()
	elif key=="upgrade":
		b.upgrade()
	elif key=="audio":
		quiet = not quiet
	elif key.begins_with("pet"):
		b.partner = int(key.right(1))
	elif key.begins_with("map"):
		b.stage = int(key.right(1))
		mode="play"
		clear_input()
		b.begin()
	save_game()

func _physics_process(dt):
	result_delay = maxf(0,result_delay-dt)
	if mode=="play":
		clock += dt
		b.tick(dt,axis(),held.has(KEY_J) or touch.values().has("claw"))
	queue_redraw()

# Drawing coordinates are relative to the center 810 units of the viewport.
func transform(pos=Vector2.ZERO,angle=0.0,scale_by=Vector2.ONE):
	draw_set_transform(pos+Vector2(0,offset_y),angle,scale_by)

func pic(key, center, dims, tint=Color.WHITE):
	draw_texture_rect(textures[key],Rect2(center-dims/2,dims),false,tint)

func label(txt, pos, px=26, col=PAPER, outline=5, border=INK):
	var p = (pos+Vector2(-FONT.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2,FONT.get_ascent(px)-FONT.get_height(px)/2)).round()
	if outline>0:
		draw_string_outline(FONT,p,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,outline,border)
	draw_string(FONT,p,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func box(area:Rect2,fill:Color,edge:Color=Color.TRANSPARENT,line=0,radius=15):
	var style = StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(line)
	style.set_corner_radius_all(radius)
	draw_style_box(style,area)

func disk(pos,radius,fill,edge=Color.TRANSPARENT,line=0):
	draw_circle(pos,radius,fill,true,-1,true)
	if line>0:
		draw_arc(pos,radius,0,TAU,64,edge,line,true)

func bar(pos,w,h,ratio,base,shine):
	box(Rect2(pos,Vector2(w,h)),Color("101c2b"),Color("f6c474"),2,h/2)
	var length = (w-8)*clampf(ratio,0,1)
	if length>2:
		box(Rect2(pos+Vector2(4,4),Vector2(length,h-8)),base,Color.TRANSPARENT,0,h/2)
		box(Rect2(pos+Vector2(5,5),Vector2(length-2,(h-8)*0.38)),shine,Color.TRANSPARENT,0,h/3)

func _draw():
	draw_rect(Rect2(0,0,W,H),Color("10263b"))
	transform()
	var cam = (b.hero.x/W-0.5)*-92
	var shake = Vector2(sin(clock*105),cos(clock*133))*b.shake
	var tint = [Color.WHITE,Color("ffcfad"),Color("8aabed")][b.stage]
	var bg_size = Vector2(maxf(W+130,2100),H)
	pic(["valley","gate","moon"][b.stage],Vector2(W/2+cam,405)+shake,bg_size)
	draw_rect(Rect2(0,753,W,H),Color("0c2236"))
	pic("garden",Vector2(W/2+cam*0.33,359)+shake,Vector2(bg_size.x,810),tint)
	for i in 23:
		var x = fposmod(i*375.31-clock*(38+i)+55*sin(clock+i),W+80)-40
		var y = fposmod(156*i+clock*(35+i),690)-80
		transform(Vector2(x,y),i+clock*1.9)
		pic("leaf",Vector2.ZERO,Vector2(11+i%5*4,9+i%5*3),Color(1,1,1,.87))
	transform()
	for trap in b.traps:
		var pos = Vector2(trap.x,b.FLOOR_Y)
		var hot = Color("ff5333") if b.stage==1 else Color("bc88ff")
		box(Rect2(pos-Vector2(80,16),Vector2(160,24)),Color(hot,.75),PAPER,2)
		var amount = clampf(1-trap.time,0,1)
		if trap.time>0:
			draw_arc(pos-Vector2(0,35),19,-PI/2,-PI/2+TAU*amount,40,GOLD,6,true)
			draw_line(pos-Vector2(0,56),pos-Vector2(0,455),Color(hot,.48),4)
		else:
			var start = pos-Vector2(0,595)
			draw_line(start,pos,Color(hot,.6),152)
			draw_line(start,pos,hot,103)
			draw_line(start,pos,PAPER,54)
	for f in b.foes:
		if f.state=="warn":
			var wide = f.kind==2 and f.turn%2==0
			var length = 730 if wide else (495 if f.kind==2 else 208)
			var left = f.x-length/2 if wide else f.x+minf(0,f.dir*length)
			if f.kind!=1:
				box(Rect2(left,493,length,22),Color("f3422ac6"),Color("ffdd81"),2,10)
			label("!",Vector2(f.x,f.y-[171,162,288][f.kind]),46,Color("ff4a31"),8,Color("fff0ae"))
	for fx in b.effects:
		if fx.kind=="ghost":
			draw_hero(fx.p,fx.angle,15,Color(1,.68,.3,fx.ttl*2.4))
	for f in b.foes:
		enemy(f,shake)
	player(shake)
	for s in b.shots:
		var point: Vector2 = s.p
		if s.good:
			# Let the projectile leave the lantern, then rejoin its simulated trajectory.
			var age = 2.6-s.life
			var muzzle = s.muzzle+s.v*age*0.40
			point = muzzle.lerp(s.p,smoothstep(0.04,0.29,age))
		transform(point,s.v.angle())
		var color = Color("ff6026") if s.good else Color("af68ff")
		var radius = 29 if s.good else 19
		for i in range(7,-1,-1):
			disk(Vector2(-i*radius*0.45,0),radius*(1-i*.1),Color(color,1-i*.12))
		disk(Vector2.ZERO,radius*.72,PAPER,GOLD,3)
		transform()
	for fx in b.effects:
		draw_effect(fx)
	hud()
	if mode=="guide":
		guide()
	elif mode!="play":
		overlay()

func spirit(key,feet,height,dir,angle=0.0,tint=Color.WHITE,squash=1.0):
	transform(feet,angle,Vector2(dir/squash,squash))
	pic(key,Vector2(0,-height*.45),Vector2(height*1.1,height),tint)
	transform()

func shadow(x,scale_by):
	transform(Vector2(x,509),0,Vector2(scale_by,0.21*scale_by))
	disk(Vector2.ZERO,76,Color(0.16,0.1,0.19,0.32))
	disk(Vector2.ZERO,57,Color(0.16,0.1,0.19,0.18))
	transform()

func enemy(f,shake):
	var h = [137,144,264][f.kind]
	var pos = Vector2(f.x,f.y)+shake
	shadow(f.x,h/170.0)
	var bob = sin(clock*4+f.seed)
	if f.kind==1:
		pos.y += bob*12
	elif f.state=="walk" and not b.ready:
		pos.y -= absf(sin(clock*7+f.seed))*12
	var squash = 0.87 if f.state=="warn" else 1.0+bob*.023
	if f.hurt>0:
		pos.x+=sin(f.hurt*64)*6
	spirit(b.KINDS[f.kind],pos,h,f.dir,0.12*f.dir if f.state=="charge" else 0.0,Color(1.8,1.35,1.35) if f.hurt>0.11 else Color.WHITE,squash)
	if f.kind!=2 and f.state!="warn":
		bar(pos+Vector2(-47,-h-12),94,15,float(f.hp)/f.max,Color("ec4646"),Color("ff9c70"))
	elif f.kind==2:
		bar(Vector2(W/2-230,115),460,27,float(f.hp)/f.max,Color("ba2741"),Color("ff6955"))
		label("玄岩王",Vector2(W/2,127),22)

func hero_pose() -> int:
	if b.dash>0:
		return 15
	if b.recoil>0:
		return 16
	if b.cooldown.call>8.75:
		return 18
	if b.cooldown.flare>2.85:
		return 17
	if b.swing>0:
		return 19+4*(b.step-1)+clampi(int((0.2-b.swing)*20),0,3)
	if b.jumps>0:
		return 13 if b.vy<0 else 14
	if b.moving:
		return 5+int(clock*18)%8
	return 4 if fmod(clock,3.7)>3.57 else int(clock*4)%4

func lit_rings() -> int:
	return clampi(floori(b.mp/25.0),0,4)

func draw_hero(pos:Vector2,dir:float,frame:int,tint:Color):
	var pixel_scale = 0.91
	var tail_angle = sin(clock*3.9)*0.054
	if frame==15:
		tail_angle=-0.37
	elif frame>=19:
		tail_angle=0.13*sin(PI*b.swing/0.2)
	elif frame in [13,14]:
		tail_angle=-0.22 if frame==13 else 0.14
	elif frame>=5 and frame<=12:
		tail_angle=-0.17+sin(clock*14)*0.065
	var size_by = Vector2(dir*pixel_scale,pixel_scale)
	var anchor = Vector2(-23,-34)
	transform(pos+size_by*anchor,tail_angle*dir,size_by)
	var rings = lit_rings()
	draw_texture_rect_region(textures.tails,Rect2(Vector2(-150,-166)-anchor,Vector2(160,176)),
		Rect2(rings*320,0,320,352),tint)
	if rings>0 and tint.a>.75:
		var wick = Vector2(-112,-123)-anchor
		disk(wick,27+sin(clock*9)*3,Color(1,.6,.03,.038*rings))
		for i in 3:
			var progress = fmod(clock*1.25+float(i)/3,1.0)
			var spark = wick+Vector2(-4+sin(progress*6+i)*10,-10-progress*41)
			disk(spark,3.8*(1-progress),Color(1,.88,.27,1-progress))
	transform(pos,0,size_by)
	var source = Rect2((frame%5)*500,floori(frame/5.0)*320,500,320)
	draw_texture_rect_region(textures.poses,Rect2(-150,-228,400,256),source,tint)
	transform()

func player(shake):
	var pos = b.hero+shake
	shadow(pos.x,1)
	var frame = hero_pose()
	if b.grace>0.8:
		disk(pos-Vector2(0,82),113,Color(0.25,.83,1,.17),Color("89fafa"),5)
	var dim = b.grace>0 and b.grace<.8 and sin(clock*32)>0
	draw_hero(pos,b.face,frame,Color(1,1,1,.62) if dim else Color.WHITE)
	if frame>=19:
		transform(pos-Vector2(0,71),0,Vector2(b.face,1 if b.step!=2 else -1))
		var radius = 178 if b.step==3 else 148
		var end = lerpf(-.98,.74,1-b.swing/.2)
		for i in 16:
			var a = end-i*.088
			var power = 1-i/16.0
			draw_arc(Vector2.ZERO,radius,a-.092,a+.012,6,Color(1,.29,.06,.78*power),30*power,true)
			draw_arc(Vector2.ZERO,radius+3,a-.092,a+.012,6,Color(1,.98,.62,power),14*power,true)
		transform()

func draw_effect(fx):
	var t = 1-fx.ttl/fx.duration
	var pos = fx.p
	var fade = minf(1,fx.ttl*5)
	match fx.kind:
		"label","crit","hurt":
			var col = {"label":PAPER,"crit":GOLD,"hurt":Color("ff6754")}[fx.kind]
			label(fx.data,pos-Vector2(0,t*73),44 if fx.kind=="crit" else 33,Color(col,fade),7,Color(INK,fade))
		"spark":
			for i in 9:
				var dir = Vector2.RIGHT.rotated(i*.698)
				draw_line(pos+dir*t*83,pos+dir*(t*69+32),Color(1,.88,.36,1-t),10*(1-t),true)
		"jump","slam":
			transform(pos,0,Vector2(1,.21))
			draw_arc(Vector2.ZERO,32+t*(340 if fx.kind=="slam" else 89),0,TAU,60,Color(1,.9,.67,1-t),12,true)
			transform()
		"loot":
			var at = pos.lerp(Vector2(W-295-inset,67),t*t)
			pic("coin",at,Vector2(38,38))
			label("+"+fx.data,at+Vector2(39,0),27,GOLD)
		"notice":
			label(fx.data,pos,32,GOLD,7)
		"ally":
			spirit(b.KINDS[fx.data],pos-Vector2(0,t*45),122,1,0,Color(1,1,1,fade))
			draw_arc(pos,70+t*300,0,TAU,72,Color(.75,.64,1,1-t),7,true)


func hud():
	var left = inset+88
	var edge = W-inset
	box(Rect2(left,28,311,95),Color("172b3beb"),Color("bd8248"),3,25)
	label("焰  灵",Vector2(left+111,45),26,GOLD)
	label("Lv."+str(b.level),Vector2(left+248,45),23)
	bar(Vector2(left+27,61),266,29,float(b.hp)/b.max_hp,Color("e63936"),Color("ff8563"))
	bar(Vector2(left+27,92),245,21,b.mp/100,Color("2483d0"),Color("66dffa"))
	label("%d / %d"%[b.hp,b.max_hp],Vector2(left+172,75),21,Color.WHITE,4)
	label("%d / 100"%int(b.mp),Vector2(left+160,102),17,Color.WHITE,3)
	disk(Vector2(left,76),61,INK,INK,8)
	disk(Vector2(left,76),60,Color("af3823"),GOLD,4)
	disk(Vector2(left,76),53,Color("ff9e29"),Color("ffe596"),2)
	pic("portrait",Vector2(left,78),Vector2(116,116))
	var center = W/2
	box(Rect2(center-163,23,326,72),Color("183344e3"),Color("f1c891"),3,36)
	for side in [-1,1]:
		transform(Vector2(center+side*145,59),PI/4)
		draw_rect(Rect2(-5,-5,10,10),GOLD)
	transform()
	label("%d - %d   "%[b.stage+1,b.wave+1]+b.CHAPTERS[b.stage],Vector2(center,58),31,PAPER,4)
	box(Rect2(edge-324,40,173,58),Color("172b3beb"),Color("f3bf78"),3,29)
	pic("coin",Vector2(edge-298,68),Vector2(55,55))
	label(str(b.coins),Vector2(edge-221,68),32,GOLD,4)
	disk(Vector2(edge-73,68),41,INK,GOLD,3)
	for side in [-1,1]:
		box(Rect2(edge-79+side*10,50,12,36),PAPER,Color.TRANSPARENT,0,4)
	if b.combo>0 and b.chain>=2:
		label(str(b.chain)+" 连击",Vector2(inset+153,196),44,GOLD,8,Color("813321"))
	disk(stick,113,Color("12213379"),Color("ffdfa0ca"),4)
	disk(stick,99,Color("23455838"),Color("fff4bf72"),2)
	for side in [-1,1]:
		transform(stick,0,Vector2(side,1))
		draw_colored_polygon(PackedVector2Array([Vector2(94,0),Vector2(68,-19),Vector2(68,19)]),PAPER)
	transform()
	var knob = stick+joystick
	if not touch.values().has("stick"):
		knob.x += axis()*52
	disk(knob+Vector2(0,6),54,Color("14202e94"))
	disk(knob,53,Color("45667ade"),GOLD,4)
	disk(knob,45,Color("27455ced"),Color("8bb0baca"),2)
	draw_arc(knob,38,3.67,5.52,32,Color("b9e2e88c"),5,true)
	for key in controls:
		var c = controls[key]
		var pt = Vector2(c.x,c.y)
		var rad = c.z*(0.91 if touch.values().has(key) else 1.0)
		pic(key,pt,Vector2.ONE*rad*2)
		if key=="call" and b.partner>=0:
			pic(b.KINDS[b.partner],pt,Vector2(rad*1.55,rad*1.41))
		var cd = b.cooldown.get(key,0.0)
		if key=="call" and b.partner<0 or key=="flare" and b.mp<25:
			disk(pt,rad*.81,Color("0d183184"))
		elif cd>0 and key not in ["claw","leap"]:
			disk(pt,rad*.81,Color("0d1831af"))
			draw_arc(pt,rad*.76,-PI/2,-PI/2+TAU*(1-cd/b.REUSE[key]),56,GOLD,4,true)
			label("%.1f"%cd,pt,30)
		label(LABELS[key],pt+Vector2(0,rad*.78),26 if key=="claw" else 22,Color.WHITE,6)
	if b.ready:
		label("滑动摇杆移动    长按普攻连击",Vector2(center,697),26,PAPER,6)
		label("点左上头像查看灵兽志",Vector2(center,736),22,GOLD,4)

func menu_button(key,txt,area:Rect2,active=true,bright=false,px=27):
	var bg = Color("f4ab43") if bright else Color("29495e")
	if not active:
		bg = Color("263545")
	box(area,bg,GOLD if active else Color("506171"),3,18)
	label(txt,area.get_center(),px,INK if bright else (PAPER if active else Color("95a7b5")),0)
	if active:
		buttons[key]=area

func guide():
	buttons.clear()
	var cx = W/2
	draw_rect(Rect2(0,-offset_y,W,H),Color("0b182aaa"))
	box(Rect2(cx-500,106,1000,598),Color("14293bfc"),GOLD,4,34)
	box(Rect2(cx-488,118,976,574),Color.TRANSPARENT,Color("805c45"),2,25)
	label("灵 兽 志",Vector2(cx,171),38,GOLD)
	var portrait = Vector2(cx-262,385)
	disk(portrait,167,Color("235062"),Color("4c7984"),3)
	disk(portrait,148,Color("2b626f"),Color("367883"),2)
	pic("ember",portrait+Vector2(0,4),Vector2(424,318))
	label("焰灵",Vector2(cx+10,276),47,PAPER,0)
	label("灯尾狸    火系",Vector2(cx+258,280),30,GOLD,0)
	draw_line(Vector2(cx-36,323),Vector2(cx+411,323),Color("886645"),2)
	var lines=["枫溪的灯尾狸会收集快熄灭的火星。","入夜后，它用尾火为山路上的旅人","点灯。遇敌时，尾火会跃入杖头。"]
	for i in lines.size():
		draw_string(FONT,Vector2(cx-38,378+42*i),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,25,PAPER)
	draw_string(FONT,Vector2(cx-38,534),"每亮一圈尾纹，就能发射一枚炎弹。",HORIZONTAL_ALIGNMENT_LEFT,-1,25,GOLD)
	menu_button("main","返回战斗",Rect2(cx-156,589,312,70),true,true,30)

func overlay():
	buttons.clear()
	var cx = W/2
	draw_rect(Rect2(0,-offset_y,W,H),Color("0b182aa0"))
	box(Rect2(cx-435,54,870,702),Color("14293bfc"),GOLD,4,35)
	box(Rect2(cx-422,67,844,676),Color.TRANSPARENT,Color("805c45"),2,26)
	var title = "暂停冒险"
	var caption = "点击已解锁的关卡可重新挑战"
	var main = "继续战斗"
	if mode=="win":
		title = "灵山通关" if b.stage==2 else "挑战成功"
		caption = "本关获得  "+str(b.gain)+"  枚灵币"
		main = "再战第一关" if b.stage==2 else "前往下一关"
	elif mode=="loss":
		title = "再接再厉"
		caption = "已保留  "+str(b.gain)+"  枚灵币和结契伙伴"
		main = "重新挑战"
	label(title,Vector2(cx,115),47,GOLD)
	label(caption,Vector2(cx,168),25)
	for i in 3:
		var area = Rect2(cx-375+i*255,208,240,64)
		menu_button("map"+str(i),b.CHAPTERS[i] if i<=b.unlocked else "未解锁",area,i<=b.unlocked,i==b.stage)
	label("选择出战伙伴",Vector2(cx,313),27,GOLD)
	for i in 3:
		var area = Rect2(cx-375+i*255,343,240,124)
		var known = b.collected & (1<<i) != 0
		var chosen = b.partner==i
		box(area,Color("365d62") if chosen else Color("203b51"),GOLD if chosen else Color("526578"),3,17)
		var at = area.get_center()
		pic(b.KINDS[i],at-Vector2(60,0),Vector2(106,96),Color.WHITE if known else Color("73828b"))
		label(b.NAMES[i],at+Vector2(49,-20),25,GOLD if chosen else PAPER)
		label(["群攻回血","雷霆群攻","群攻护盾"][i] if known else "击败结契",at+Vector2(49,19),22,Color("b6d7df"),0)
		if known:
			buttons["pet"+str(i)]=area
	pic("coin",Vector2(cx-347,527),Vector2(50,50))
	label(str(b.coins),Vector2(cx-268,527),31,GOLD)
	label("焰灵  Lv."+str(b.level),Vector2(cx-61,527),27)
	menu_button("upgrade","强化  "+str(b.price())+" 灵币" if b.level<10 else "已满级",Rect2(cx+86,492,288,70),b.coins>=b.price() and b.level<10)
	label("强化提升攻击与生命上限，恢复 36 点生命",Vector2(cx,594),23,Color("bedada"),0)
	menu_button("audio","音效关" if quiet else "音效开",Rect2(cx-333,638,202,77))
	menu_button("main",main,Rect2(cx-98,638,432,77),true,true,33)

