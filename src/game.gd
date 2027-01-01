extends Control

const SpellFX = preload("res://src/spell_fx.gd")
const Battle = preload("res://src/battle.gd")
const FONT = preload("res://art/ZCOOLKuaiLe-Regular.ttf")
const GOLD = Color("ffdb80")
const INK = Color("152337")
const PAPER = Color("fff5d5")
const KEYS = {KEY_J:"claw",KEY_K:"leap",KEY_SPACE:"leap",KEY_L:"dash",KEY_SHIFT:"dash",KEY_U:"flare",KEY_I:"call",KEY_Q:"swap"}
const Glyphs = preload("res://src/glyphs.gd")
const ICON_SHEET = preload("res://art/treasures.png")
var saves=preload("res://src/save_slots.gd").new()
var active_slot := 0
var focused := true
var suspended := false
var b = Battle.new()
var textures := {}
# At most four foes, a leader and an assist share a fight. Keep room for
# transitions without retaining all thirty-nine full animation sheets.
const MOTION_CACHE_SIZE=8
const EMBER_SCALE=.91
const EMBER_HEIGHT=206.0
var motion_cache := {}
var sounds := {}
var channels := []
var audio_id := 0
var quiet := false
var mode := "title"
var readonly=false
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
var bag_return := ""

func _ready():
	textures.fusion=preload("res://art/fusion.svg")
	for kind in b.KINDS:
		if kind!="ember":
			for suffix in ["","_face"]:
				textures[kind+suffix]=load("res://art/"+kind+suffix+".png")
	for key in ["plaque","status","terrace","silk","aureole","sea","realm","tower","void","ember","portrait","poses","tails","leaf","inlay","radiance"]+b.SCENES:
		textures[key]=load("res://art/"+key+".png")
	for i in Glyphs.NAMES.size():
		var tile=AtlasTexture.new()
		tile.atlas=ICON_SHEET
		tile.region=Rect2((i%10)*192,floori(i/10.0)*192,192,192)
		tile.filter_clip=true
		textures[Glyphs.NAMES[i]]=tile
	for key in ["tap","hit","slash","roar","jump","fire","coin","hurt"]:
		sounds[key] = load("res://sound/"+key+".wav")
	for i in 10:
		var player = AudioStreamPlayer.new()
		add_child(player)
		player.volume_db = -6
		channels.append(player)
	resized.connect(layout)
	layout()
	get_tree().quit_on_go_back = false
	if readonly:
		mode="world"
		activate(b,0,false)

func activate(battle,number,muted):
	b=battle
	active_slot=number
	quiet=muted
	b.width=W
	b.cue.connect(sound)
	b.settled.connect(finish)
	b.intermission.connect(show_choices)
	b.begin()

func show_choices():
	mode="choices"
	clear_input()
	buttons.clear()
	result_delay=.28
	save_game()

func swap_button():
	return Rect2(inset+37,146,201,72)

func save_game() -> bool:
	if readonly or active_slot==0:
		return true
	return saves.write_slot(active_slot,b,quiet)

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
	b.scroll_x*=W/b.width
	for drop in b.ground:
		drop.x*=W/b.width
		drop.origin.x*=W/b.width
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
	if mode=="world":
		return
	if mode in ["guide","pause"]:
		mode="play"
	elif mode=="play":
		mode="pause"
	else:
		mode="world"
	clear_input()
	save_game()

func _notification(what):
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT: focused=false
		NOTIFICATION_APPLICATION_FOCUS_IN: focused=true
		NOTIFICATION_APPLICATION_PAUSED: suspended=true
		NOTIFICATION_APPLICATION_RESUMED: suspended=false
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		toggle_pause()
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_node_ready():
			if mode=="play" and not b.ready:
				toggle_pause()
			else:
				save_game()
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
			if event.keycode==KEY_B and (mode in ["play","pause","guide","world","gear","supply"] or bag_return!=""):
				action("bag")
			elif event.keycode==KEY_ENTER and mode=="play" and b.phase==b.Phase.LOOT:
				action("leave_loot")
			elif event.keycode in [KEY_ESCAPE,KEY_P]:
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
	if b.assist>=0 and swap_button().has_point(pt):
		b.act("swap",axis())
		return
	if pt.distance_to(Vector2(inset+88,76))<68:
		sound("tap")
		clear_input()
		save_game()
		mode="guide"
		return
	if pt.distance_to(Vector2(W-177-inset,68))<51:
		action("bag")
		return
	if b.phase==b.Phase.LOOT and Rect2(W-inset-262,191,228,94).has_point(pt):
		action("leave_loot")
		return
	if pt.distance_to(Vector2(W-73-inset,68))<51:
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

func action(_key):
	pass

func draw_screen():
	pass

func feedback():
	pass

func _physics_process(dt):
	if active_slot>0 and focused and not suspended and mode not in ["title","pause","guide"]:
		b.play_seconds+=dt
	result_delay = maxf(0,result_delay-dt)
	clock+=dt
	if mode=="play":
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

func xp_bar(u,at,w):
	var ratio=1.0 if u.lv>=b.MAX_LEVEL else float(u.xp)/b.xp_needed(u)
	bar(at,w,25,ratio,Color("238963"),Color("71ffaf"))
	label(b.xp_text(u),at+Vector2(w*.5,12),19,PAPER,3)

