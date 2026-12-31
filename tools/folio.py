"""Build the character sheet from the live game vectors."""
from hero import *
from paint import fog
from PIL import ImageDraw, ImageFont
from random import Random
from pathlib import Path

rng=Random(51)
sky=grad("sun","ffdf79","ff9941","e75a30")
base=r(0,0,1680,1080,"fff2d6")
base+=e(1125,399,343,343,"-","d09f57",2)+e(1125,399,333,333,"-","d09f57",3)+e(1125,399,321,321,"@sun")
base+=g("",fog(603,197,.89)+fog(1314,250,.95)+fog(1417,293,.62)+fog(615,541,.7),.9)
for i in range(50):
    x,y=rng.uniform(740,1620),rng.uniform(52,714)
    if 360**2<(x-1125)**2+(y-399)**2<485**2:
        base+=at(x,y,p("-8 0 Q0 -1 0 -13 Q1 -1 8 0 Q1 1 0 13 Q-1 1 -8 0Z","ee9e32"),rng.uniform(.43,1.3))
for i in range(2):
    s=""
    for j in range(5):
        s+=p(f"0 {j*23} Q36 {j*23-33} 72 {j*23}T144 {j*23}T216 {j*23}T288 {j*23}T360 {j*23}T432 {j*23}T504 {j*23}T576 {j*23}T648 {j*23}T720 {j*23}","-","d29a44",1.6)
    base+=at(1015-i*362,641+i*26,s,1,0,.3)
base+=r(0,755,1680,325,"122c3c")+r(0,752,1680,6,"ce8143")+r(0,759,1680,3,"f8be6b")
base+=e(1168,708,343,25,"8b4428","-",0,.21)
base+=at(1150,697,tail()+body(),3.11)
base+=r(87,83,456,3,"c8a15f")
base+=r(448,150,71,74,"cb3320",rad=12)+r(455,157,57,60,"-","fff1bf",2,rad=9)
for i,color in enumerate(["ee531b","ffcf47","117675","281b2e","fff1c9"]):
    base+=e(113+66*i,657,23,23,color,"a26033",2)
for i,(m,n,a,offset) in enumerate([("run",pi/2,-9,0),("up",0,-13,8),("attack",2,7,2),("cast",0,3,0)]):
    x=198+i*420
    if i: base+=r(x-190,805,2,223,"35505b")
    base+=e(x+18,995,105,11,"0b1b28")
    base+=at(x,993-offset,g(f"rotate({a} -23 -34)",tail(3 if m=="cast" else 4))+body(n,m,offset if m=="attack" else 0),.95)
    if m=="cast":
        base+=e(x+183,926,24,24,"ff6731","ffae32",4)+e(x+183,926,16,16,"fff6c0")
svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="1680" height="1080" stroke-linecap="round" stroke-linejoin="round"><defs>{defs+sky}</defs>{base}</svg>'
im=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=svg,zoom=1.5,skip_system_fonts=True))).convert("RGB")
draw=ImageDraw.Draw(im)
def text(x,y,txt,size,col="152d3a",anchor="lm",bold=0):
    font=ImageFont.truetype("art/ZCOOLKuaiLe-Regular.ttf",round(size*1.5))
    draw.text((round(x*1.5),round(y*1.5)),txt,fill="#"+col,font=font,anchor=anchor,stroke_width=bold,stroke_fill="#"+col)
text(87,57,"灵 兽 行 记     /     灵 兽 志     0 0 1",25,"84542c")
text(78,217,"焰灵",179,bold=3)
text(483,186,"火",44,"fff5c7","mm")
text(92,348,"灯尾狸   ·   枫溪的引灯人",43,"b43b23",bold=1)
text(92,440,"它把快熄灭的火星藏进蓬松的环尾。",31)
text(92,493,"天黑时，沿途的灯笼一盏盏亮起来。",31)
text(92,546,"遇敌时，每圈亮纹能化作一枚炎弹。",31)
for i,name in enumerate(["疾跑","腾空","挥杖","炎弹"]):
    text(208+i*420,1035,name,32,"ffdc8d","mm")
Path("build/QA").mkdir(parents=True,exist_ok=True)
im.save("build/LampTail.png")
im.resize((1176,756),Image.Resampling.LANCZOS).save("build/QA/folio.png")

