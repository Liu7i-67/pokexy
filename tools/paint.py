"""Original artwork for the game. Rebuild from the project root with python tools/paint.py."""
from pathlib import Path
from math import cos,sin,pi
import random,io
import resvg_py
from PIL import Image,ImageOps
R=random.Random(3211)
u=R.uniform
pick=R.choice
def c(color):
    return 'url(#'+color[1:]+')' if color.startswith('@') else ('none' if color=='-' else '#'+color)
def grad(id,*colors,x='0%',y='100%'):
    return f'<linearGradient id="{id}" x2="{x}" y2="{y}">'+''.join(f'<stop offset="{i/(len(colors)-1)}" stop-color="#{v}"/>' for i,v in enumerate(colors))+'</linearGradient>'
def g(t,s,op=1):return f'<g transform="{t}" opacity="{op}">{s}</g>'
def at(x,y,s,z=1,a=0,op=1):return g(f'translate({x} {y}) rotate({a}) scale({z})',s,op)
def prop(f,l='-',w=1,o=1):return f'fill="{c(f)}" stroke="{c(l)}" stroke-width="{w}" opacity="{o}"'
def p(d,*v):return f'<path d="M{d}" {prop(*v)}/>'
def e(x,y,w,h,*v):return f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" {prop(*v)}/>'
def r(x,y,w,h,*v,rad=0):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rad}" {prop(*v)}/>'
def render(name,w,h,s,defs='',zoom=1):
    doc=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" stroke-linecap="round" stroke-linejoin="round"><defs>{defs}</defs>{s}</svg>'
    path=Path('art/'+name+'.png')
    path.write_bytes(resvg_py.svg_to_bytes(svg_string=doc,zoom=zoom,skip_system_fonts=True))
    return Image.open(path)
def shape(pts,*v):return p(' '.join(f'{x:.1f},{y:.1f}' for x,y in pts),*v)
def puff(x,y,w,h,col,n=18):
    a=u(0,6)
    return shape([(x+w*cos(i*2*pi/n+a)*u(.73,1.08),y+h*sin(i*2*pi/n+a)*u(.76,1.1)) for i in range(n)],col)
def crown(x,y,w,h,colors):
    s=puff(x,y,w,h,colors[0],30)
    for _ in range(int(w*.55)):
        f=u(-.96,.96)
        s+=puff(x+w*f,y+h*(u(-.98,.48)*(1-f*f)**.5),u(.08,.26)*w,u(.1,.47)*h,pick(colors[1:]),11)
    return s
def pine(x,y,z,col,light):
    s=p('0 2 Q10 -24 -3 -40 L-11 -76 L-2 -55 Q7 -37 28 -55 L7 -32 L9 2Z',col)
    for a,b,w in [(-9,-71,21),(21,-54,24),(-15,-44,26),(6,-26,31)]:
        s+=puff(a,b,w,10,col,24)+puff(a,b-4,w*.9,6,light,20)
    return at(x,y,s,z)
def pagoda(x,y,z,col,roof,tile,red):
    s=''
    for i in range(5):
        w=67-7*i
        a=-i*41
        s+=r(-w*.6,a-39,w*1.2,42,col)+r(-w*.46,a-26,w*.92,22,red)
        for j in range(-2,3):s+=r(j*w*.19-2,a-28,4,27,col)
        s+=r(-w*.74,a-6,w*1.48,6,roof)
        t=p('0 -34 Q-65 5 -114 -17 Q-92 14 0 9 Q92 14 114 -17 Q65 5 0 -34Z',roof)+p('-114 -17 Q-94 9 0 2 Q91 9 114 -17 Q86 6 0 -24 Q-87 6 -114 -17',tile)+p('-114 -17 Q-94 9 0 2 Q91 9 114 -17','-',col,3)
        s+=g(f'translate(0 {a-35}) scale({w/67} 1)',t)
    s+=p('-5 -224L0 -270L5 -224',roof)+e(0,-243,5,5,col)
    return at(x,y,s,z)
def fog(x,y,z):
    return at(x,y,p('0 0 Q140 -9 158 -18 C131 -25 207 -44 229 -29 C265 -80 361 -65 340 -35 Q397 -42 408 -19 L564 -13 L377 -6 L461 0Z','fffce0')+p('29 10 Q150 3 269 10 L126 14Z','fffce0'),z,0,.78)
