"""Draw the Lamp-tail sprite atlas, segmented tail and UI from the same vector model."""
from paint import at, g, p, e, r, grad, render, resvg_py, Image, io, sin, cos, pi
from pathlib import Path

ink="281b2e"
milk="fff3cf"
honey="ffca52"
defs=(grad("fur","ffb23c","fc6520","c83123")+grad("gold","fff89b","ffcd3e","dc6520")
      +grad("wool","fffbea","fff0c1","ffc470")+grad("fire","fff58b","ffb321","ff4123")
      +grad("coat","68f1ca","108a92","192c4f")+grad("black","533145","2c2239","191932")
      +grad("red","ff5140","e81b2a","98132f")+grad("sky","133152","13a5aa"))
def path(d,fill,line=4):
    return p(d,fill,ink,line)

def ear():
    s=path("-53 -11 C-74 -29 -65 -63 -52 -65 Q-34 -65 -17 -40 L-25 -8Z","@wool",5)
    s+=p("-49 -17 Q-65 -36 -53 -55 Q-40 -55 -25 -34Z","572338")
    s+=p("-47 -23 L-49 -40 L-40 -34 L-40 -41 L-28 -30Z","f27354")
    return s

def eye(fierce,blink):
    if blink:
        return p("-12 2 Q0 8 11 -1","-",ink,4)
    s=e(0,0,10.5,14,ink)+e(0,1,8,11,"ff9c19")+e(1,-2,7,10,"26182d")
    s+=e(4,-6,4.2,4.6,"fffefa")+e(-2,6,2.4,2.2,"fff397")
    s+=p("-14 -11 Q0 -17 10 -10 L6 -6Z",ink)
    if fierce:
        s+=p("-16 -16 L13 -6 L12 -13 L-16 -21Z",milk)
        s+=p("-15 -16 L13 -6","-",ink,3)
    return s

def head(mood="calm"):
    s=ear()+g("translate(2 -1) scale(-.85 .94)",ear())
    s+=path("-54 -13 Q-48 -38 -28 -41 Q-39 -48 -37 -57 Q-28 -47 -16 -51 Q-30 -61 -18 -76 Q-14 -60 4 -62 Q24 -62 27 -40 Q54 -36 55 -10 L61 5 L56 6 L65 15 L55 17 L60 25 Q42 46 6 45 Q-25 47 -49 34 L-45 29 L-65 21 L-57 14 L-68 8 L-56 4Z","@fur",5)
    s+=p("-24 -51 Q-2 -47 -12 -65 Q-10 -60 6 -57 Q21 -56 21 -40 L13 -45 Q16 -40 10 -37 Q6 -48 -4 -44Z","ffdb52")
    s+=p("-55 -8 Q-39 -39 -21 -33 Q-38 -20 -37 -11 Q-19 -18 -7 -4 L26 -8 Q42 -24 52 -13 Q58 -6 56 6 L61 13 L51 16 L55 24 Q38 40 6 42 Q-24 43 -44 33 L-38 28 L-57 20 L-49 13 L-61 9 L-50 6Z","@wool")
    s+=p("-46 8 Q-23 -10 -13 -9 Q5 -9 9 12 Q-5 22 -21 28 L-17 19 Q-32 28 -42 24 L-35 18 L-51 17Z","973022")
    s+=p("30 10 Q32 -9 46 -12 Q57 -11 56 8 L59 13 L50 13 L54 21 Q43 23 30 15Z","973022")
    s+=p("-42 17 Q-27 0 -12 -6 Q0 -6 5 10 L-17 21 L-15 15Z M35 14 Q38 -8 50 -8 L54 15Z","5e2330")
    s+=p("-32 -14 Q-25 -28 -7 -16 L0 -10 Q-18 -14 -32 -14 M37 -14 Q46 -29 52 -19Z",milk)
    closed=mood in ["blink","hurt"]
    fierce=mood in ["attack","cast","dash"]
    s+=at(-9,6,eye(fierce,closed),1.04,5)+g("translate(45 3) scale(-.79 .88)",eye(fierce,closed))
    s+=p("1 19 Q11 4 24 10 Q38 9 41 22 Q40 39 17 39 Q-1 37 -2 28Z","fff7de")
    s+=p("14 14 Q24 10 31 13 Q30 21 23 21 Q16 21 14 14Z",ink)
    if mood in ["cast","attack"]:
        s+=path("10 24 Q22 28 34 21 Q33 35 23 36 Q14 36 10 24Z","c33440",2.6)
        s+=p("13 25 L17 31 L20 26Z",milk)
    else:
        s+=p("11 25 Q18 30 23 21 Q27 26 35 22","-",ink,2.6)
    s+=p("-28 -19 Q-12 -38 11 -29 Q35 -39 48 -31 L43 -23 Q32 -26 12 -17 Q-11 -25 -28 -19Z","b71f2b",ink,2)
    s+=p("-27 -24 Q-9 -28 11 -22 Q30 -30 43 -28","-","ff5f35",2)
    s+=path("13 -7 Q9 -15 -3 -17 L-7 -26 L4 -23 L13 -37 L22 -25 L32 -28 L28 -18 Q18 -17 13 -7Z","@gold",2.8)
    s+=p("13 -14 L8 -21 L13 -30 L19 -22Z","fd4121")
    s+=e(13,-23,1.9,2.3,"fff9cf")
    return s

