extends RefCounted
# Drawing only. All phases come from the battle or the journal's preview clock.
const LIGHT=Color("fffbe3")
const CORE={"火":"ff4729","冰":"52baff","木":"35b775","水":"147fec","金":"ffab1a","风":"21cda9","雷":"9750ff","土":"e37836"}

static func facet(g,at,axis,w,color,shine):
	var side=axis.orthogonal().normalized()*w
	var middle=at+axis*.38
	g.draw_colored_polygon(PackedVector2Array([at,middle-side,at+axis,middle+side]),color)
	g.draw_colored_polygon(PackedVector2Array([at,middle-side,at+axis]),shine)

static func arc_bolt(g,start,end,t,scale_by=1.0):
	var path=PackedVector2Array([start])
	var normal=start.direction_to(end).orthogonal()
	for i in range(1,10):
		var p=start.lerp(end,i*.1)
		p+=normal*(sin(i*16.7+floorf(t*8)*2.3)*19+cos(i*2.5)*7)*scale_by
		path.append(p)
	path.append(end)
	for w in [24,11,4]:
		var c=Color("8b42ff55") if w==24 else (Color("c780ff") if w==11 else LIGHT)
		g.draw_polyline(path,Color(c,c.a*(1-t)),w*scale_by,true)

static func seal(g,at,el,t):
	var c=Color(g.b.COLORS[el],1-t)
	var radius=34+62*(1-pow(1-t,3))
	g.transform(at,t*1.7,Vector2.ONE)
	for r in [radius,radius*.84]:
		g.draw_arc(Vector2.ZERO,r,0,TAU,56,c,3,true)
	for i in 8:
		var d=Vector2.RIGHT.rotated(i*TAU/8)
		facet(g,d*radius*.77,d*radius*.43,5,c,Color(LIGHT,1-t))
		g.draw_arc(Vector2.ZERO,radius*.63,i*TAU/8,i*TAU/8+.52,10,c,5,true)
	g.transform()
	g.pic("el"+el,at,Vector2.ONE*59,Color(1,1,1,1-t))

static func blade(g,at,angle,size):
	g.transform(at,angle,Vector2.ONE*size)
	g.draw_line(Vector2(-85,0),Vector2(-18,0),Color("81374a"),9,true)
	g.draw_line(Vector2(-80,0),Vector2(-28,0),g.GOLD,4,true)
	facet(g,Vector2(-49,0),Vector2(113,0),13,Color("ffb222"),LIGHT)
	for i in [-1,1]:
		facet(g,Vector2(-47,0),Vector2(25,i*27),8,Color("ff8f28"),g.GOLD)
	g.disk(Vector2(-40,0),7,Color("cb3c33"),LIGHT,2)
	g.transform()

