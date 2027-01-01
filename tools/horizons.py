"""Paint the twelve island panoramas and corresponding map miniatures.
Run from project root after the original art scripts. No external artwork.
"""
from math import sin, cos, pi
import io
import numpy as np
from PIL import Image, ImageFilter
import resvg_py
from paint import R, pick, u, p, e, g, r, at, shape, grad, pagoda, pine, crown
import archipelago as atlas

# upper sky, light on the horizon, distant rock, nearby rock, ink, reflected light, sun
PALETTES = {
    'valley': '1684ac ffe3a0 81b3a0 367b7e 193850 f15c2b fffdd0',
    'gate': '672d74 ffbe7a c86967 8a405d 372042 f24531 fff3b2',
    'moon': '101541 9186d0 635c9c 3a3972 1c183f d2a0ff e1faff',
    'spring': '036076 d9fac2 75b5a1 298884 103b43 a9e146 fdfec3',
    'snow': '3863a7 ffe0d2 9ebfe5 4778b2 233666 dcfaff ffffff',
    'summit': '150f49 ea89be 825fa3 56397b 211337 9868fc fff5b3',
    'tide': '0661a7 a0ffea 38bdbf 167794 123456 ff8365 fff8cf',
    'kiln': '271645 fc7063 b33f51 742844 251538 fd5425 ffe87d',
    'peach': '994d91 ffe4b9 d88393 924671 42234a ff92b3 fff6d7',
    'dunes': 'be4c46 ffe697 f1a75e a35c52 48253f ffba55 fffacc',
    'aurora': '061746 5791cb 4d78b1 305289 141a49 5af2d1 d9fffd',
    'astral': '140d40 7150a5 514888 35306f 171336 8bc9ff fff3c3',
    'tower': '201553 f27d87 9a5388 603270 211939 fea45a ffed87',
    'realm': '105081 ffc575 709eac 356795 172e53 ff763c fff2b6',
}
def blend(a,b,t):
    return ''.join(f'{round(int(a[j:j+2],16)*(1-t)+int(b[j:j+2],16)*t):02x}' for j in (0,2,4))

def glow(name,col):
    return f'<radialGradient id="{name}"><stop stop-color="#{col}"/><stop offset=".42" stop-color="#{col}" stop-opacity=".35"/><stop offset="1" stop-color="#{col}" stop-opacity="0"/></radialGradient>'

def stars(n):
    s=''
    for j in range(n):
        x,y=u(0,2100),u(0,370)
        s+=e(x,y,u(.6,1.65),1.2,'ffffff','-',0,u(.3,.96))
        if j%12==0:
            s+=at(x,y,e(0,0,24,24,'@halo')+p('0 -12L2 -2L9 0L2 2L0 12L-2 2L-9 0L-2 -2Z','fffde0'),u(.24,.86))
    return s

def lantern(x,y,z):
    s=e(0,0,90,90,'@amber')+r(-13,-18,26,36,'@lamp','ffbf63',1,rad=7)
    s+=r(-10,-20,20,4,'782344')+r(-10,16,20,4,'722044')+r(-2,20,4,13,'ffc866')
    s+=e(0,3,9,11,'@halo')
    return at(x,y,s,z)

def boat(x,y,z):
    return at(x,y,p('-106 -15Q-36 2 100 -14L78 9H-80Z','212445','f7c982',3)
              +p('-8 -8V-142M42 -10V-97','-','39284a',4)
              +p('-13 -133Q-75 -84 -84 -32Q-52 -23 -13 -26ZM-2 -126Q29 -92 24 -32H-2ZM47 -90Q78 -62 81 -35H47Z','@sail','ffe092',2)
              +p('-10 -138L-68 -146L-40 -134L-63 -129Z','d74733')+e(0,12,126,3,'fffddd'),z)