def fire():
    return (path("-3 0 Q-29 -7 -20 -29 L-14 -21 Q-14 -39 2 -49 Q-1 -32 13 -26 L17 -34 Q33 -10 8 0Z","@fire",3.6)
        +p("-6 -3 Q-17 -10 -10 -22 L-7 -16 Q-1 -20 0 -30 Q16 -13 6 -4 Q5 -12 0 -14 Q0 -8 -6 -3","fffec4"))

# The four warm rings represent one 25 MP shot each, starting at the tail tip.
bands=[
"-125 -78 Q-111 -65 -79 -74 Q-81 -65 -79 -58 Q-102 -49 -124 -59Z",
"-119 -44 Q-94 -38 -75 -52 L-66 -44 Q-92 -25 -108 -29Z",
"-94 -18 Q-77 -22 -64 -41 L-54 -37 Q-61 -20 -79 -11Z",
"-61 -7 Q-44 -20 -44 -36 L-33 -37 Q-32 -21 -44 -7Z"]
def tail(power=4):
    s=path("-11 -43 Q-75 -24 -77 -77 Q-72 -97 -93 -102 Q-122 -111 -128 -79 C-139 -33 -96 5 -37 -3 L-8 -19Z","@fur",5)
    s+=p("-128 -66 Q-112 -7 -20 -22 L-35 -7 Q-99 2 -123 -47Z","ac2b26")
    for i,band in enumerate(bands):
        s+=p(band,"@wool" if i<power else "892637")
    s+=path("-130 -86 L-137 -102 L-123 -98 L-116 -110 L-99 -99 L-79 -104 L-79 -86 Q-102 -75 -130 -86Z","@black",4)
    s+=p("-129 -93 Q-106 -86 -81 -93","-",honey,4)
    s+=at(-106,-97,fire(),1,-12)
    return s

def staff():
    # Draw along +X, with the shaft pivot lying inside the front paw.
    s=r(-56,-6,146,12,"a83028",ink,4,rad=5)
    s+=r(-52,-4,141,4,"ff7541",rad=2)+r(-62,-9,16,18,"@gold",ink,3,rad=3)
    s+=r(31,-6,30,12,"1c3542",ink,2)+r(59,-9,23,18,"@gold",ink,3,rad=3)
    for i in [34,43,52]:
        s+=p(f"{i} 5 l6 -10","-","43a098",2)
    s+=path("76 -13 Q91 -34 117 -17 L130 -4 L133 0 L129 5 L111 20 Q85 31 76 13Z","@gold",4)
    s+=path("86 -8 Q100 -25 119 0 Q100 22 86 8Z","9c2432",3)
    s+=at(87,0,fire(),.69,90)
    s+=p("76 -12 L79 0 L76 12 L68 0Z","1cb1b1",ink,2.4)
    return s

