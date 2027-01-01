"""Build the scrollable sea and individual map illustrations from the project root."""
from paint import R, at, crag, crown, e, fog, grad, p, pagoda, pick, pine, r, render, u
from PIL import Image, ImageFilter

# Coast, grass, leaf shadow, foliage, light, rock, cliff.
PALETTES = {
    'valley': ('ffc471','99c85d','a83135','f95824','ffac35','356779','5e9991'),
    'gate': ('ffba76','df8c65','8e3451','f26a77','ffb697','4d4869','936076'),
    'moon': ('c5bcfe','716db2','473983','945dcc','e99add','333865','5866a3'),
    'spring': ('f6dc8e','67cb8d','076452','2ba453','9bde47','1f6274','439887'),
    'snow': ('74cfee','edfefa','4275a5','80c5e5','f5ffff','415c8e','70bacc'),
    'summit': ('ffcb78','8b76bf','443484','7141b2','ba86ff','403461','70579e'),
    'tower': ('ffda82','49aeac','294585','28a1b1','92f5e0','233b68','36548b'),
}
DEFS = grad('river','c1fcfa','59e6ed','109ac9') + grad('roof','327d7c','143954') + grad('gold','fff6a7','ff9e24')
INK = '29384d'


def sea():
    R.seed(3100)
    defs = grad('ocean','ffe8ae','46c8c2','148799','19507b','101e42')
    s = r(0,0,2200,960,'@ocean')
    for j in range(2):
        for i in range(16):
            s += crag(i*163,130+j*37+u(-15,23),u(134,326),u(90,202),
                      ['86c6b3','539f9f'][j],['cae1b8','79b7a0'][j])
        for i in range(9):
            s += fog(i*331-110,u(107,185),u(.38,.92))
    for i in range(32):
        x,y=u(-150,2180),u(197,815)
        s+=at(x,y,p('0 0Q95 -19 200 0T456 -4M41 7Q102 -4 169 5T344 16','-','b3ffff',1.3,.32),u(.45,1.52))
    for i in range(1050):
        x,y = u(0,2200),u(184,930)
        s += e(x,y,u(4,42),u(.4,1.9),'caffef','-',0,u(.08,.42))
    for i in range(30):
        x,y = u(0,2200),u(200,940)
        s += at(x,y,p('0 0q18 -15 36 0q18 -15 36 0m-55 10q18 -15 36 0','-','adffea',2,.44),u(.32,.83))
    for x,y in [(183,473),(485,375),(1195,682),(1397,311),(1966,450)]:
        s += at(x,y,e(0,7,54,3,'bafff5','-',1,.58)+p('-31 -6h61l-14 11h-31Z','78433a',INK,2)
                +p('0 -4v-53','-',INK,3)+p('-4 -54L-23 -12H-4ZM5 -44Q24 -27 25 -14H5Z','fff1cb','eaa95f',2)
                +p('1 -57l21 6l-21 3Z','d54931'),.86)
    for x,y,z in [(70,386,.56),(356,683,.76),(775,493,.44),(1297,142,.62),(1550,647,.63),(1846,326,.71)]:
        s += fog(x,y,z)
    render('sea',2200,960,s,defs)


def tree(x,y,z,colors):
    s = p('-5 0L-2 -29L-18 -47L0 -38L13 -65L7 -29L3 -14L8 0Z','513746')
    for a,b,q in [(-18,-32,17),(17,-39,21),(-5,-53,26)]:
        s += crown(a,b,q,q*.75,colors)
    return at(x,y,s,z)