func battlefield(shake):
	var cam=(b.hero.x/W-.5)*-80+(1.43-b.scroll_x/W)*140
	var w=maxf(W+530,2100)
	var tint=[Color.WHITE,Color("ffccaa"),Color("91b1ff"),Color("acffdf"),Color("bef0ff"),Color("ffadbf"),
		Color("91faff"),Color("ff9764"),Color("ffccdb"),Color("ffda8c"),Color("95dcff"),Color("baacff")][b.stage]
	if b.tower or b.in_void():
		tint=Color("c6c7ff")
		cam=(b.hero.x/W-.5)*-80
	if b.in_void():
		tint=Color("ae93ff")
	pic("void" if b.in_void() else "tower" if b.tower else b.SCENES[b.stage],Vector2(W/2+cam,405)+shake,Vector2(w,810))
	draw_rect(Rect2(0,745,W,H),Color("101e33"))
	if b.in_void():
		var center=Vector2(W/2+cam,247)+shake
		for i in 12:
			var a=i*TAU/12+clock*.16
			draw_arc(center,181,a,a+.30,16,Color("93edff88"),2,true)
			disk(center+Vector2.RIGHT.rotated(a)*181,3,GOLD)
	for i in 4:
		var at=Vector2(W*(.16+i*.23)+cam*.43+45*sin(clock*.3+i),284+58*cos(clock*.6+i))
		pic("radiance",at,Vector2(401,365),Color(tint,.19))
	var tile_x=-fposmod(b.scroll_x+(2100-W)*.5,2100.0)
	while tile_x<W+12:
		pic("terrace",Vector2(tile_x+1050,573)+shake,Vector2(2101,480),tint)
		tile_x+=2100
	for i in 27:
		var x=fposmod(i*375.31-clock*(38+i)+55*sin(clock+i),W+80)-40
		var y=fposmod(156*i+clock*(35+i),610)-80
		transform(Vector2(x,y),i+clock*1.9)
		match -2 if b.in_void() else (-1 if b.tower else b.stage):
			-2,11:
				disk(Vector2.ZERO,8,Color("80aeff47"))
				draw_line(Vector2(-5,0),Vector2(5,0),PAPER,2)
				draw_line(Vector2(0,-8),Vector2(0,8),Color("b3ffff"),2)
			0,1: pic("leaf",Vector2.ZERO,Vector2(11+i%5*4,9+i%5*3),Color(1,1,1,.87))
			6:
				disk(Vector2.ZERO,3+i%6,Color("a3f6ff2b"),Color("dcfffca8"),1)
			8:
				transform(Vector2(x,y),i+clock*1.9,Vector2(1,.53))
				disk(Vector2.ZERO,5+i%5,Color("ffd2de"))
			9: draw_line(Vector2(-12,0),Vector2(12,0),Color("ffd387ab"),2)
			3: draw_colored_polygon(PackedVector2Array([Vector2(-13,0),Vector2(1,-4),Vector2(12,0),Vector2(1,2)]),Color("9dce56"))
			4,10: disk(Vector2.ZERO,2+i%4,Color("ffffffd8"))
			_:
				disk(Vector2.ZERO,7,Color("ffe28138"))
				disk(Vector2.ZERO,2+i%2,Color("fff5aa"))
	transform()

func loot_icon(drop):
	match drop.type:
		"fusion": return "fusion"
		"plan": return "book"
		"ore": return "supply"
		"mark": return portrait(drop.unit.kind)
		"gear": return "gear"+str(drop.item.id)
		"token": return "token"+str(drop.rank)
		"stone": return "stone"+str(drop.move-12)
		_: return drop.type

func draw_loot():
	var left=null
	var right=null
	for item in b.ground:
		var x=item.x-b.scroll_x
		if x<24:
			if left==null or item.x>left.x:
				left=item
			continue
		if x>W-24:
			if right==null or item.x<right.x:
				right=item
			continue
		var t=clampf(item.age/.32,0,1)
		var ground=Vector2(x,b.FLOOR_Y-37-item.row*63)
		var at=(item.origin-Vector2(b.scroll_x,0)).lerp(ground,t)
		at.y-=sin(PI*t)*72+sin(item.age*5+x*.03)*5
		var color=Color("ffce55") if item.type in ["coin","gear"] else Color("90ffff")
		if item.row==0:
			transform(ground+Vector2(0,37),0,Vector2(1,.23))
			disk(Vector2.ZERO,32,Color(INK,.67),color,3)
			transform()
		var size_px=49 if item.type=="coin" else 65
		draw_line(ground+Vector2(0,35),at-Vector2(0,40),Color(color,.32),6,true)
		disk(at,size_px*.54,Color("27142fc1"),color,2)
		pic(loot_icon(item),at,Vector2.ONE*size_px)
		if item.type=="mark":
			pic("seal",at+Vector2(20,19),Vector2.ONE*33)
		if item.type=="plan":
			label(b.TOKENS[item.rank],at+Vector2(17,18),24,GOLD,4)
		if item.type in ["coin","ore"]:
			label(str(item.count),at+Vector2(16,17),21,PAPER,4)
	if b.phase!=b.Phase.FIGHT:
		for side in [-1,1]:
			var item=left if side<0 else right
			if item!=null:
				var at=Vector2(inset+65 if side<0 else W-inset-65,389)
				pic(loot_icon(item),at,Vector2.ONE*48)
				pic("prev" if side<0 else "next",at+Vector2(side*35,0),Vector2.ONE*36)