def boot(x,y,tilt):
    s=path("-14 -27 Q-22 -18 -16 -5 Q-15 2 -1 0 L20 0 Q26 -8 12 -15 L12 -25Z","@black")
    s+=p("-14 -22 Q-5 -18 11 -23 L11 -16 L-15 -14Z",honey)
    s+=p("-10 -6 L18 -6 L20 -2 L-7 -2Z","ef6441")
    return at(x,y,s,1,tilt)
def paw(x,y,a=0):
    s=path("-13 -3 Q-12 -16 6 -15 Q18 -12 15 2 Q14 15 -3 14 Q-15 11 -13 -3Z","@black")
    s+=p("-7 -8 Q-1 -13 9 -9 L8 -5 Q1 -8 -7 -5Z","935054")
    s+=p("7 0 L8 7 M0 1L0 7","-",ink,2.5)
    return at(x,y,s,1,a)

def body(phase=0,mode="idle",n=0):
    stride=sin(phase)
    dx=0
    dy=0
    lean=-3
    angle=-53
    hand=(45,-65)
    back=(-32,-48)
    left=(-23,0,-2)
    right=(23,0,0)
    face="calm"
    scarf=sin(phase)*3
    if mode=="idle":
        dy=2*stride
        angle+=stride*3
        if n: face="blink"
    elif mode=="run":
        dx,dy,lean=10,-9*abs(stride),12
        angle=-13+stride*18
        hand=(42+stride*13,-58+dy)
        back=(-33-stride*12,-54+stride*16)
        left=(-7-37*stride,-4-14*max(0,cos(phase)),25*stride)
        right=(9+37*stride,-4-14*max(0,-cos(phase)),-24*stride)
        scarf=13
    elif mode in ["up","down","dash","hurt"]:
        dx,dy,lean,angle,hand,back,left,right={
          "up":(4,-5,-10,-68,(53,-63),(-55,-54),(-28,-5,23),(35,-28,-17)),
          "down":(10,-2,7,-21,(51,-56),(-46,-62),(-39,-22,40),(28,-7,8)),
          "dash":(22,22,22,-6,(72,-40),(-51,-39),(-56,-6,44),(16,-3,1)),
          "hurt":(-11,7,-17,-56,(30,-61),(-54,-65),(-30,-2,8),(21,-7,-20))
        }[mode]
        face=mode
        scarf=18 if mode=="dash" else 8
    elif mode=="cast":
        dx,dy,lean=7,3,6
        angle=-3
        hand=(61,-67)
        back=(-47,-59)
        face="cast"
        left=(-34,0,12)
        scarf=10
    elif mode=="call":
        dx,dy,lean=-2,-6,-8
        angle=-87
        hand=(62,-85)
        back=(-46,-76)
        face="blink"
    elif mode=="attack":
        # Shoulder cut, straight thrust and an upward lantern hook.
        angle,hand,dx,dy,lean,scarf=[
            [(-69,(55,-76),-5,-3,-9,-8),(-14,(73,-69),17,3,15,13),
             (16,(69,-61),18,9,18,26),(-15,(53,-64),8,3,7,12)],
            [(-7,(34,-58),-10,7,-12,-6),(1,(97,-66),24,4,18,19),
             (-3,(85,-66),19,4,16,14),(-21,(55,-61),5,1,4,3)],
            [(14,(53,-45),-7,16,10,6),(-19,(94,-64),21,2,9,25),
             (-54,(81,-89),15,-9,-7,33),(-68,(57,-74),4,-3,-4,14)],
        ][n][int(phase)]
        back=(-44-dx*.42,-50-lean*.65)
        left=(-33-5*n,0,10)
        right=(22+7*n,-9 if n==2 and phase==2 else 0,-9 if n==2 else 0)
        face="attack"
    def limb(a,b,thick,col):
        d=f"{a[0]} {a[1]} L{b[0]} {b[1]}"
        return p(d,"-",ink,thick+7)+p(d,"-",col,thick)
    s=""
    for (x,y,rot),side in [(right,1),(left,-1)]:
        s+=limb((side*11+dx*.4,-40+dy),(x,y-16),23,"273147")+boot(x,y,rot)
    # Two pennant ends keep the silhouette readable in motion.
    ribbon=path("0 0 Q-37 -17 -64 4 Q-81 17 -103 7 Q-92 27 -60 23 Q-80 33 -83 47 Q-72 40 -54 41 Q-32 41 -27 23 L-4 19Z","@red",4)
    ribbon+=p("-93 15 Q-72 24 -53 9 Q-32 -5 -9 3 Q-34 3 -44 15 Q-61 30 -93 15","ff6741")
    s+=at(dx-6,-92+dy,ribbon,.92,scarf)
    s+=limb((dx-13,-67+dy),back,20,"bb3422")+paw(*back,-26)
    tunic=path("-22 -80 Q3 -99 23 -77 L22 -54 L33 -29 L-2 -22 L-17 -30 L-35 -27 L-27 -56Z","@coat")
    tunic+=p("-20 -78 L8 -53 L21 -73 L20 -63 L8 -45 L-24 -67Z",honey)
    tunic+=p("-30 -34 L-18 -37 L-4 -29 L30 -35","-",honey,4)
    tunic+=path("-26 -52 Q-10 -47 22 -53 L26 -44 Q2 -37 -25 -42Z","@black",3)
    tunic+=e(7,-46,8,8,"@gold",ink,2.5)+p("7 -51L11 -46L7 -41L3 -46Z","176972")
    s+=at(dx*.54,dy,tunic)
    s+=limb((dx+15,-67+dy),hand,22,"e04f23")
    s+=at(dx,-79+dy,path("-34 -9 Q-9 -16 30 -7 Q39 2 27 13 L-4 20 Q-34 17 -40 4Z","@red",4)
          +p("-27 6 Q-14 12 24 4 Q6 17 -17 13Z","ff7543"))
    s+=at(dx+4,-124+dy,head(face),1,lean)
    s+=at(dx-17,-68+dy,e(0,0,9,9,"@gold",ink,2.8)+p("-6 0 H6 M0 2V7","-",ink,2.2))
    s+=at(*hand,staff(),1,angle)+paw(*hand,angle+40)
    return s