def landmark(name):
    if name == 'tower':
        s=e(0,-77,76,76,'204583',INK,3)+e(0,-77,67,67,'4888a0','ffdc78',3)
        s+=e(0,-77,51,51,'ffe491','fffbde',3)
        s+=pagoda(0,12,.61,'843455',INK,'19a6ae','fff488')
        return s+fog(-146,-36,.32)+fog(9,-60,.26)
    if name == 'valley':
        s = pagoda(47,-18,.44,'9a322a',INK,'217779','ffcc58')
        s += p('-108 25Q-47 -30 16 19L17 33Q-42 -9 -105 38Z','c5361f','622439',3)
        for i in range(9):
            x = i*15-106
            y = .0065*(x+44)**2-9
            s += r(x-2,y-10,5,20,'952826')+e(x,y-11,3,3,'ffda6c')
        return s+p('-108 11Q-46 -39 16 6','-','fa692b',5)
    if name == 'gate':
        s = e(0,-65,57,57,'fff1b2')+e(0,-65,48,48,'ffbb5b')
        for side in (-1,1):
            x = side*46
            s += r(x-9,-90,18,94,'c03523','642e39',3)+r(x-6,-82,5,79,'ff853a')
            s += r(x-14,-9,28,16,INK)+r(x-12,-10,24,4,'ffc355')
            s += e(side*69,-57,10,14,'fe5426',INK,2)+r(side*69-2,-44,4,11,'ffb322')
        return s+r(-78,-73,156,10,'e64825',INK,3)+p('-95 -109Q0 -85 95 -109L79 -86Q0 -68 -79 -86Z','@roof',INK,4)+p('-88 -99Q0 -79 88 -99','-','ffda73',3)+r(-13,-86,26,37,'@gold',INK,3,rad=4)
    if name == 'moon':
        s = e(2,-74,65,65,'d6adff','-',1,.26)
        s += p('27 -133A62 62 0 1 0 65 -64A51 51 0 0 1 27 -133Z','fff7bb','ffc86d',2)
        for i in range(3):
            s += e(0,9-10*i,81-12*i,20-i*2,'584e91','d3b2ff',3)
        s += pagoda(8,-13,.35,'773d66','262655','5958aa','ffdd8b')
        for x,y in [(59,-117),(42,-96),(-78,-102),(83,-60)]:
            s += at(x,y,p('0 -10L3 -2L10 0L3 2L0 10L-3 2L-10 0L-3 -2Z','fffabe'))
        return s
    if name == 'spring':
        s = ''
        for side in (-1,1):
            for i in range(4):
                x=side*(68+i*13)
                h=u(67,121)
                s += r(x,-h,6,h,'126344')
                for j in range(3):
                    s += at(x,-h+28*j,p('-3 0h11','-','aad555',3)+p('0 0l-32 -18l25 5l-7 -21l16 27l32 -19l-18 20l14 6Z','318341'))
        s += e(0,-45,55,55,'-','194d57',16)+e(0,-45,55,55,'-','fbe38e',8)
        return s+p('0 -102L23 -67L0 -36L-23 -67Z','@river',INK,3)+p('-60 -40Q0 -10 60 -40L40 -9H-40Z','17948a',INK,3)+p('-16 -21Q-13 0 -28 19L14 14Q22 0 16 -21Z','@river')+p('-9 -17Q-6 -3 -16 11M8 -15L7 4','-','deffff',3)+e(-4,18,31,6,'9dfbf0')
    if name == 'snow':
        s = e(0,1,91,36,'@river','b8ffff',5)
        for x,y,z,angle in [(-50,0,.73,-29),(47,4,.83,24),(-6,0,1,4),(16,14,.5,15)]:
            s += at(x,y,p('0 3L-29 -80L0 -135L29 -80Z','defdff','397dae',3)+p('0 3V-135L29 -80Z','57bbf0')+p('-29 -80L0 -63L29 -80L0 2Z','3579c7','-',1,.53)+p('-21 -79L0 -121V-71Z','ffffff'),z,angle)
        return s
    s = ''
    for side in (-1,1):
        s += at(side*73,-74,p('5 -63L-30 0L-5 -6L-15 40L28 -23L3 -16L20 -60Z','fff8ad','ffb83f',2),.9,side*19)
        s += pagoda(side*58,-4,.27,'853648',INK,'98479b','ffd76e')
    return s+pagoda(0,-5,.50,'ad373b','292348','7140a3','ffcf6c')+p('-4 -70L-18 -40L-5 -44L-7 -21L16 -57L3 -53L10 -70Z','fff5a9','f8a83c',2)