static func projectile(g,at,el,angle,time,size=1.0):
	var c=Color(g.b.COLORS[el])
	var core=Color(CORE[el])
	var phase=time*12
	g.transform(at,angle,Vector2.ONE*size)
	g.pic("radiance",Vector2.ZERO,Vector2(199,163),Color(core,.91))
	g.pic("radiance",Vector2(-69,0),Vector2(204,91),Color(c,.53))
	for sign_y in [-1,1]:
		var path=PackedVector2Array()
		for j in 13:
			var p=j/12.0
			path.append(Vector2(-155*p,sign_y*(10+17*sin(phase-p*6))*(1-.6*p)))
		g.draw_polyline(path,Color(core,.47),12,true)
		g.draw_polyline(path,Color(c,.93),4,true)
	for j in 10:
		var progress=fposmod(j*.371+time*2.5,1)
		var pos=Vector2(-progress*183,cos(phase*.56+j*5)*(16+23*progress))
		g.draw_line(pos,pos+Vector2(17,0),Color(LIGHT,1-progress),4,true)
	match el:
		"火":
			for i in range(-2,3):
				var length=114-24*abs(i)+17*sin(i+phase)
				var end=Vector2(-length,i*21+13*cos(i*4+phase))
				facet(g,Vector2(27,0),end,17,core,Color("ff9224"))
			g.disk(Vector2.ZERO,35,Color("ff9d15"),core,4)
			g.disk(Vector2(6,0),24,LIGHT,g.GOLD,5)
			g.draw_arc(Vector2.ZERO,44,-1.8,1.8,30,g.GOLD,5,true)
		"雷":
			for j in [-1,1]:
				arc_bolt(g,Vector2(-146,j*27),Vector2(23,0),fposmod(time,.36),.73)
			g.disk(Vector2.ZERO,28,core,c,4)
			g.spell_shape(el,24)
		"风":
			for i in 3:
				var center=Vector2(-62-i*13,0)
				var span=1.05-i*.17
				g.draw_arc(center,90,-span,span,34,core,14-i*3,true)
				g.draw_arc(center,93,-span,span,34,LIGHT,4,true)
			for j in [-1,1]:
				facet(g,Vector2(6,j*37),Vector2(-75,j*41),9,c,LIGHT)
		"冰":
			for j in [-1,1,0]:
				facet(g,Vector2(-69,j*44),Vector2(124-abs(j)*27,-j*36),18,core,LIGHT)
			for i in 6:
				var d=Vector2.RIGHT.rotated(i*TAU/6+phase*.35)
				facet(g,d*17,d*37,6,c,LIGHT)
		"金":
			g.transform()
			blade(g,at,angle,size)
			for j in [-1,1]:
				blade(g,at+Vector2(-54,j*(35+6*sin(phase))).rotated(angle)*size,angle,.61*size)
		"木":
			for i in 8:
				var d=Vector2.RIGHT.rotated(i*TAU/8+phase*.45)
				facet(g,Vector2.ZERO,d*(51 if i%2 else 39),13,core,c)
			for i in 5:
				var d=Vector2.RIGHT.rotated(i*TAU/5-phase*.37)
				g.disk(d*14,11,Color("ff8ba8"),LIGHT,2)
			g.disk(Vector2.ZERO,10,g.GOLD,LIGHT,2)
		"水":
			g.disk(Vector2.ZERO,32,core,LIGHT,3)
			for i in 3:
				var a=i*TAU/3+phase*.5
				g.draw_arc(Vector2.ZERO,41,a,a+1.6,25,c,10,true)
				g.draw_arc(Vector2.ZERO,37,a,a+1.4,25,LIGHT,3,true)
				g.disk(Vector2.RIGHT.rotated(a+1.7)*41,8,c,LIGHT,2)
			g.disk(Vector2(9,-11),9,LIGHT)
		"土":
			for i in 6:
				var d=Vector2.RIGHT.rotated(i*TAU/6+phase*.34)
				facet(g,d*28,d*28,10,core,g.GOLD)
			g.disk(Vector2.ZERO,31,Color("ab492e"),g.GOLD,5)
			g.pic("el土",Vector2.ZERO,Vector2.ONE*57)
	g.transform()

static func impact(g,at,el,t,preview=false):
	var c=Color(g.b.COLORS[el],1-t)
	var core=Color(CORE[el],1-t)
	var white=Color(LIGHT,1-t)
	g.pic("radiance",at,Vector2.ONE*(182+151*t),Color(c,.78*(1-t)))
	var expansion=1-pow(1-t,4)
	var r=26+expansion*70
	match el:
		"雷":
			arc_bolt(g,at+Vector2(36,-108 if preview else -278),at,t)
			for j in [-1,1]:
				arc_bolt(g,at+Vector2(18,-74 if preview else -144),at+Vector2(j*r,-34),t,.57)
		"冰","土":
			for i in range(-2,3):
				var axis=Vector2(i*24,-(155-abs(i)*27)*expansion)
				facet(g,at+Vector2(i*19,59),axis,23,core,white if el=="冰" else c)
		"金":
			for j in [-1,1]:
				var axis=Vector2(j*r,r*.86)
				facet(g,at-axis,axis*2,12,core,white)
		"水","风":
			for i in 3:
				g.transform(at+Vector2(0,44-i*43),-.2,Vector2(1,.36))
				g.draw_arc(Vector2.ZERO,r-i*7,t*6+i,t*6+i+5.2,39,c,11,true)
				g.draw_arc(Vector2.ZERO,r-i*7,t*6+i,t*6+i+3.9,29,white,4,true)
			g.transform()
		"火","木":
			for i in 10:
				var d=Vector2.RIGHT.rotated(i*TAU/10+t*.6)
				facet(g,at+d*r*.5,d*r*.68,12,core,white if el=="火" else c)
	for i in 9:
		var dir=Vector2.RIGHT.rotated(i*2.4)
		var p=at+dir*r*(1+sin(i*13)*.45)
		g.disk(p,5*(1-t),white)