def crag(x,y,w,h,dark,light):
    pts=[(x-w*.58,y),(x-w*.47,y-h*.4),(x-w*.35,y-h*.47),(x-w*.27,y-h*.91),(x-w*.18,y-h),(x+w*.12,y-h*.97),(x+w*.26,y-h*.88),(x+w*.41,y-h*.29),(x+w*.68,y)]
    s=shape(pts,dark)
    for j in range(14):
        a=u(-.22,.19)
        s+=shape([(x+w*a,y-h*.95),(x+w*(a+.06),y-h*.93),(x+w*(a+.08),y-h*u(.4,.92))],light)
    s+=crown(x,y-h*.97,w*.34,h*.056,[dark,light,dark])
    for j in range(4):
        s+=pine(x+u(-.22,.22)*w,y-h*.96,u(.15,.55),dark,light)
    return s
def background():
    defs=grad('sky','52bad4','a6e3dd','fff8c7','ffdf97')+grad('mist','83c9c1','ddf0ce','fff2c7')+grad('water','70cecb','def8da')+grad('lake','84d5cb','52b9b7','296676')
    s=r(0,0,2100,810,'@sky')
    for j in range(3):s+=e(1130,198,170-j*34,170-j*34,'fffac8','-',0,.13)
    s+=e(1130,198,82,82,'fffbd6')
    for a,b,z in [(225,141,1.1),(1250,111,.86),(917,236,.59),(670,194,.64),(1630,165,.72),(480,233,.84),(1060,276,.8)]:s+=fog(a,b,z)
    for j in range(21):
        x=j*108
        y=u(175,355)
        s+=p(f'{x-215} 450 Q{x-83} {y+74} {x-49} {y+51} Q{x} {y-45} {x+40} {y+26} Q{x+124} 370 {x+198} 450','@mist')
    for x,w,h in [(225,430,315),(631,280,246),(780,180,165),(1266,175,227),(1530,470,356),(1930,310,320)]:
        s+=crag(x,445,w,h,'78bdbc','93cebf')
    s+=fog(755,322,1.1)+fog(298,277,.72)
    for i in range(13):
        x,y=u(940,1210),u(144,259)
        s+=at(x,y,p('-19 -7 Q-8 -9 0 -1 Q6 -8 20 -9 Q7 -5 0 3 Q-9 -5 -19 -7','366478'),u(.19,.51),u(-16,16))
    s+=pagoda(895,333,.79,'417c81','286076','4a9392','ffe3a2')+pagoda(799,352,.4,'4f8680','347078','63a399','ffdc99')
    s+=crag(862,501,387,178,'43888b','68b3a4')
    for x,y in [(705,368),(994,363),(940,340),(789,334)]:s+=pine(x,y,.72,'386e7b','519a90')
    for x,w in [(839,42),(885,13),(1381,55),(1450,17)]:
        y=349 if x<1000 else 295
        s+=r(x,y,w,480-y,'@water')
        for j in range(12):s+=r(x+u(0,w),y,u(.6,3),u(15,150),'fffedf','-',0,.64)
    s+=r(0,461,2100,349,'@lake')
    for j in range(200):s+=e(u(0,2100),u(464,536),u(4,39),u(.6,2.6),'ddffe1','-',0,.54)
    s+=p('922 482 Q1095 306 1303 462 L1309 489 L1260 489 Q1110 339 958 489Z','34757a')
    for j in range(28):
        a=j/27
        x=920+389*a
        y=467-344*a*(1-a)-16*a
        s+=r(x,y-18,4,32,'226073')
    s+=p('920 450 Q1113 270 1310 434','-','326473',5)+p('920 463 Q1113 283 1310 447','-','b65541',7)+p('920 469 Q1113 289 1310 453','-','fcbb6a',2)
    for a,b,h in [(488,491,156),(127,531,251),(1595,526,221),(1852,501,355)]:
        s+=crag(a,b,550,h,'236075','378581')
        for i in range(9):
            x=a+u(-193,190)
            y=b-h+u(-3,46)
            s+=pine(x,y,u(.6,1.32),'21596a','327a7a')
    for i in range(2):
        for j in range(15):
            x=(j*58+65) if i==0 else 2080-j*56
            y=447+u(-17,17)+j*4
            s+=crown(x,y,89,49,['155464','1f7067','398c6e','60a869'])
    render('valley',2100,810,s,defs)
