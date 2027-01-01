"""Regenerate the cloud routes, sanctuaries and stepping stone from the project root."""
from paint import *

palettes = [
    ("dawn", "873f66", "fc9463", "ffe597", "cb6965", "833d57", "452d4e", "ffdd80"),
    ("firefly", "09284c", "20878c", "8ff4ca", "2a7786", "165370", "102e52", "adffe1"),
    ("stair", "12163e", "574caa", "fab1de", "614e97", "3d3975", "26244f", "aff5ff"),
]

def night_sky(light):
    sky=""
    for i in range(170):
        x,y,z=u(0,1900),u(0,740),u(.5,2)
        sky+=e(x,y,z,z,light)
        if i%6==0:
            sky+=at(x,y,p("-5 0 L-1 -1 L0 -8 L1 -1 L5 0 L1 1 L0 8 L-1 1Z",light),z*.8)
    return sky

def world(index,secret):
    name,top,mid,haze,far,stone,ink,light=palettes[index]
    defs=grad("sky",ink if secret else top,stone if secret else mid,haze,mid)+grad("water",light,mid,stone)
    s=r(0,0,1900,960,"@sky")
    if index or secret:
        s+=night_sky(light)
    x,y=(950,295) if secret else (1190,236)
    for a in [168,138,119]:
        s+=e(x,y,a,a,light,"-",0,.1)
    s+=e(x,y,103,103,light)
    if index==2:
        s+=e(x+32,y-16,96,96,top)
        for j in range(12):
            s+=at(u(200,1820),u(0,450),p("0 0 L162 -72 L6 0Z",light),u(.3,1.3),0,.65)
    for j in range(14):
        a=j*150
        h=u(220,590)
        s+=p(f"{a-235} 760 Q{a-73} {h+130} {a-49} {h+44} Q{a} {h-48} {a+52} {h+27} L{a+226} 760Z",far,"-",0,.6)
    for j in range(8):
        s+=g("",fog(j*276-130,u(340,530),u(.5,1.3)),.54)
    for side in [-1,1]:
        for j in range(3):
            x=950+side*(390+j*205)
            h=u(300,595)
            s+=crag(x,775,448,h,stone,far)
            if index==0:
                s+=pagoda(x,785-h,.62,stone,ink,far,light)
            if index==1:
                s+=r(x-46,799-h,84,h,"@water")
                for k in range(13):
                    s+=r(x+u(-47,33),805-h,u(1,4),u(32,h),light,"-",0,.46)
            if index==2:
                s+=at(x,781-h,p("0 -154 L42 -48 L0 6 L-42 -48Z",far,light,4)+p("0 -154 L0 6 L-42 -48Z",light),.7)
    if secret:
        for radius in [158,175,192]:
            s+=e(950,293,radius,radius,"-",light,3,.68)
        for j in range(16):
            s+=at(950,293,p("0 -198L10 -175L0 -152L-10 -175Z",light,ink,2),1,j*22.5)
        for x in [466,1434]:
            s+=r(x-41,74,82,534,ink)+r(x-25,78,10,453,stone)
            for y in [113,168,430,492]:
                s+=r(x-55,y,110,16,stone,ink,4,rad=4)+r(x-55,y,110,4,light)
        s+=p("205 25 Q970 147 1695 25 L1627 108 Q950 178 273 108Z",ink,stone,6)
        for x in [590,1310,665,1235]:
            y=217 if x in [590,1310] else 180
            s+=r(x-2,114,4,y-110,ink)+e(x,y,26,37,mid,light,4)+e(x,y,10,35,light)+r(x-7,y+34,14,44,mid)
    for j in range(12):
        s+=g("",fog(j*178-151,u(610,840),u(.7,1.55)),.44)
    for j in range(18):
        x=j*112
        y=940-abs(x-950)*.38+u(-85,70)
        s+=crag(x,1000,350,1000-y,ink,stone)
        s+=pine(x,y+25,u(.5,1.7),ink,stone)
    for j in range(76):
        x,y,z=u(0,1900),u(115,900),u(1.5,4)
        s+=e(x,y,z*3,z*3,light,"-",0,.1)+e(x,y,z,z,light)
    render(name+("_shrine" if secret else ""),1900,960,s,defs)

for i in range(3):
    world(i,False)
    world(i,True)

s=p("8 11L39 46L84 49L136 89L186 49L235 46L264 11Z","283452","161e38",5)
s+=p("41 31L97 44L137 79L119 37L159 40L139 78L204 30Z","47608a")
s+=r(11,7,250,27,"265974","172942",5,rad=9)+r(9,3,254,12,"a1ffe1","173452",3,rad=6)
for x in [29,244]:
    s+=r(x-6,9,13,29,"ffc77a","784052",2,rad=3)
s+=p("136 16L157 36L136 57L115 36Z","ffc77a","422e49",3)+p("136 23L148 36L136 48L124 36Z","64ffe5","3e526b",3)
render("cloud_ledge",272,96,s,zoom=2)

# Only these menu thumbnails stay resident while exploring the six islands.
previews=Image.new("RGB",(475,720))
for i,palette in enumerate(palettes):
    with Image.open("art/"+palette[0]+".png") as bg:
        previews.paste(bg.resize((475,240),Image.Resampling.LANCZOS),(0,240*i))
previews.save("art/peaks.png")