def arches(x,y,z,ink,lit):
    s=p('-94 14V-84Q-16 -174 94 -84V14H54V-56Q0 -113 -54 -56V14Z',ink,lit,3)
    for side in [-1,1]:
        s+=r(side*72-14,-112,28,126,ink,lit,2)+r(side*72-19,-99,38,13,lit)
        s+=p(f'{side*72-19} -114l19 -36l19 36Z',ink,lit,2)
    return at(x,y,s,z)

def blossom(x,y,z,dark,col):
    s=p('-14 5C35 -37 -68 -52 -43 -119L-9 -80L-16 -137L18 -74L75 -111Q62 -68 10 -54L13 -26L59 -41L14 -14L10 4Z',dark)
    colors=[blend(col,dark,.42),blend(col,dark,.18),col,blend(col,'fff7d8',.42)]
    for a,b,w in [(-63,-101,58),(43,-106,63),(-24,-132,66),(0,-96,51),(96,-80,41)]:
        s+=crown(a,b,w,w*.52,colors)
        for _ in range(35):
            s+=e(a+u(-w,w),b+u(-w*.5,w*.59),u(1,5),u(1,3),pick(colors[1:]))
    return at(x,y,s,z)

def glacier(x,y,z,col,light):
    s=''
    for i in range(8):
        h=u(.4,1.3)
        s+=at(0,0,p('-35 0L-25 -104L0 -152L28 -106L35 0Z',col,light,1)
              +p('0 -152L-3 -87L-35 0L-25 -104Z',light,'-',1,.7)
              +p('-25 -104L-3 -87L28 -106L0 -152Z',light,'-',1,.6),h,u(-55,55))
    return at(x,y,s,z)

def wheel(x,y,z,col):
    s=e(0,0,96,96,'-',col,2)+e(0,0,84,84,'-',col,1)+e(0,0,66,66,'-',col,3)
    for j in range(24):
        s+=at(0,0,p('0 -80L-4 -93L0 -114L4 -93Z',col),1,j*15) if j%3==0 else at(0,0,r(-1,-92,2,7,col),1,j*15)
    s+=p('0 -60L10 -10L48 0L10 10L0 60L-10 10L-48 0L-10 -10Z',col)
    return at(x,y,s,z)

def feature(name,x,y,z,rock,ink,col,light):
    if name=='tide':
        return boat(x,y,z)
    if name=='kiln':
        s=pagoda(x,y,z*.57,ink,ink,rock,light)
        for q in [-1,1]:
            s+=lantern(x+q*z*57,y-52*z,z)
        return s
    if name=='peach':
        return blossom(x,y,z*.87,ink,col)
    if name=='dunes':
        return arches(x,y,z,rock,light)
    if name=='aurora':
        return glacier(x,y,z*.78,rock,light)
    if name=='astral':
        return wheel(x,y-62*z,z*.84,light)+e(x,y-62*z,90*z,90*z,'@halo','-',0,.6)
    return pagoda(x,y,z*.6,rock,ink,blend(rock,col,.32),light)

def ridge(y,amp,color,edge,sandy=False):
    s=''
    for i in range(14):
        x=i*180-90
        if sandy:
            s+=at(x,y,p('-390 62Q-110 -31 64 -105Q112 -113 372 67Z',color)+p('64 -105Q-27 -6 -47 41L-377 55Q-114 -29 64 -105',edge),u(.58,1.2))
            continue
        h=u(.42,1.15)*amp
        w=u(90,190)
        pts=[(x-w*1.55,y+45)]
        for j in range(-30,31):
            k=j/30
            a=(1-abs(k)**1.64)**2
            pts.append((x+w*k+sin(6*k)*9,y-h*a+u(-7,7)))
        s+=shape(pts+[(x+w*1.55,y+45)],color)
        s+=shape(pts[10:32]+[(x-w*.29,y-h*.5),(x-w*.22,y-h*.56),(x-w*.6,y-h*.12)],edge,'-',0,.41)
    return s