func _draw():
	draw_rect(Rect2(0,0,W,H),Color("10263b"))
	transform()
	buttons.clear()
	if mode not in ["play","pause","win","loss","guide","leave_prompt"] and bag_return=="":
		draw_screen()
		feedback()
		return
	var shake=Vector2(sin(clock*105),cos(clock*133))*b.shake
	battlefield(shake)
	for trap in b.traps:
		var pos = Vector2(trap.x,b.FLOOR_Y)
		var hot = Color(b.COLORS[b.weather()])
		pic("radiance",pos,Vector2(265,126),Color(hot,.85))
		box(Rect2(pos-Vector2(80,16),Vector2(160,24)),Color("481632"),Color("ff8166"),2)
		for j in [-1,1]:
			var tip=pos+Vector2(j*54,-4)
			draw_polyline(PackedVector2Array([tip+Vector2(9*j,-6),tip,tip+Vector2(9*j,6)]),PAPER,3,true)
		var amount = clampf(1-trap.time,0,1)
		if trap.time>0:
			disk(pos-Vector2(0,35),21,Color("411832"))
			label("!",pos-Vector2(0,35),22,PAPER,0)
			draw_arc(pos-Vector2(0,35),19,-PI/2,-PI/2+TAU*amount,40,GOLD,6,true)
			draw_line(pos-Vector2(0,56),pos-Vector2(0,455),Color(hot,.48),4)
		else:
			var start = pos-Vector2(0,595)
			draw_line(start,pos,Color(hot,.6),152)
			draw_line(start,pos,hot,103)
			pic("radiance",pos-Vector2(0,179),Vector2(250,690),Color(hot,.9))
			draw_line(start,pos,PAPER,54)
	for f in b.foes:
		if f.state=="warn":
			if f.ranged:
				var start=b.enemy_emission(f)
				var dir=(b.hero-Vector2(0,55)-start).normalized()
				for angle in ([-.4,-.2,0,.2,.4] if f.boss else [0.0]):
					draw_line(start,start+dir.rotated(angle)*375,Color("ff716c8a"),4,true)
			var wide = f.boss and f.turn%2==0
			var length = 730 if wide else (495 if f.boss else 208)
			var left = f.x-length/2 if wide else f.x+minf(0,f.dir*length)
			if not f.ranged:
				box(Rect2(left,493,length,22),Color("f3422ac6"),Color("ffdd81"),2,10)
	for fx in b.effects:
		if fx.kind=="ghost":
			draw_hero(fx.p,fx.angle,15,Color(1,.68,.3,fx.ttl*2.4))
	for f in b.foes:
		enemy(f,shake)
	player(shake)
	if b.in_void() and b.wave>=5:
		draw_void_traits(shake)
	draw_loot()
	for s in b.shots:
		var point: Vector2 = s.p
		if s.has("basic"):
			var age=.78-s.life
			point=(s.muzzle+s.v*age).lerp(s.p,smoothstep(0,.09,age))
			var scale_by=.78 if s.basic==3 else .56
			transform(point,s.v.angle(),Vector2.ONE*scale_by)
			var tint=Color(b.COLORS[s.element])
			for i in range(5,0,-1):
				disk(Vector2(-i*14,0),22-i*3,Color(tint,1-i*.16))
			disk(Vector2.ZERO,24,tint)
			spell_shape(s.element,21)
			transform()
			continue
		if s.good:
			SpellFX.projectile(self,point,s.element,s.v.angle(),b.now,1.0 if s.center else .67)
			continue
		if s.has("muzzle"):
			var age=4.5-s.life
			point=(s.muzzle+s.v*age*.4).lerp(s.p,smoothstep(.02,.24,age))
		transform(point,s.v.angle())
		for i in range(4,-1,-1):
			disk(Vector2(-i*8.55,0),19*(1-i*.1),Color("cf376c",1-i*.12))
		disk(Vector2.ZERO,13.68,PAPER,GOLD,3)
		transform()
	for fx in b.effects:
		if fx.kind not in ["damage","pickup","level","xp","notice"]:
			draw_effect(fx)
	for fx in b.effects:
		if fx.kind in ["damage","pickup","level","xp","notice"]:
			draw_effect(fx)
	# Keep attack warnings legible over elemental casts and damage numbers.
	for f in b.foes:
		if f.state=="warn":
			label("!",Vector2(f.x,maxf(170,f.y-(249 if f.boss else 151)*f.unit.scale)),46,Color("ff4a31"),8,Color("fff0ae"))
	hud()
	if mode!="play":
		draw_screen()
	feedback()

func spell_shape(element,radius):
	var col=Color(b.COLORS[element])
	var pts=PackedVector2Array()
	match element:
		"雷":
			pts=PackedVector2Array([Vector2(-38,-9),Vector2(6,-11),Vector2(1,-2),Vector2(31,-3),Vector2(-12,18),Vector2(-6,6),Vector2(-33,9)])
		"冰","金","土":
			pts=PackedVector2Array([Vector2(30,0),Vector2(0,-20),Vector2(-29,0),Vector2(0,20)])
		"木","风":
			draw_arc(Vector2(-12,5),26,-2.2,1.52,22,PAPER,6,true)
			pts=PackedVector2Array([Vector2(14,-3),Vector2(-14,-19),Vector2(-24,-5),Vector2(-8,6)])
		_:
			disk(Vector2.ZERO,radius*.72,PAPER,col,3)
			return
	draw_colored_polygon(pts,PAPER)
	pts.append(pts[0])
	draw_polyline(pts,col.darkened(.3),2,true)

func sigil(k,center,diameter):
	pic("move"+str(k),center,Vector2.ONE*diameter)

func signature_fx(k,anchor,t):
	# Keep the eye line readable and contain the demo within the right page.
	var col=Color(b.COLORS[b.ELEMENT[k]],1-t)
	var bright=Color(PAPER,1-t)
	var center=anchor+Vector2(0,-124)
	var tip=b.emission(k,anchor,1,252)
	var muzzle=anchor+Vector2(163,-88) if k==3 else tip
	if k>=30:
		SpellFX.signature(self,k,muzzle,1,t)
	if t<.8:
		SpellFX.projectile(self,muzzle+Vector2(71*t,0),b.ELEMENT[k],0,t,.60)
	else:
		SpellFX.impact(self,muzzle+Vector2(58,0),b.ELEMENT[k],(t-.8)*5,true)
	if k in [0,8,34]:
		for i in range(9 if k==8 else 6):
			var a=TAU*i/(9 if k==8 else 6)+t*1.9
			var at=center+Vector2(cos(a)*145,sin(a)*99)*(.87+.42*t)
			transform(at,a+t*3,Vector2(.58,1.15))
			disk(Vector2.ZERO,12,Color("ff7995",1-t) if k==8 else col,bright,2)
		transform()
	elif k in [18,39]:
		for i in 3:
			var bolt=PackedVector2Array([tip,tip+Vector2(28,-33).rotated(i-1)*t,tip+Vector2(38,-9).rotated(i-1)*t,tip+Vector2(91,-42).rotated(i-1)*t])
			draw_polyline(bolt,col,12,true)
			draw_polyline(bolt,bright,4,true)
	elif k in [10,13,32,36]:
		for i in range(-2,3):
			var at=tip+Vector2(83*t,0).rotated(i*.51)
			draw_line(tip,at,col,9,true)
			disk(at,10*(1-t),bright)
	elif k in [1,9]:
		for j in [-1,1]:
			var edge=center+Vector2(152*j,-8)
			var points=PackedVector2Array([edge,edge+Vector2(37*j,-62*t),edge+Vector2(26*j,15),edge+Vector2(78*j,-94*t)])
			draw_polyline(points,col,12,true)
			draw_polyline(points,bright,4,true)
	elif k==2:
		for i in 3:
			transform(anchor,0,Vector2(1,.15))
			draw_arc(Vector2.ZERO,72+t*128+i*19,0,TAU,64,Color(GOLD,1-t),8,true)
		transform()
	elif k in [5,11,19,30]:
		for i in 3:
			draw_arc(center+Vector2(-41,-16),101+i*19+t*51,-3.5,-2.1,40,bright,5,true)
			draw_arc(tip-Vector2(53,5),61+i*12+t*49,-1.0,.84,40,Color(GOLD,1-t),5,true)
	elif k in [4,14,15,31]:
		for i in 7:
			var a=fmod(t+i*.126,1.0)
			disk(tip+Vector2(78*a,130*a*a-144*a),10-a*8,col,bright,2)
	elif k in [6,12,17,33,35,37]:
		for i in 3:
			var at=tip+Vector2(19+t*48,(i-1)*t*65)
			draw_arc(at-Vector2(60,0),60,-.86,.88,45,col,10,true)
			draw_arc(at-Vector2(60,0),60,-.86,.88,45,bright,3,true)
	elif k in [7,16,38]:
		for i in 5:
			var at=tip+Vector2(74+17*(i%2),0).rotated((i-2)*.63)*t
			transform(at,(i-2)*.63)
			draw_colored_polygon(PackedVector2Array([Vector2(-15,0),Vector2(2,-8),Vector2(19,0),Vector2(2,8)]),col)
			draw_line(Vector2(-8,0),Vector2(15,0),bright,3)
		transform()