def lantern(x,y,z):
    s=p('0 -109 V0 M0 39 V85','-','692e32',4)+r(-4,52,8,35,'e03b26')+e(0,24,22,26,'@lan','712b27',3)
    s+=e(0,24,13,25,'-','ff9f39',2)+e(-5,19,4,11,'ffeb83')+r(-13,-4,26,8,'522d30')+r(-12,45,24,7,'672933')+r(-10,47,20,3,'ffbc44')+e(0,57,5,5,'ffb83c')
    return at(x,y,s,z)
def frame():
    defs=grad('lan','ee442b','ff9e34','f13519')+grad('rock','395565','192c41','0d2335')+grad('road','f7cb86','ddb073','a77257')
    s=''
    for flip in [False,True]:
        a=p('120 544 Q400 231 180 -44 L429 -55 Q313 258 623 78 Q565 150 433 177 L590 181 Q497 213 403 199 Q387 327 471 511Z','392e38')
        a+=p('357 287 Q322 114 393 -23 L448 -8 Q377 149 597 78 Q514 168 399 145 L419 334Z','593c3b')
        a+=p('140 12 Q433 114 652 55 L807 -37 M460 75 Q563 137 712 95','-','442937',14)
        a+=lantern(530,151,1.06)+lantern(622,115,.65)
        for j in range(31):
            x=u(100,769)
            y=112-x*.18+u(-48,42)
            a+=crown(x,y,u(51,134),u(32,87),['9a3032','cb3926','e94d20','ff7924','ffa934'])
        for j in range(130):
            x=u(384,739)
            y=171-x*.16+u(0,53)
            a+=at(x,y,p('0 0L-10 -2L-6 -6L-14 -14L-3 -10L0 -20L3 -9L13 -12L8 -4L12 0Z',pick(['e54420','ffc249','fa7323'])),u(.4,1),u(0,360))
        for j in range(10):a+=crown(u(245,627),u(465,510),u(50,95),u(23,52),['15364b','275865','427d61','a1b545'])
        s+=g('translate(2100 0) scale(-1 1)',a) if flip else a
    s+=r(0,534,2100,276,'@rock')
    for row in range(3):
        x=-u(0,180)
        while x<2100:
            w=u(104,218)
            y=594+row*79
            s+=r(x,y,w,78,'@rock','132538',4,rad=7)
            s+=p(f'{x+2} {y+17} l18 -14 h{w-26} l-16 7Z','52717a')
            x+=w
    s+=r(0,505,2100,87,'@road')
    x=-80
    while x<2100:
        w=u(100,200)
        s+=p(f'{x} 589 l{(1050-x)*.075} -84','-','805451',3)
        s+=r(x,586,w,28,'64414a','392f40',3,rad=6)+r(x+3,586,w-6,10,'e8ac68',rad=4)+r(x+8,585,w-16,5,'ffe497',rad=2)
        x+=w
    s+=r(0,531,2100,2,'ae7757')+r(0,507,2100,3,'ffe49b')
    for i in range(560):s+=e(u(0,2100),u(511,581),u(1,14),u(.5,1.8),pick(['c69059','ffe59a','b87648']),'-',1,.56)
    for i in range(190):
        x=u(0,2100)
        s+=p(f'{x} 511 q-5 -21 -16 -22 l15 9 l6 -20 l4 22 l16 -13 l-13 22Z',pick(['7a9b3e','b2c444','f4cf5e']))
    for j in range(34):
        x=j*68
        s+=crown(x,u(615,643),u(46,102),u(15,38),['153e48','216056','3c805e','4a8852'])
        if j%2:
            a=u(20,97)
            s+=p(f'{x} 620 q36 {a*.6} 12 {a}','-','438458',3)
            for k in range(6):s+=e(x+19+(-1)**k*7,627+k*a/6,8,6,pick(['459659','77a54b']))
    for j in range(33):s+=crown(j*67,u(801,844),u(77,143),u(35,83),['0c1c30','0c2338','122c3d'])
    render('garden',2100,810,s,defs)
if __name__=='__main__':
    background()
    frame()
