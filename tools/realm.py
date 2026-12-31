"""Illustrations for the six sanctuaries. Run from project root."""
from paint import *
from PIL import ImageDraw
dark='202039'
gold='ffce4e'
milk='fff3c2'
teal='168981'
defs=grad('a','fff499','ffba2a','c75120')+grad('b','b7fff0','41cec8','0965a0')+grad('c','fffdea','d4f9fc','849ed6')+grad('d','fe888a','df2541','7f1943')+grad('l','fff486','88e550','057060')+grad('n','b4a1ff','6947bb','421970')
def P(d,f,w=5):return p(d,f,dark,w)
def E(x,y,w,h,f,line=5):return e(x,y,w,h,f,dark,line)
def jewel(x,y,z=1,col='@b'):
    return at(x,y,P('0 -22 L16 0L0 22L-16 0Z',col,3)+p('0 -16L10 -1L0 8Z','fffabb'),z)
def world():
    names=['ff7728','dd576d','8262d5','249b84','59b2de','a485e9']
    de=defs+grad('sea','9ddfdb','3faeb2','237f95','153954')+grad('falls','b7fff1','64dceb','e0fff4')
    s=r(0,0,2100,810,'@sea')
    for i in range(800):
        x,y=u(0,2100),u(0,810)
        s+=e(x,y,u(3,39),u(.5,1.9),'cffdde','-',0,u(.1,.5))
    for j in range(2):
        for i in range(17):
            x=135*i
            y=90+j*64+u(-18,38)
            s+=crag(x,y,u(120,283),u(65,190),'479895' if j else '64b2a9','8bc1a3')
    for i in range(8):s+=fog(i*318-220,u(86,230),u(.35,1.1))
    nodes=[(540,506),(748,278),(1015,445),(1206,238),(1415,487),(1590,238)]
    for x,y in [(231,332),(1880,410),(278,690),(1650,733),(771,757)]+sorted(nodes,key=lambda a:a[1]):
        n=nodes.index((x,y)) if (x,y) in nodes else 0
        accent=names[n]
        meadow=['a6c75c','c8ad56','83a879','70c39b','dcffff','af9ccb'][n]
        w=174 if n!=2 else 163
        h=85
        s+=e(x,y+68,w+31,h+23,'caffff','-',0,.45)+e(x,y+73,w+22,h+11,'338796')
        for j in range(38):
            a=pi*j/37
            xx=x+cos(a)*w*.95
            yy=y+sin(a)*h*.9
            s+=r(xx-19,yy,39,76,'356171','234c60',2,rad=17)+r(xx-12,yy+8,13,57,'558576',rad=5)
        s+=e(x,y+18,w+11,h+6,'467963','295962',4)+e(x,y+6,w+9,h+5,'edcf84')+e(x,y,w,h,meadow)
        for i in range(48):
            a=u(0,pi*2)
            s+=e(x+cos(a)*u(108,161),y+sin(a)*u(49,83),u(5,20),u(2,6),pick([meadow,'ffed92','759d6a']),'-',1,.68)
        if n in [0,3,4]:
            s+=r(x+67,y+73,39,86,'@falls')+p(f'{x+75} {y+73}v68m15 -62v55','-','ebffff',4)+e(x+88,y+157,34,9,'bbfff9')
        for j in range(16):
            xx=x+pick([-1,1])*u(62,142)
            yy=y+u(-45,14)
            s+=pine(xx,yy,u(.4,1.25),'215963','26836d')+crown(xx,yy-25,u(13,33),u(12,26),['4a4c58',accent,accent,meadow])
        if n in [0,2,5]:
            s+=pagoda(x,y-14,[.42,.5,.57,.55,.6,.65][n],'7b343b','253d59',accent,'ffcc6a')
            for side in [-1,1]:s+=pagoda(x+side*53,y-18,.26,'7b343b','1f4b60','248397','ffec90')
        elif n==1:
            for off in [-48,48]:s+=r(x+off-10,y-108,20,95,'c23c26','593041',4)
            s+=r(x-77,y-79,154,12,'f98639','60333c',3)+at(x,y-117,P('-94 -11Q0 5 94 -11L82 10Q0 21 -82 10Z','244f60',3)+r(-15,8,30,38,'@a','763126',3))
        elif n==3:
            s+=at(x,y-45,e(0,0,60,60,'-','174051',15)+e(0,0,60,60,'-','fcd672',8)+jewel(0,-18,1.7)+P('-63 6Q0 39 63 6L42 29H-38Z','@b',3))
        else:
            for a in [-40,25,0]:
                s+=at(x,y-21,P('0 0L-22 -65L0 -132L23 -68Z','@c',3)+p('0 0V-132L23 -68Z','68bbeb'),1 if a==0 else .72,a)
    for x,y,z in [(0,600,.7),(542,400,.48),(790,615,.73),(1163,365,.42),(1410,598,.92),(1711,326,.63)]:s+=fog(x,y,z)
    for x in range(0,2130,51):
        s+=pine(x,850,u(1.25,2.6),'122d46','1e515c')
    render('realm',2100,810,s,de)
    for n,(top,bot) in enumerate([('39b4a7','fcf9b8'),('459bd9','e6fbff'),('591e64','ffc868')]):
        art=r(0,0,2100,810,'@sky')+e(1070,216,114,114,'fff6c4')
        for j in range(8):art+=fog(j*317,u(118,313),.86)
        for j in range(12):
            x=j*190
            h=u(130,340)
            art+=crag(x,503,365,h,['2c9089','6296bd','543066'][n],['73cab2','caedf9','af6196'][n])
            if j%2==0:art+=r(x,519-h,21,h,'@falls')
        if n==0:
            for x in [530,780,1270,1560]:
                for j in range(4):
                    a=x+j*14
                    art+=r(a,61,9,398,'257353')+p(f'{a} 189l-71 -47l65 26l24 -75l-8 91l63 -25l-68 49Z','2c9566')
            art+=at(1050,275,e(0,0,132,132,'-','415263',26)+e(0,0,132,132,'-','f6ba69',14)+jewel(0,-37,2.1))
        if n==1:
            for j in range(32):art+=at(j*74,464,P('0 0L-47 -100L0 -297L51 -101Z','@c',2)+p('0 0L0 -297L51 -101Z','75aed7'),u(.42,1.18),u(-27,27))
        if n==2:
            for x in range(390,1740,168):art+=pagoda(x,435,u(.5,1.33),'783347','252740','923a53','ffbd5a')
            art+=pagoda(1050,420,1.55,'973947','311e3f','d44930','ffcd59')
        render(['spring','snow','summit'][n],2100,810,art,de+grad('sky',top,bot))