def panorama(name):
    R.seed(170+list(PALETTES).index(name))
    sky,mist,far,near,ink,col,light=PALETTES[name].split()
    defs=grad('sky',sky,blend(sky,mist,.55),mist,mist)+glow('halo',light)+glow('amber','ff9c32')
    defs+=grad('sail','ffffee','ffd487','e7754d')+grad('lamp','f03e17','ffad31','fff7a4')
    defs+=grad('sea',blend(near,mist,.6),near,ink)+grad('mist',mist,mist)
    s=r(0,0,2100,810,'@sky')
    night=name in ['moon','summit','kiln','aurora','astral','tower']
    if night:s+=stars(510)
    if name in ['aurora','astral']:
        for j in range(180):
            y=215-j*.91
            s+=p(f'0 {y}C640 {y-266} 812 {y+224} 1350 {y-3}S1820 {y-66} 2120 {y+12}','-',col,2,.38*(1-j/180)**2)
    x={'valley':1280,'moon':1050,'realm':723,'kiln':1220,'astral':1070,'tower':1050}.get(name,847)
    y=207 if night else 235
    radius=107 if night else 77
    s+=e(x,y,484,438,'@halo','-',0,.8)+e(x,y,radius,radius,light)
    if name=='astral':s+=e(x,y,99,99,sky)+wheel(x,y,1.58,light)
    if name in ['tower','moon']:s+=wheel(x,y,1.39,light)
    if name=='summit':
        for i in range(4):
            bolt=f'{u(490,1570)} -12'+''.join(f'l{u(-64,48)} {u(22,47)}' for _ in range(10))
            for w,a in [(25,.07),(9,.22),(2,.95)]:s+=p(bolt,'-','f5e9ff',w,a)
    if name in ['gate','kiln','realm']:
        for _ in range(62):s+=lantern(u(170,1930),u(47,380),u(.1,.63))
    for _ in range(72):
        s+=e(u(0,2100),u(130,335),u(13,218),u(.6,4),light,'-',1,u(.04,.28))
    for layer,tone in enumerate([blend(far,mist,.41),far,near]):
        y=319+layer*45
        s+=ridge(y,137+layer*6,tone,blend(tone,mist,.56),name=='dunes')
        if layer==1:
            for i in range(13):
                xx=i*179+u(-76,76)
                if abs(xx-x)<148:continue
                if name in ['snow','aurora']:s+=glacier(xx,376,u(.6,1.1),tone,light)
                elif name=='dunes':s+=arches(xx,364,u(.45,.72),tone,mist)
                elif name!='tide':s+=pagoda(xx,345,u(.26,.56),tone,tone,blend(tone,mist,.25),mist)
        s+=r(0,y-22,2100,334,mist,'-',1,.17)
        for j in range(19):s+=e(u(0,2100),u(y-52,y+17),u(125,373),u(12,32),'@halo','-',0,.18)
    s+=r(0,398,2100,412,'@sea')
    for j in range(620):
        xx=u(0,2100)
        s+=e(xx,u(398,635),u(3,75),u(.4,1.9),light,'-',0,u(.07,.8 if abs(xx-x)<129 else .37))
    if name in ['gate','valley','realm','peach']:
        s+=p('430 409Q930 207 1555 416L1555 436Q930 250 430 433Z',near,ink,3)
        for i in range(41):
            xx=430+i*28
            yy=310+.000323*(xx-974)**2
            s+=r(xx,yy-27,5,25,ink)+r(xx-1,yy-28,8,4,light)
            s+=r(xx,yy-18,29,5,ink)
    if name in ['tide','realm','valley']:s+=boat(1025,408,.63)
    if name=='moon':
        for j in range(5):
            s+=e(1050,400-j*5,258-j*21,13,near,light,1)
        s+=pagoda(1050,381,.75,ink,ink,near,light)
    if name in ['summit','tower']:
        s+=pagoda(1050,409,1.03,ink,ink,near,light)
    if name=='gate':
        s+=p('809 425V170H852V425M1243 425V170H1286V425',ink)
        s+=p('725 128Q1060 205 1370 128L1325 172Q1050 220 766 172Z',ink,light,4)
        s+=r(773,216,549,16,ink)+wheel(1048,196,.48,light)
    if name=='kiln':
        for j in range(15):
            s+=pagoda(675+j*55,403,u(.21,.44),near,ink,near,light)
            s+=lantern(676+j*55,242+45*sin(j*pi/14),.53)
    for xx,z in [(586,1.62),(1470,1.28),(1634,.86)]:
        s+=feature(name,xx,397,z,near,ink,col,light)
    for side in [-1,1]:
        foreground=''
        for i in range(8):
            xx=i*85
            h=u(60,110)+max(0,295-i*53)
            yy=471-h
            foreground+=p(f'{xx-85} 544V{yy+28}l70 -46l80 10l40 86v{h}Z',ink)
            for j in range(6):
                foreground+=at(xx+u(-66,33),yy+u(5,66),p('0 0L24 -5L36 54L29 43L23 87L13 69Z',near,'-',1,u(.14,.43)),u(.56,1.3))
            foreground+=pine(xx,yy,u(.75,1.61),ink,near)
            foreground+=crown(xx,yy,64,16,[ink,ink,blend(ink,near,.57),near])
            if name=='spring':
                for j in range(5):
                    bamboo=r(0,-420,12,438,ink)
                    for n in range(6):
                        bamboo+=r(-2,-n*72,16,6,near)+at(0,-n*72,p('0 0Q34 -32 82 -25L27 -13L72 -4Z',ink),1,u(-38,38))
                    foreground+=at(xx+j*19,456,bamboo,u(.5,1.4),u(-14,10))
        if name in ['valley','peach','realm','gate','kiln','moon']:
            foreground+=blossom(340,338,2.28,ink,col)
            for i in range(7):
                foreground+=crown(i*102,3+u(-36,29),145,94,[ink,blend(col,ink,.48),col,blend(col,light,.26)])
            foreground+=r(512,0,3,149,ink)+lantern(513,169,1.42)
        if name in ['snow','aurora','astral']:foreground+=glacier(299,410,1.98,near,col)
        s+=g('translate(2100 0) scale(-1 1)' if side>0 else 'translate(0 0)',foreground)
    if not night:
        for i in range(13):s+=at(1064+i*24,145+sin(i*.9)*17+u(-20,28),p('-14 -6Q-3 -5 0 0Q5 -8 15 -9Q4 -5 0 4Z',ink),u(.24,.83))
    for j in range(155):
        xx,yy=u(0,2100),u(35,500)
        s+=e(xx,yy,2,2,light,'-',1,u(.16,.92))
        if j%4==0:s+=e(xx,yy,14,14,'@halo','-',1,.48)
    # Light haze softens the fighting lane behind the silhouettes.
    s+=e(1050,410,845,151,'@halo','-',0,.22)
    paint(name,2100,810,s,defs)