func portrait(k):
	return "portrait" if k==3 else b.KINDS[k]+"_face"

func portrait_at(k,at,diameter,lit=true):
	disk(at,diameter*.5,Color("914222") if k==3 else INK,GOLD if lit else Color("78909a"),3)
	pic(portrait(k),at,Vector2.ONE*(diameter-3),Color.WHITE if lit else Color("93a7bb"))

func motion_sheet(k):
	var sheet=motion_cache.get(k)
	if sheet:
		# Refresh recency so a long tower run never evicts the active leader.
		motion_cache.erase(k)
	else:
		if motion_cache.size()>=MOTION_CACHE_SIZE:
			motion_cache.erase(motion_cache.keys()[0])
		sheet=load("res://art/"+b.KINDS[k]+"_motion.png")
	motion_cache[k]=sheet
	return sheet

# The procedural atlas has 4 columns. Ground contact is at (180,262).
func pose(k,feet,height,dir,frame,tint=Color.WHITE):
	if k==3:
		# Match the other species' frame numbers for enemies, summons and the journal.
		var ember_frame=frame+7 if frame>=12 else [0,1,4,6,10,18,17,22,16,0,13,14][frame]
		draw_ember(feet,dir,ember_frame,tint,height/EMBER_HEIGHT,4)
	else:
		transform(feet,0,Vector2(dir,1)*height/220.0)
		var crop=Rect2(frame%4*360,floori(frame/4.0)*300,360,300)
		draw_texture_rect_region(motion_sheet(k),Rect2(-180,-262,360,300),crop,tint)
	transform()

func rest_frame(k,time):
	if fmod(time+float(k)*.42,3.65)>3.51:
		return 2
	if k in b.FLYING:
		return [0,3,1,4][int(time*6)%4]
	return [0,1,1,0][int(time*3)%4]

# Three consecutive rows of four poses. The last hit lifts through the target.
func combo_frame(k,step,t):
	var wind=.13 if k in b.RANGED_BASIC else .19
	var through=.43
	var settle=.73
	if k in [2,5,11,18]:
		wind=.23
		through=.55
	elif k in [1,6,9,12,13,17]:
		through=.36
		settle=.67
	if step==3:
		settle=.82
	var phase=0 if t<wind else (1 if t<through else (2 if t<settle else 3))
	return 12+(step-1)*4+phase

func attack_frame(progress):
	return 5 if progress<.28 else (6 if progress<.68 else 7)

func player_frame(frame):
	if frame>=19:
		return frame-7
	if frame<5:
		return rest_frame(b.primary().kind,clock)
	if frame<=12:
		return [3,1,4,0][int(clock*12)%4]
	if frame==17:
		return 6
	return {13:10,14:11,15:6,16:8,18:1}.get(frame,0)

func shadow(x,scale_by):
	transform(Vector2(x,509),0,Vector2(scale_by,0.21*scale_by))
	disk(Vector2.ZERO,76,Color(0.16,0.1,0.19,0.32))
	disk(Vector2.ZERO,57,Color(0.16,0.1,0.19,0.18))
	transform()

func halo(u,pos):
	if u.bless>=0:
		transform(pos,0,Vector2(1,.3))
		for i in 2:
			draw_arc(Vector2.ZERO,73+9*i+4*sin(clock*6),0,TAU,56,Color(u.halo),5,true)
		transform()

func enemy_attack_frame(f):
	# Every other boss attack is a spell or a ground slam, never a normal charge.
	var special=f.boss and f.turn%2==0
	var step=1+posmod(f.turn-1,3)
	if special and not f.ranged:
		step=2
	var cast=f.kind==3 or (special and f.ranged)
	if f.state=="warn":
		return 5 if cast else combo_frame(f.kind,step,0)
	if cast:
		return 6 if f.release>.13 else 7
	var t=1.0-f.release/.30
	return combo_frame(f.kind,step,.25+.75*t)