static func status(g,f,at):
	if f.get("bind",0)>0:
		var ice=f.bound_by=="冰"
		var c=Color(g.b.COLORS[f.bound_by])
		for j in [-1,1]:
			g.transform(at+Vector2(0,20),j*.29,Vector2(1,.35))
			g.draw_arc(Vector2.ZERO,60,0,TAU,48,c,6,true)
			g.transform()
			facet(g,at+Vector2(j*45,54),Vector2(j*18,-97 if ice else -48),12,c,LIGHT)
	if f.get("sword_delay",0)>0:
		var t=1-f.sword_delay/.34
		blade(g,at+Vector2(0,-165*(1-t*t)),PI*.5,1.2)

# The same brief gesture appears at the caster's socket and in the bestiary.
static func signature(g,k,at,face,t):
	var tint=Color(g.b.COLORS[g.b.ELEMENT[k]],1-t)
	var ivory=Color(LIGHT,1-t)
	var r=18+54*(1-pow(1-t,3))
	g.transform(at,0,Vector2(face,1))
	match k:
		30:
			g.disk(Vector2.ZERO,r,Color(tint,.17*(1-t)),ivory,3)
			g.draw_arc(Vector2.ZERO,r*.88,-2.7,-1.9,24,ivory,5,true)
		31:
			for i in 3:
				var center=Vector2(14-i*15,24-i*13)
				g.draw_arc(center,r-i*5,-PI,-.12,40,tint,9,true)
				g.draw_arc(center,r-i*5,-PI,-.12,40,ivory,2,true)
		32:
			for i in 7:
				var d=Vector2.RIGHT.rotated((i-3)*.29)
				facet(g,d*r*.49,d*r*(.6+.41*sin(2.4*i)),8,tint,ivory)
		33:
			for i in range(-1,2):
				var pt=Vector2(39+i*44,-r+abs(i)*33)
				g.box(Rect2(pt-Vector2(12,16),Vector2(24,32)),tint,ivory,2,8)
				g.draw_line(pt+Vector2(0,16),pt+Vector2(0,26),ivory,3)
		34:
			for i in 5:
				g.transform(at,TAU*i/5+t,Vector2(1,.58))
				g.disk(Vector2(r*.66,0),r*.38,Color("ff86a4",1-t),ivory,2)
		35:
			var points=PackedVector2Array()
			for i in 7:
				points.append(Vector2.RIGHT.rotated(i*TAU/6+t)*r)
			g.draw_polyline(points,tint,7,true)
			g.draw_polyline(points,ivory,2,true)
		36:
			g.draw_arc(Vector2.ZERO,r,-1.75+t,2.4+t,41,tint,13,true)
			facet(g,Vector2.RIGHT.rotated(2.4+t)*r,Vector2(21,-38),10,tint,ivory)
		37:
			for j in [-1,1]:
				for i in 3:
					facet(g,Vector2(r*.66,0),Vector2(-r*(1.6-i*.31),j*(i+1)*r*.32),7,tint,ivory)
		38:
			for i in 6:
				var d=Vector2.RIGHT.rotated(i*PI/3)
				facet(g,d*r*.4,d*r*.87,8,tint,ivory)
		39:
			var line=PackedVector2Array()
			for i in 6:
				var d=Vector2.RIGHT.rotated(i*TAU*.4+t)
				line.append(d*r)
				g.disk(d*r,5,ivory)
			g.draw_polyline(line,tint,3,true)
	g.transform()