def island(name,index):
    R.seed(400+index)
    sand,grass,shade,leaf,light,rock,cliff = PALETTES[name]
    # Irregular rock ledges, with the water and treetops inside the glow mask.
    coast = '-164 4Q-166 -27 -104 -35Q-72 -68 4 -52Q68 -67 110 -34Q171 -26 162 9Q188 39 120 45Q87 67 23 59Q-19 76 -69 55Q-139 58 -141 33Q-174 27 -164 4Z'
    s = at(0,29,p(coast,rock,INK,4))
    for j in range(17):
        x=-160+j*19
        y=40-abs(x)**2*.00125
        h=u(37,58)
        s += at(x,y,p(f'-10 0H16L13 {h-10}L3 {h}L-10 {h-5}Z',rock,INK,2)+p(f'-7 0H6L2 {h-5}L-7 {h-10}Z',cliff))
    s += p(coast,sand,rock,3)+at(0,-6,p(coast,grass),.986)
    if name in ('valley','spring','snow'):
        s += p('-4 -27C48 10 -86 4 -58 41Q-39 58 45 56L82 50Q-102 37 8 12Q52 1 19 -27Z','@river','bcfffa',3)
        s += p('45 56L82 50L90 96Q63 103 39 97Z','@river')+p('53 58L50 92M73 56L77 90','-','e1ffff',4)+e(65,97,36,5,'c6fff6')
    else:
        for i in range(6):
            s += r(-34-i*4,5+8*i,68+i*8,8,sand,rock,1)
    for i in range(36):
        x=pick([-1,1])*u(73,141)
        y=u(13,47-abs(x)*.14)
        s += e(x,y,u(2,8),u(1,3),pick([sand,light,leaf]))
    for side in (-1,1):
        for j in range(5):
            x=side*[88,120,68,138,99][j]
            y=-21+j*10
            z=u(.63,1.12)
            s += pine(x,y,z,shade,light) if name in ('snow','spring','summit') else tree(x,y,z,[shade,leaf,leaf,light])
    s += landmark(name)
    for side in (-1,1):
        for j in range(3):
            s += crown(side*(113-j*16),23+j*4,18,10,[shade,leaf,light])
    # Left half is the original painting, right half is its gold edge and bloom.
    path='island_'+name
    im=render(path,400,320,at(200,174,s),DEFS,2).convert('RGBA')
    alpha=im.getchannel('A').resize((400,320),Image.Resampling.LANCZOS)
    glow=Image.new('RGBA',alpha.size)
    for width,blur,color in [(23,7,'#ffab1b'),(13,1,'#ffcf43'),(7,0,'#fff8ac')]:
        mask=alpha.filter(ImageFilter.MaxFilter(width)).filter(ImageFilter.GaussianBlur(blur))
        glow.paste(color,(0,0,*alpha.size),mask)
    sheet=Image.new('RGBA',(im.width*2,im.height))
    sheet.paste(im)
    sheet.paste(glow.resize(im.size,Image.Resampling.LANCZOS),(im.width,0))
    sheet.save('art/'+path+'.png')


def tower_sky():
    R.seed(917)
    defs=grad('dawn','17164a','414799','ed91a6','ffde97','5daabc')
    s=r(0,0,2100,810,'@dawn')
    for j in range(175):
        s+=e(u(0,2100),u(0,335),u(.5,2),u(.7,2.3),'ffefcc','-',1,u(.35,1))
    for rad,alpha in [(228,.08),(191,.16),(142,.3),(112,1)]:
        s+=e(1050,255,rad,rad,'fff0a9','-',1,alpha)
    for rad in (158,166,225):
        s+=e(1050,255,rad,rad,'-','ffdc76',2,.74)
    for i in range(12):
        s+=at(1050,255,p('0 -155L-7 -170L0 -202L7 -170Z','fff5af'),1,i*30,.91)
    for j in range(15):
        s+=fog(u(-220,2040),u(280,442),u(.5,1.6))
    for x,z in [(224,1.65),(530,1.28),(764,.86),(1320,.86),(1540,1.28),(1876,1.65)]:
        s+=pagoda(x,486,z,'48366b','292858','487795','ffcc84')
    for j in range(15):
        s+=fog(u(-320,2040),u(415,540),u(.66,1.7))
    render('tower',2100,810,s,defs)


if __name__ == '__main__':
    tower_sky()
    sea()
    for i,scene in enumerate(PALETTES):
        island(scene,i)