func enemy(f,shake):
	var h=(232 if f.boss else 137)*f.unit.scale
	var pos=Vector2(f.x,f.y)+shake
	shadow(f.x,h/174.0*(1.0-f.lift/400.0))
	halo(f.unit,pos)
	var bob=sin(clock*4+f.seed)
	if f.flying:
		pos.y+=bob*10
	elif f.state=="walk" and not b.ready:
		pos.y-=absf(sin(clock*7+f.seed))*12
	var frame=9
	if f.state=="warn" or f.release>0:
		frame=enemy_attack_frame(f)
	elif f.hurt>.08 or f.lift>0:
		frame=8
	elif f.state=="walk" and not b.ready:
		frame=[3,9,4,9][int((clock+f.seed)*10)%4]
	elif f.flying:
		frame=[10,3,9,4][int((clock+f.seed)*6)%4]
	if f.hurt>0:
		pos.x+=sin(f.hurt*64)*6
	var tint=Color(1.8,1.35,1.35) if f.hurt>.11 else (Color("83d7ff") if b.slow>0 and not b.armored(f) else Color.WHITE)
	pose(f.kind,pos,h,f.dir,frame,tint)
	SpellFX.status(self,f,b.foe_center(f)+shake)
	var status=""
	var color=GOLD
	if f.get("wick",0)>0:
		status="灯火 ×%d"%f.wick
		color=Color("ffad69")
	elif f.get("seeded",false):
		status="花种"
		color=Color("adff94")
	elif f.get("lit",false):
		status="霜灯"
	elif f.get("sand_timer",0)>0:
		status="漏沙"
	elif f.get("roots",0)>0:
		status="芽 %d/3"%f.roots
		color=Color("adff94")
	if status!="":
		label(status,pos+Vector2(0,35),20,color,4)
	if b.armored(f):
		var center=pos-Vector2(0,h*.47)
		draw_arc(center,h*.48,-PI*.5,-PI*.5+TAU*f.armor/b.POISE_TIME,52,GOLD,5,true)
		label("霸体",pos+Vector2(0,13),23,GOLD,4)
	var el=b.ELEMENT[f.kind]
	if not f.boss and f.state!="warn":
		bar(pos+Vector2(-47,-h-12),94,15,float(f.hp)/f.max,Color("ec4646"),Color("ff9c70"))
		pic("el"+el,pos+Vector2(-63,-h-4),Vector2.ONE*37)
		if b.form(f.unit)!="":
			label(b.form(f.unit),pos+Vector2(0,-h-31),21,GOLD)
	elif f.boss:
		bar(Vector2(W/2-232,104),464,32,float(f.hp)/f.max,Color("ad1c34"),Color("ff613e"))
		for i in range(1,10):
			var x=W/2-228+i*45.6
			draw_line(Vector2(x,108),Vector2(x,132),Color("2d132e94"),2)
		label(b.form(f.unit)+b.NAMES[f.kind]+"  ·  "+el,Vector2(W/2,120),22)

func draw_void_traits(shake):
	var placed=[]
	for f in b.foes:
		if f.hp<=0 or f.get("traits",[]).is_empty() or (not f.boss and f.state=="warn"):
			continue
		var center=Vector2(W/2,155)
		if not f.boss:
			center=Vector2(f.x,f.y-137*f.unit.scale-(60 if b.form(f.unit)!="" else 40))+shake
			center.x=clampf(center.x,77,W-77)
		var size_px=Vector2(48*f.traits.size(),24)
		var rect=Rect2(center-size_px*.5,size_px)
		# Leave the red warning area clear and stagger labels on clustered enemies.
		for attempt in placed.size():
			if not placed.any(func(other): return rect.intersects(other)):
				break
			rect.position.y-=26
		if rect.position.y<134:
			continue
		placed.append(rect)
		box(rect,Color("251633ed"),Color("996247"),1,7)
		label("·".join(f.traits),rect.get_center(),18,Color("ffd1a1"),0)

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
		return 7+combo_frame(b.primary().kind,b.step,swing_progress())
	if b.jumps>0:
		return 13 if b.vy<0 else 14
	if b.moving:
		return 5+int(clock*18)%8
	return 4 if fmod(clock,3.7)>3.57 else int(clock*4)%4

func swing_progress():
	# A heavy hit consumes its wind-up during hit stop, then resumes from contact.
	var t=1.0-b.swing/b.SWING_TIME
	if b.swing_stop>0:
		if t<=0 and b.hit_pause>0:
			return .25*(1-clampf(b.hit_pause/b.swing_stop,0,1))
		return .25+.75*t
	return t

func lit_rings() -> int:
	return clampi(floori(b.mp/float(b.cost())),0,4)

func draw_hero(pos:Vector2,dir:float,frame:int,tint:Color):
	var u=b.primary()
	if u.kind!=3:
		if frame in range(5,13) or (u.kind in b.FLYING or u.kind==4):
			pos.y-=absf(sin(clock*9))*10
		pose(u.kind,pos,166*u.scale,dir,player_frame(frame),tint)
		return
	draw_ember(pos,dir,frame,tint,EMBER_SCALE*u.scale,lit_rings())

func draw_ember(pos,dir,frame,tint,pixel_scale,rings):
	var tail_angle = sin(clock*3.9)*0.054
	if frame==15:
		tail_angle=-0.37
	elif frame>=19:
		var beat=frame-19
		tail_angle=[-.14,.13,.24,.06,.12,-.24,-.15,-.02,.22,-.12,-.32,-.12][beat]
	elif frame in [13,14]:
		tail_angle=-0.22 if frame==13 else 0.14
	elif frame>=5 and frame<=12:
		tail_angle=-0.17+sin(clock*14)*0.065
	var size_by = Vector2(dir*pixel_scale,pixel_scale)
	var anchor = Vector2(-23,-34)
	transform(pos+size_by*anchor,tail_angle*dir,size_by)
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
	shadow(pos.x,b.primary().scale)
	halo(b.primary(),pos)
	if b.frenzy>0:
		for i in 12:
			var t=fmod(clock*1.9+i*.36,1.0)
			var base=pos+Vector2(sin(i*3.7)*80,-t*175)
			draw_line(base,base+Vector2(12,-28),Color(1,.65,.1,1-t),10*(1-t),true)
		transform(pos,0,Vector2(1,.23))
		draw_arc(Vector2.ZERO,107,0,TAU,56,GOLD,7,true)
		transform()
	var frame = hero_pose()
	if b.grace>0.8:
		disk(pos-Vector2(0,82),113,Color(0.25,.83,1,.17),Color("89fafa"),5)
	var dim = b.grace>0 and b.grace<.8 and sin(clock*32)>0
	var firing=frame>=19 and b.primary().kind in b.RANGED_BASIC
	var direction=b.swing_face if frame>=19 else (b.shot_face if frame==17 else b.face)
	draw_hero(pos,direction,frame,Color(1,1,1,.62) if dim else Color.WHITE)
	if firing:
		var u=b.primary()
		var origin=b.basic_tip(u.kind,b.step,pos,direction,166*u.scale)
		var strength=b.swing/b.SWING_TIME
		var tint=Color(b.COLORS[b.ELEMENT[u.kind]])
		disk(origin,26*strength,Color(tint,strength*.65))
		draw_arc(origin,34-21*strength,0,TAU,28,Color(PAPER,strength),3,true)
	elif frame>=19:
		melee_trail(b.primary().kind,pos,direction,b.step,swing_progress(),b.primary().scale)