def icons():
    sword=P('16 79L44 53L52 60L27 90L12 92Z','@d')+P('30 51L48 47L71 14L99 6L93 32L60 61L58 79Z','@c',4)+P('26 47L41 42L71 67L64 82Z','@a',4)+jewel(49,61,.51)
    shell=P('9 30L35 12L51 22L71 12L95 29L83 52L73 48L82 89H19L28 46L15 53Z','@b')+P('34 15L54 40L72 15L81 26L57 59L23 24Z','@a',4)+r(23,63,56,13,'@d',dark,3)+jewel(51,68,.65,'@a')
    image=E(52,63,32,34,'@b')+E(52,63,14,15,'123953')+r(38,9,28,28,'@a',dark,4,rad=7)+jewel(52,42,.7,'@d')
    jar=P('40 11L66 11L61 30Q92 43 74 60Q107 92 55 96Q0 94 28 58Q12 42 43 30Z','@d')+P('31 56Q50 61 76 55V69Q50 75 31 68Z','@a',3)+jewel(53,63,.72)+E(52,16,20,8,'@a',3)
    book=P('18 11L83 20L83 94L18 85Z','@d')+r(10,6,15,85,'@a',dark,4,rad=5)+r(78,12,15,86,'@a',dark,4,rad=5)+jewel(50,51,1.23)
    mark=P('52 4L89 26V78L52 101L13 76V27Z','@a')+P('52 17L78 33V70L52 86L25 70V34Z','@n',3)+p('32 56L46 51L52 32L58 51L74 56L58 61L52 75L46 61Z',milk)
    bag=P('37 31Q8 7 39 10L53 18L71 7Q90 8 72 33Q118 89 71 95L28 92Q-8 77 37 31Z','@b')+P('26 28H78V42H26Z','@a',4)+E(54,65,20,19,'@a',4)+jewel(54,64,.54,'@d')
    star=P('53 4L67 32L100 38L76 61L81 94L52 78L22 94L27 61L4 38L37 32Z','@a',4)+p('52 19L58 40L83 43L61 50L53 67L45 50L22 43L46 40Z',milk)
    for name,s in zip(['sword','armor','ring','jar','book','seal','pouch','star'],[sword,shell,image,jar,book,mark,bag,star]):render(name,106,106,s,defs,2)
if __name__=='__main__':
    icons()
    world()
    import journal
    journal.panel()
    journal.discs()
    journal.runes()