def png(w,h,s,zoom=2):
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" stroke-linecap="round" stroke-linejoin="round"><defs>{defs}</defs>{s}</svg>'
    return Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=svg,zoom=zoom,skip_system_fonts=True))).convert("RGBA")

def make():
    # Frame indices are consumed by hero_pose in src/game.gd.
    poses=[body(i*pi/2) for i in range(4)]+[body(0,"idle",1)]
    poses += [body(i*pi/4,"run") for i in range(8)]
    poses += [body(0,m) for m in ["up","down","dash","hurt","cast","call"]]
    poses += [body(i,"attack",n) for n in range(3) for i in range(4)]
    sheet=Image.new("RGBA",(2500,2240))
    for i,pose in enumerate(poses):
        f=png(400,256,at(150,228,pose),1.25)
        assert f.getbbox()[0]>0 and f.getbbox()[1]>0 and f.getbbox()[2]<500 and f.getbbox()[3]<320,(i,f.getbbox())
        sheet.paste(f,(i%5*500,i//5*320))
    sheet.save("art/poses.png")
    render("tails",800,176,"".join(at(160*i+150,166,tail(i)) for i in range(5)),defs,2)
    render("ember",304,228,at(147,214,tail()+poses[0]),defs,3)
    render("portrait",160,160,at(80,96,head(),1.12,-4),defs,2)
    launcher()

def launcher():
    icon=r(0,0,192,192,"@black")+e(96,96,89,89,"@gold",ink,4)+e(96,96,79,79,"@red",ink,5)
    rim=path("-90 -47Q-84 -83 -49 -89L-60 -70L-81 -45Z","@gold",3)
    icon+="".join(at(96,96,rim,1,n*90) for n in range(4))
    icon+=e(96,156,58,19,"@red",ink,5)+at(96,108,head(),1.1,-8)
    icon+=path("96 148L116 166L96 189L76 166Z","@gold")+path("96 156L107 166L96 179L85 166Z","@coat",3)
    icon+=p("151 15L156 31L171 35L156 40L151 54L148 40L134 35L148 31Z",milk)
    render("icon",192,192,icon,defs)
if __name__=="__main__":
    make()