# Wind-up, bend and follow-through relative to a normal-size player's feet.
const TRAILS={
	"otter":[[Vector2(52,-122),Vector2(124,-73),Vector2(92,-34)],
		[Vector2(79,-48),Vector2(134,-92),Vector2(95,-124)],
		[Vector2(54,-133),Vector2(141,-84),Vector2(108,-27)]],
	"ram":[[Vector2(56,-154),Vector2(129,-118),Vector2(82,-38)],
		[Vector2(71,-43),Vector2(135,-97),Vector2(65,-147)],
		[Vector2(48,-64),Vector2(146,-133),Vector2(62,-178)]],
	"scorpion":[[Vector2(78,-97),Vector2(151,-67),Vector2(101,-16)],
		[Vector2(56,-28),Vector2(157,-62),Vector2(96,-119)],
		[Vector2(44,-175),Vector2(157,-135),Vector2(112,-33)]],
	"horse":[[Vector2(87,-175),Vector2(144,-122),Vector2(100,-58)],
		[Vector2(72,-41),Vector2(148,-123),Vector2(96,-179)],
		[Vector2(54,-109),Vector2(155,-163),Vector2(97,-202)]],
	"tapir":[[Vector2(54,-39),Vector2(128,-83),Vector2(106,-114)],
		[Vector2(80,-129),Vector2(139,-86),Vector2(97,-20)],
		[Vector2(52,-24),Vector2(150,-103),Vector2(92,-157)]],
	"badger":[[Vector2(55,-72),Vector2(133,-58),Vector2(120,-29)],
		[Vector2(63,-125),Vector2(145,-49),Vector2(81,-11)],
		[Vector2(58,-22),Vector2(148,-76),Vector2(81,-129)]],
	"capbear":[[Vector2(41,-26),Vector2(106,-46),Vector2(120,-64)],
		[Vector2(53,-128),Vector2(128,-73),Vector2(91,-9)],
		[Vector2(77,-23),Vector2(140,-92),Vector2(54,-134)]],
	"stoat":[[Vector2(55,-17),Vector2(110,-48),Vector2(98,-87)],
		[Vector2(31,-142),Vector2(143,-78),Vector2(93,-33)],
		[Vector2(45,-26),Vector2(148,-131),Vector2(25,-154)]],
	"mammoth":[[Vector2(68,-40),Vector2(145,-79),Vector2(104,-116)],
		[Vector2(86,-144),Vector2(160,-63),Vector2(76,-17)],
		[Vector2(55,-23),Vector2(153,-112),Vector2(73,-158)]],
	"ember":[[Vector2(79,-172),Vector2(221,-86),Vector2(163,-22)],
		[Vector2(125,-56),Vector2(206,-58),Vector2(225,-59)],
		[Vector2(116,-15),Vector2(246,-65),Vector2(131,-187)]],
	"bud":[[Vector2(46,-101),Vector2(123,-57),Vector2(93,-15)],
		[Vector2(60,-50),Vector2(116,-62),Vector2(143,-61)],
		[Vector2(58,-19),Vector2(129,-52),Vector2(70,-124)]],
	"frost":[[Vector2(64,-135),Vector2(134,-83),Vector2(97,-18)],
		[Vector2(55,-47),Vector2(107,-63),Vector2(137,-97)],
		[Vector2(74,-12),Vector2(143,-73),Vector2(60,-160)]],
	"mantis":[[Vector2(61,-131),Vector2(144,-76),Vector2(111,-2)],
		[Vector2(88,-14),Vector2(141,-56),Vector2(83,-141)],
		[Vector2(74,-20),Vector2(162,-85),Vector2(81,-157)]],
	"warden":[[Vector2(33,-49),Vector2(107,-68),Vector2(153,-65)],
		[Vector2(34,-149),Vector2(114,-96),Vector2(79,-7)],
		[Vector2(42,-31),Vector2(158,-66),Vector2(101,-161)]],
	"thunderclaw":[[Vector2(64,-116),Vector2(129,-105),Vector2(150,-72)],
		[Vector2(77,-152),Vector2(152,-78),Vector2(77,-15)],
		[Vector2(62,-38),Vector2(157,-97),Vector2(69,-173)]],
	"tilehorn":[[Vector2(87,-138),Vector2(149,-112),Vector2(131,-86)],
		[Vector2(73,-137),Vector2(133,-119),Vector2(132,-66)],
		[Vector2(103,-61),Vector2(138,-144),Vector2(49,-181)]],
	"bell":[[Vector2(63,-53),Vector2(118,-62),Vector2(144,-46)],
		[Vector2(48,-82),Vector2(112,-46),Vector2(98,-13)],
		[Vector2(53,-13),Vector2(146,-52),Vector2(95,-125)]],
	"emberhog":[[Vector2(66,-85),Vector2(128,-70),Vector2(105,-37)],
		[Vector2(7,-139),Vector2(97,-123),Vector2(107,-53)],
		[Vector2(28,-9),Vector2(139,-68),Vector2(46,-170)]],
	"sail":[[Vector2(82,-80),Vector2(144,-33),Vector2(98,-8)],
		[Vector2(17,-14),Vector2(118,-18),Vector2(149,-31)],
		[Vector2(66,-22),Vector2(149,-60),Vector2(89,-136)]],
}

func melee_trail(k,feet,dir,step,t,magnify):
	var color=Color(b.COLORS[b.ELEMENT[k]])
	var curve=TRAILS[b.KINDS[k]][step-1]
	transform(feet,0,Vector2(dir,1)*magnify)
	var head=clampf((t-.08)*2.04,0,1)
	var fade=1-smoothstep(.65,1.0,t)
	var tip=curve[0].bezier_interpolate(curve[1],curve[1],curve[2],head)
	for i in 12:
		var u=maxf(0,head-(i+1)*.066)
		var back=curve[0].bezier_interpolate(curve[1],curve[1],curve[2],u)
		var size_px=(1-i/12.0)*(17 if step==3 else 12)
		draw_line(back,tip,Color(color,fade*.82),size_px,true)
		draw_line(back,tip,Color(PAPER,fade),size_px*.36,true)
		tip=back
		if u<=0:
			break
	transform()

