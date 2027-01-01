"""Original painted stage pieces and lacquered UI. Run with python tools/court.py."""
from paint import at, e, g, grad, p, r, render, u

ink, copper, cream = '271d32', 'ab5627', 'ffefae'
defs = (grad('gold',cream,'ffbd43','b65521','ffe38a')+
        grad('jade','adfff1','20c4ae','105170')+
        grad('roof','659599','294c63','192337')+
        grad('dark','452638','211c2d','172236')+
        grad('red','f76831','bf2724','621836')+
        grad('pillar','491932','a62c32','de482b','941f2e','45152d',x='100%',y='0%')+
        grad('tile','fce4b3','efd198','b38468')+
        grad('wall','41314a','213147','0d1b32'))

def jewel(x,y,z):
    return at(x,y,p('0 -23L19 0L0 23L-19 0Z','@gold',ink,3)+
              p('0 -16L12 0L0 15L-12 0Z','@jade',ink,2)+p('0 -12V0L-8 0Z',cream),z)

def scroll(x,y,z):
    d='0 0C-16 -7 -15 -29 4 -31C11 -54 48 -48 47 -20C46 -2 20 -3 21 -18Q22 -30 34 -23'
    return at(x,y,p(d+'Q29 -13 38 -18Q39 -35 20 -33Q8 -28 14 -14L28 0H110L65 6H-28Z','@gold',ink,2),z)

def mirror(s,w):
    return s+g(f'translate({w} 0) scale(-1 1)',s)

def plaque():
    side=p('225 14H85L57 37L85 72H225Z','@red',ink,6)
    side+=p('225 18H88L65 38L88 68H225','@dark','@gold',4)
    side+=p('225 25H93L79 39L94 61H225','-','a65e35',1.6)
    side+=p('101 40L56 61L18 47L63 47L11 22Q66 39 90 25Z','@gold',ink,3)
    side+=scroll(40,45,.62)+jewel(75,42,.84)
    render('plaque',450,86,mirror(side,450),defs,2)
    s=p('78 9H356L371 23H421L389 60L368 126L339 141H67Z','@gold',ink,5)
    s+=p('83 16H353L368 29H404L381 57L362 121L337 134H63Z','@dark',copper,2)
    s+=p('118 52H374L396 32Q371 39 351 26H125Z','@red')
    s+=at(388,92,scroll(0,0,.72),1,109)+jewel(384,76,.84)
    s+=e(76,76,70,70,'@gold',ink,5)+e(76,76,64,64,'@dark',cream,2)
    for angle in range(0,360,45):
        s+=at(76,76,jewel(0,-66,.38),1,angle)
    render('status',428,154,s,defs,2)

def eaves():
    s=r(22,-8,93,462,'@pillar',ink,6)
    for y,w,h in [(91,112,23),(122,99,8),(342,102,9),(363,116,31),(395,140,66)]:
        s+=r(68-w/2,y,w,h,'@gold' if y<395 else '@roof',ink,4,rad=5)
    s+=p('19 99Q95 154 117 190L117 220Q87 166 19 139Z','@gold',ink,3)
    s+=p('25 108Q92 149 109 185L54 146Z','7f2541')
    s+=p('18 340L116 283V307L18 362Z','@gold',ink,3)
    s+=p('16 2H302Q245 68 121 74L63 139L0 129V3Z','@roof',ink,5)
    s+=p('0 75H178L122 91H0Z','@gold',ink,3)
    s+=p('0 66Q215 79 330 -9L-3 -4Z','@roof',ink,4)
    for x in range(0,255,25):
        y=52-(x/38)**2
        s+=p(f'{x} {y}l17 -55','-','78a4a2',4)+e(x,y,12,10,'@roof',ink,2)+e(x,y,5,5,'@gold')
    s+=scroll(123,106,.95)
    s+=r(202,39,4,181,copper)+r(200,184,9,47,'@red',ink,2)
    s+=e(204,137,40,43,'@red',ink,5)+e(204,137,28,43,'ff9526','c12d1b',3)
    s+=e(204,137,15,43,'ffe077','ef611d',3)
    for y in [91,171]:
        s+=r(181,y,46,13,'@gold',ink,3,rad=3)
    s+=jewel(204,195,.46)+r(198,227,13,5,'@gold')
    render('eaves',350,460,s,defs)

def terrace():
    # Upper edge at world y=462. The fighting plane crosses the paving at y=514.
    s=''
    for x in range(-75,2200,150):
        s+=r(x,88,150,12,'@roof',ink,2)+r(x,88,150,3,'ffd996')
        for j in range(3):
            s+=r(x+24+46*j,100,10,40,'@roof',ink,2)
    for x in range(0,2200,150):
        s+=r(x-12,78,24,57,'@roof',ink,3)+r(x-17,75,34,9,'@gold',ink,2)
        s+=p(f'{x-12} 75q-5 -12 12 -26q17 14 12 26Z','@jade',ink,3)
    s+=r(0,129,2100,75,'@tile',ink,5)
    for x in range(-100,2230,128):
        dx=(x-1050)*.055
        s+=p(f'{x} 131l{dx} 74','-','805854',3)+p(f'{x+4} 131l{dx} 72','-','ffedba',3)
    for y in (132,151,201):
        s+=r(0,y,2100,3,cream)
    for i in range(250):
        x,y=u(0,2100),u(134,200)
        s+=e(x,y,u(2,18),u(.6,1.8),'fff0c8','-',0,.52)
    s+=r(0,206,2100,273,'@wall')+r(0,204,2100,16,'@gold',ink,4)
    for x in range(-70,2200,140):
        s+=r(x,223,140,39,'@roof',ink,3)
        s+=p(f'{x+5} 253h31v-22h-21v12h11m21 -12h45v22h-33v-12h22m20 12h32v-22h-21v12h11','-','68969a',4)
        s+=p(f'{x} 269v54h140','-','182337',3)
    s+=r(0,261,2100,7,'@gold',ink,2)
    for x in range(70,2200,280):
        j=p('0 3L-41 35L-88 15L-44 22L0 -35L44 22L88 15L41 35Z','@gold',ink,3)
        j+=mirror(scroll(40,20,.67),0)+jewel(0,0,1.38)
        s+=at(x,242,j)
    # Quiet dark foreground to separate the controls from the paving.
    s+=r(0,268,2100,212,'@wall')
    for i in range(35):
        x=i*60
        for y in (324,346,368,390,412,434,456,478):
            s+=at(x+(30 if y%44==16 else 0),y,p('-30 0Q0 -34 30 0M-21 0Q0 -23 21 0M-12 0Q0 -12 12 0','-','61babb',1.5,.12))
    render('terrace',2100,480,s,defs)

if __name__=='__main__':
    plaque()
    eaves()
    terrace()
