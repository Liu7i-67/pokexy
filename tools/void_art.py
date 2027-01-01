"""Paint the astral gate, drifting shards and its map marker."""
from math import pi, cos, sin
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

rng = Random(143)
W, H = 2100, 810
y, x = np.mgrid[:H, :W]
r = np.hypot(x-1050, y-246)
phi = np.arctan2(y-246, x-1050)
mist = np.exp(-((y-446+62*np.sin(x*.008)) / 170)**2)
rays = np.exp(-r/400)*(.5+.5*np.sin(6*phi+r*.023+np.sin(phi*12)))
halo = np.exp(-((r-132)/65)**2)
base = np.array([12, 10, 43]) + mist[..., None]*[47, 87, 132]
base += rays[..., None]*[98, 40, 155]+halo[..., None]*[58, 98, 112]
sky = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8))
ink = ImageDraw.Draw(sky)

def star(d, a, b, s, color):
    d.polygon([(a-s,b),(a-s*.2,b-s*.22),(a,b-s*1.4),(a+s*.2,b-s*.22),
               (a+s,b),(a+s*.2,b+s*.22),(a,b+s*1.4),(a-s*.2,b+s*.22)],color)

for i in range(1100):
    star(ink,rng.randrange(W),rng.randrange(520),rng.choice([1,1,1,2,2,4,7]),
         rng.choice(['#8d8ae0','#689ed4','#fff1cc','#ade7fe']))
for i in range(90):
    a,b=rng.randrange(W),rng.randrange(490)
    ink.line((a,b,a+60,b-26),'#766bd0',1)
for i in range(2):
    for j in range(60):
        a=rng.randrange(W)
        b=rng.randrange(300,480)+i*54
        ink.polygon([(a-132,535),(a-40,b+91),(a,b),(a+8,b+65),(a+30,b+92),(a+55,535)],
                    ['#454286','#222154'][i])
        ink.polygon([(a-40,b+91),(a,b),(a-8,b+61)],['#7262b4','#4a468f'][i])

def shard(d,a,b,s):
    d.polygon([(a-s,b),(a,b-s*1.8),(a+s,b),(a+2,b+s*2.8)],'#21194a','#bb8cec',3)
    d.polygon([(a-s,b),(a,b-s*1.8),(a+2,b+s*2.8)],'#7565c9')
    d.polygon([(a-s,b),(a,b-s*1.8),(a+s,b),(a,b-s*.55)],'#97e7f3')

for i in range(38):
    a=rng.randrange(W)
    if abs(a-1050)>270:
        shard(ink,a,rng.randrange(60,400),rng.randrange(6,32))

gate = Image.new('RGBA',(800,640))
d = ImageDraw.Draw(gate)
def circle(rad, fill, edge, width):
    d.ellipse((400-rad,289-rad,400+rad,289+rad),fill,edge,width)

circle(238,'#242054','#322149',16)
circle(230,None,'#fdd384',6)
circle(217,None,'#9e83e4',3)
circle(188,'#121139','#ffb863',5)
for i in range(48):
    a=pi*i/24
    def point(rad, off=0):
        return (400+cos(a+off)*rad,289+sin(a+off)*rad)
    d.line((point(195),point(214)),'#ffda8e',4)
    if i%6==0:
        d.polygon([point(184),point(228,.122),point(278),point(228,-.122)],'#291546','#f6c776',6)
        d.polygon([point(207),point(228,.06),point(257),point(228,-.06)],'#86ffea')
for i in range(18):
    a=i*pi/9
    pts=[point(180-j*1.25, j*.023) for j in range(106)]
    d.line(pts,['#4744ad','#625af2','#9af8ff','#dcaaf0','#51368a'][i%5],rng.randrange(4,14))
circle(97,'#120e30','#c7fdff',8)
circle(86,None,'#8157df',6)
star(d,400,289,51,'#90b3ff')
star(d,400,289,31,'#fff4ce')
for side in [-1,1]:
    for a,b,s in [(267,387,39),(306,267,21),(245,133,12),(344,343,11)]:
        shard(d,400+a*side,b,s)
scaled=gate.resize((500,400),Image.Resampling.LANCZOS)
sky.paste(scaled,(800,66),scaled)
# Paint the gate's reflection and starlight spilling past its spokes.
a=np.asarray(sky,dtype=np.float32)
glints=np.asarray(sky.filter(ImageFilter.GaussianBlur(8)),dtype=np.float32)
a+=np.maximum(0,glints-77)*.44
curtain=np.exp(-((y-225-90*np.sin(x*.005)) / 95)**2)
threads=(.5+.5*np.sin(.031*x+.002*y+.55*np.sin(.086*x)))**2
a+=(curtain*threads)[...,None]*[12,36,49]
a+=np.exp(-((r-169)/27)**2)[...,None]*[7,22,33]
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('art/void.png')
marker=Image.new('RGBA',(1600,640))
marker.paste(gate,(0,0))
glow=Image.new('RGBA',gate.size,'#96ffff')
glow.putalpha(gate.getchannel('A').filter(ImageFilter.GaussianBlur(19)))
marker.paste(glow,(800,0))
marker.save('art/island_void.png')