func draw_effect(fx):
	var t = 1-fx.ttl/fx.duration
	var pos = fx.p
	var fade = minf(1,fx.ttl*5)
	match fx.kind:
		"cast":
			SpellFX.seal(self,pos,fx.data,t)
			if fx.get("tag","")!="":
				SpellFX.signature(self,int(fx.tag),pos,fx.angle,t)
		"arc": SpellFX.arc_bolt(self,pos,pos+fx.data,t)
		"impact": SpellFX.impact(self,pos,fx.data,t)
		"style":
			var color=Color(b.COLORS[fx.data],fade)
			var at=Vector2(clampf(b.hero.x,110,W-110),maxf(170,b.hero.y-230)-22*t)
			label(b.Styles.STYLES[fx.data][0],at,int(30+11*pow(1-t,4)),color,6,Color(INK,fade))
		"ring":
			var radius=minf(fx.angle,450)*(1-pow(1-t,3))
			var color=Color(b.COLORS[fx.data],1-t)
			draw_arc(pos,radius,0,TAU,64,color,8,true)
			for i in 12:
				var dir=Vector2.RIGHT.rotated(i*TAU/12+t*.6)
				draw_line(pos+dir*radius*.68,pos+dir*radius,color,4,true)
		"nova":
			var r=35+140*(1-pow(1-t,3))
			disk(pos,r,Color(1,.26,.05,.19*(1-t)),Color("ff9132",1-t),11)
			draw_arc(pos,r*.95,0,TAU,60,Color(PAPER,1-t),3,true)
		"damage":
			var heavy=fx.duration>.6
			var at=pos+Vector2(33*sin(fx.angle+1)*t,-90*t)
			if fx.tag!="":
				label(fx.tag,at-Vector2(0,37),24,Color(PAPER,fade),4,Color(INK,fade))
			label(str(fx.data),at,43 if heavy else 32,Color(GOLD if heavy else PAPER,fade),6,Color(INK,fade))
		"pickup":
			var dest=Vector2(W-inset-(384 if fx.data.type=="coin" else 177),68)
			var at=pos.lerp(dest,1-pow(1-t,1.5))
			at.y-=sin(PI*t)*50
			pic(loot_icon(fx.data),at,Vector2.ONE*(68-t*30),Color(1,1,1,fade))
		"xp":
			var at=Vector2(inset+290,185-25*t)
			var prefix="助战经验" if b.level==b.MAX_LEVEL else "经验"
			label(prefix+" +%d"%fx.data,at,25,Color("adff94",fade),5,Color(INK,fade))
		"level":
			for i in 12:
				var start=pos+Vector2(91*sin(i*2.4),0)
				draw_line(start,start-Vector2(0,(176+66*cos(i))*t),Color(1,.86,.23,.48*(1-t)),9,true)
			transform(pos,0,Vector2(1,.21))
			draw_arc(Vector2.ZERO,56+128*t,0,TAU,56,Color(GOLD,fade),9,true)
			transform()
			var at=Vector2(inset+306,190-20*t)
			label(fx.data,at,27,Color(GOLD,fade),7,Color("76251b",fade))
		"launch":
			transform(pos,0,Vector2(fx.angle,1))
			for j in 3:
				var a=lerpf(1.3,-1.25,t)+j*.21
				draw_arc(Vector2(-52,-91),94+j*12,a,a+1.42,24,Color(GOLD,1-t),9-j*2,true)
			transform()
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
		"notice":
			label(fx.data,pos,30,Color(GOLD,fade),6,Color(INK,fade))
		"burst":
			for i in 2:
				var col=Color(b.COLORS[fx.data[i]],1-t)
				draw_arc(pos,64+t*(535+120*i),0,TAU,86,col,17*(1-t)+2,true)
				for j in 9:
					var dir=Vector2.RIGHT.rotated(j*TAU/9+t*(1 if i else -1))
					draw_line(pos+dir*t*515,pos+dir*(t*515+86),col,8,true)
		"ally":
			pose(fx.data,pos-Vector2(0,t*45),133,fx.angle,attack_frame(t),Color(1,1,1,fade))
			draw_arc(pos,70+t*300,0,TAU,72,Color(.75,.64,1,1-t),7,true)