def paint(name,w,h,s,defs):
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}"><defs>{defs}</defs>{s}</svg>'
    img=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=svg,zoom=1.5,skip_system_fonts=True))).convert('RGB')
    img=img.resize((w,h),Image.Resampling.LANCZOS)
    a=np.asarray(img,dtype=np.float32)
    bloom=np.asarray(img.filter(ImageFilter.GaussianBlur(15)),dtype=np.float32)
    a+=np.maximum(0,bloom-146)*.18
    a+=np.random.default_rng(42).normal(0,1.25,(h,w,1))
    Image.fromarray(a.clip(0,255).astype('uint8')).save('art/'+name+'.png')
    print(name,flush=True)

if __name__=='__main__':
    for name in PALETTES:
        panorama(name)
    for i,name in enumerate(list(PALETTES)[6:12]):
        sky,mist,far,near,ink,col,light=PALETTES[name].split()
        atlas.PALETTES[name]=(mist,far,ink,col,light,ink,near)
        atlas.DEFS+=grad('sail','ffffee','ffd487','e7754d')+grad('lamp','f03e17','ffad31','fff7a4')+glow('amber','ff9c32')+glow('halo',light) if i==0 else ''
        atlas.landmark=lambda key: feature(key,0,0,.94,near,ink,col,light)
        atlas.island(name,i+6)
