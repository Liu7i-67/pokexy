extends RefCounted
const Ascent=preload("res://src/ascent.gd")
const COLORS=[Color("ffbc70"),Color("71ffda"),Color("c7b1ff")]

static func menu(g):
	g.heading("踏云寻秘","二段跳攀登  ·  失足回到最高落脚点  ·  首领随等级成长")
	for i in Ascent.ROUTES.size():
		var r=Ascent.ROUTES[i]
		var x=314+406*i
		g.band(x-190,181,380,459)
		g.draw_texture_rect_region(g.textures.peaks,g.area(x-179,194,358,171),Rect2(0,240*i,475,240))
		g.beast(r.boss,x,288,133)
		g.label(r.name,g.pos(x,335),30,g.GOLD)
		g.txt(["初登  ·  固定云阶","进阶  ·  浮动云阶","险峰  ·  高台连跳"][i],x,396,23,COLORS[i])
		g.txt("共 %d 阶   ·   第 %d 阶有符印"%[r.steps.size()-1,r.seal],x,439,22)
		g.line(x-159,471,318)
		var times=g.b.ascent_times
		var cleared=times.has(r.secret)
		g.txt("峰顶   "+("%.1f 秒"%times[r.name] if times.has(r.name) else "尚未登顶"),x,504,22,g.GOLD)
		g.txt(r.secret+"   %.1f 秒"%times[r.secret] if cleared else "秘境   未攻破",x,546,22,g.AQUA)
		g.txt(r.hint,x,596,21,g.MUTED)
		g.use_button("climb"+str(i),"开始攀登",x-150,649,300,67,true)
	g.txt("点亮三盏灯，获胜加送融灵石。秘境首领有 %d%% 概率掉天令。"%Ascent.RARE_CHANCE,720,738,20,g.GOLD)

static func field(g,shake):
	var b=g.b
	var a=b.ascent
	var progress=a.offset/(a.top()*a.route.rise)
	var center=Vector2(g.W*.5+(b.hero.x/g.W-.5)*-70,330+progress*150)
	var scene=a.route.scene+("_shrine" if a.secret else "")
	if g.ascent_scene!=scene:
		g.textures.ascent_bg=load("res://art/"+scene+".png")
		g.ascent_scene=scene
	g.pic("ascent_bg",center+shake,Vector2(maxf(g.W+100,1900),960))
	var glow=COLORS[a.index]
	for i in 31:
		var x=fposmod(i*345.3+sin(i+g.clock)*34,g.W)
		var y=fposmod(i*101.5-g.clock*(24+i)+a.offset*.5,855)-20
		g.disk(Vector2(x,y),4+i%3,Color(glow,.25))
		g.disk(Vector2(x,y),1+i%3,g.PAPER)
	if not b.climbing():
		g.pic("terrace",Vector2(g.W/2,573)+shake,Vector2(maxf(2101,g.W+100),480),glow.lightened(.4))
		if a.secret and not b.foes.is_empty():
			var f=b.foes[0]
			var at=Vector2(f.x,f.y-110)
			for j in 8:
				var angle=g.clock*.5+j*PI/4
				g.draw_arc(at,146,angle,angle+.47,20,glow,4,true)
				g.disk(at+Vector2.from_angle(angle)*146,6,g.GOLD)
		return
	g.draw_rect(Rect2(0,0,g.W,810),Color("0b163838"))
	for i in a.route.steps.size():
		var p=a.point(b,i,b.now)
		if p.y<0 or p.y>875:
			continue
		var lit=i==a.standing
		if i in a.route.drift:
			for side in [-1,1]:
				var tip=p+Vector2(side*(a.span(i)*.5+8),9)
				g.draw_polyline(PackedVector2Array([tip+Vector2(0,-8),tip+Vector2(10*side,0),tip+Vector2(0,8)]),g.PAPER,4,true)
		if i==a.route.seal:
			for j in 2:
				g.transform(p-Vector2(0,8),0,Vector2(1,.25))
				g.draw_arc(Vector2.ZERO,102+j*14,0,TAU,50,g.GOLD,7,true)
				g.transform()
			if not lit:
				g.pic("shrine",p-Vector2(0,44),Vector2.ONE*84)
		elif i==a.top():
			g.pic("flag",p-Vector2(0,48),Vector2.ONE*96)
		elif i in Ascent.LIGHTS and i not in a.lights:
			var at=p-Vector2(0,48+5*sin(g.clock*4+i))
			g.disk(at,32,Color("ffc44442"))
			g.pic("star",at,Vector2.ONE*54,g.GOLD)
		g.pic("cloud_ledge",p+Vector2(0,32),Vector2(a.span(i)*1.06,74),g.GOLD if lit or i==a.route.seal else Color.WHITE)
		g.label(str(i),p+Vector2(0,25),21,g.PAPER,5)

static func guide(g):
	var b=g.b
	var a=b.ascent
	var center=g.W/2
	var next="跳到高处再跳一次，向上攀登" if a.highest==0 else "金色符印通往秘境" if a.highest<a.route.seal else "继续向上，挑战峰顶"
	if a.standing==a.route.seal:
		next="依次点按  ·  "+"  →  ".join(a.route.code.map(func(key): return Ascent.KEYS[key]))
		if b.now<a.until and a.progress==0:
			g.label(a.message,Vector2(center,618),23,g.GOLD)
		var target=g.controls[a.route.code[a.progress]]
		g.draw_arc(Vector2(target.x,target.y),target.z+8+sin(g.clock*6)*4,0,TAU,64,g.GOLD,6,true)
	elif a.standing in Ascent.LIGHTS and a.standing not in a.lights:
		next="走到星灯下，点亮它"
	elif b.now<a.until:
		next=a.message
	g.box(Rect2(center-242,656,484,128),Color("14162bee"),COLORS[a.index],2,24)
	g.label(next,Vector2(center,690),23,g.GOLD,0)
	g.bar(Vector2(center-203,716),406,12,float(a.camera_step)/a.top(),Color("1c917e"),COLORS[a.index])
	g.label("第 %d / %d 阶     灯 %d / 3     %.1f 秒"%[a.camera_step,a.top(),a.lights.size(),b.now],Vector2(center,756),22,g.PAPER,0)