func hud():
	var left = inset+88
	var edge = W-inset
	pic("status",Vector2(inset+226,83),Vector2(428,154))
	label(b.display_name(b.primary()),Vector2(left+132,44),22,GOLD,4)
	label("Lv."+str(b.level),Vector2(left+247,44),22)
	bar(Vector2(left+50,61),252,28,float(b.hp)/b.max_hp,Color("d92134"),Color("ff8563"))
	bar(Vector2(left+50,89),236,22,b.mp/b.max_mp,Color("2267c1"),Color("66dffa"))
	xp_bar(b.primary(),Vector2(left+48,111),221)
	label("%d / %d"%[b.hp,b.max_hp],Vector2(left+175,75),21,Color.WHITE,4)
	label("%d / %d"%[int(b.mp),b.max_mp],Vector2(left+169,100),18,Color.WHITE,3)
	pic(portrait(b.primary().kind),Vector2(left,82),Vector2(118,118))
	var center = W/2
	pic("plaque",Vector2(center,57),Vector2(504,90))
	var location="混沌虚空  ·  第 %d 波"%(b.wave+1) if b.in_void() else "通天塔  ·  第 %d 层"%(b.wave+1) if b.tower else "%d - %d   "%[b.stage+1,b.wave+1]+b.CHAPTERS[b.stage]
	if b.patrol() and b.phase==b.Phase.FIGHT:
		location+="  ·  %d/2 波"%(b.pack+1)
	label(location,Vector2(center,56),23 if b.patrol() else 27,PAPER,4)
	box(Rect2(edge-415,39,172,58),Color("27182ee8"),Color("f3bf78"),3,29)
	if b.in_void():
		pic("star",Vector2(edge-381,68),Vector2.ONE*47)
		label("星痕 +%d"%b.rift.dust,Vector2(edge-304,68),23,GOLD)
	elif b.tower:
		label("经验 +%d"%b.xp_gain,Vector2(edge-329,68),24,GOLD)
	else:
		pic("coin",Vector2(edge-384,68),Vector2.ONE*58)
		label(str(b.coins),Vector2(edge-310,68),28,GOLD,4)
	pic("backpack",Vector2(edge-177,68),Vector2.ONE*103)
	pic("pause",Vector2(edge-73,68),Vector2.ONE*94)
	if b.phase==b.Phase.ROAD:
		pic("forward",Vector2(edge-126+sin(clock*5)*12,309),Vector2.ONE*111)
	elif b.phase==b.Phase.LOOT:
		box(Rect2(edge-262,191,228,94),Color("782324"),GOLD,3,21)
		pic("finish",Vector2(edge-213,237),Vector2.ONE*83)
		label("结算",Vector2(edge-116,237),30)
	if b.assist>=0:
		var area=swap_button()
		box(area,Color("1d1731ef"),Color("81eadb"),2,33)
		portrait_at(b.partner,area.position+Vector2(37,36),65)
		label("换位  Q",area.position+Vector2(131,25),23,GOLD,2)
		label(b.display_name(b.team[b.assist])+" Lv.%d"%b.team[b.assist].lv,area.position+Vector2(131,51),15,PAPER,1)
	if b.style.get("tempo",0)>0:
		label("齐鸣  %.1fs"%b.style.tempo,Vector2(inset+122,351),22,Color("adff94"),4)
	elif b.primary().kind==9:
		label("天雷  %d/3"%b.style.charges.get(b.leader,0),Vector2(inset+122,351),22,Color("d4abff"),4)
	if b.combo>0 and b.chain>=2:
		transform(Vector2(inset+124,271 if b.assist>=0 else 242),-.11)
		var punch=1.0+.2*clampf((b.combo-1.64)/.16,0,1)
		label(str(b.chain),Vector2(-40,0),int(64*punch),GOLD,8,Color("73201d"))
		label("连击",Vector2(38,8),32,PAPER,6,Color("73201d"))
		draw_line(Vector2(-81,39),Vector2(-81+b.combo*86,39),GOLD,4,true)
		transform()
	disk(stick,113,Color("12213379"),Color("ffdfa0ca"),4)
	disk(stick,99,Color("23455838"),Color("fff4bf72"),2)
	for side in [-1,1]:
		transform(stick,0,Vector2(side,1))
		draw_colored_polygon(PackedVector2Array([Vector2(94,0),Vector2(68,-19),Vector2(68,19)]),PAPER)
	transform()
	var knob = stick+joystick
	if not touch.values().has("stick"):
		knob.x += axis()*52
	pic("joystick",knob,Vector2.ONE*115,Color(1,1,1,.9))
	for key in controls:
		var c = controls[key]
		var pt = Vector2(c.x,c.y)
		var rad = c.z*(0.91 if touch.values().has(key) else 1.0)
		var charged=key=="call" and b.energy==100
		if charged:
			disk(pt,rad+7+sin(clock*7)*5,Color("ffb03466"),GOLD,4)
		if key=="flare":
			sigil(b.primary().move,pt,rad*2.18)
			if b.spell()[1]!=b.MOVES[b.primary().move][1]:
				pic("el"+b.spell()[1],pt+Vector2(rad*.65,-rad*.65),Vector2.ONE*rad*.76)
		else:
			pic("rage" if charged else key,pt,Vector2.ONE*rad*2.18)
		if key=="call" and b.energy>0:
			draw_arc(pt,rad*.98,-PI/2,-PI/2+TAU*b.energy/100.0,60,GOLD,6,true)
		if key=="call" and b.partner>=0 and not charged:
			pic(portrait(b.partner),pt,Vector2.ONE*rad*1.51)
		var cd = b.cooldown.get(key,0.0)
		if (key=="call" and b.partner<0 and not charged) or (key=="flare" and b.mp<b.cost()):
			disk(pt,rad*.81,Color("0d183184"))
		elif cd>0 and not charged and key not in ["claw","leap"]:
			disk(pt,rad*.81,Color("0d1831af"))
			draw_arc(pt,rad*.76,-PI/2,-PI/2+TAU*(1-cd/b.REUSE[key]),56,GOLD,4,true)
			label("%.1f"%cd,pt,30)
	if b.phase==b.Phase.ROAD:
		var start=0.235 if b.wave==0 else b.arena_start()/W-1.22+.36
		var progress=clampf(((b.hero.x+b.scroll_x)/W-start)/(b.arena_start()/W+.36-start),0,1)
		bar(Vector2(center-164,707),328,18,progress,Color("1d9877"),Color("6effd7"))
		pic(portrait(b.primary().kind),Vector2(center-164+progress*328,686),Vector2.ONE*66)
		pic("boss" if b.wave==2 else "fight",Vector2(center+180,713),Vector2.ONE*83)
		if b.ready:
			label("向右前进",Vector2(center,761),25,GOLD)
	elif b.phase==b.Phase.LOOT:
		pic("pouch",Vector2(center-124,724),Vector2.ONE*75)
		label("走近拾取   ×%d"%b.ground.size(),Vector2(center+28,723),26,PAPER)
	else:
		pic("time",Vector2(center-74,696),Vector2.ONE*38)
		label("%02d:%02d"%[int(b.now/60),int(b.now)%60],Vector2(center+15,696),26,GOLD)
		var ratio=b.frenzy/b.FRENZY_TIME if b.frenzy>0 else b.energy*.01
		bar(Vector2(center-134,734),268,28,ratio,Color("d24417"),GOLD)
		pic("rage",Vector2(center-150,748),Vector2.ONE*63)
		label("%.1f s"%b.frenzy if b.frenzy>0 else "%d%%"%b.energy,Vector2(center,748),22,PAPER)

func menu_icon(key,icon,area,active=true):
	var size_px=minf(area.size.x,area.size.y)
	pic(icon,area.get_center(),Vector2.ONE*size_px,Color.WHITE if active else Color("8778919c"))
	if active:
		buttons[key]=area

func menu_button(key,txt,area:Rect2,active=true,bright=false,px=27):
	var glyph={"back":"close","prev":"prev","next":"next","discard":"trash"}.get(key,"")
	if glyph!="":
		menu_icon(key,glyph,area,active)
		return
	var bg = Color("bf452c") if bright else Color("21455a")
	if not active:
		bg = Color("263545")
	box(area,bg,(GOLD if bright else Color("779aa4")) if active else Color("465667"),2,14)
	if active:
		draw_line(area.position+Vector2(14,4),area.position+Vector2(area.size.x-14,4),Color("ffffff38"),2,true)
	label(txt,area.get_center(),px,PAPER if active else Color("95a7b5"),3 if active else 0)
	if active:
		buttons[key]=area
