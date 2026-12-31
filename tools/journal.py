"""Silk backdrops and small interface assets for the mobile bestiary."""
from paint import R, grad, e, r, p, at, g, render, pine, pagoda, fog
from fauna import white, ink, ivory, gold, gem, leaf, P, E, L, defs
from math import pi,sin,cos

def panel():
    # The same ink landscape must be produced both alone and after realm.world().
    R.seed(3211)
    de=grad('paper','ffe8aa','fff8dc','ffeabb','efc083')+grad('cedar','522839','ae5632','641f22','411d32',x='100%',y='0%')
    de+=grad('cliff','e6ae78','ffebba')+grad('hills','75aea2','f9e6ae')+grad('water','78b7ae','cfe0b4')
    s=r(22,17,756,536,'@paper','53253a',5,rad=9)
    s+=e(422,189,128,128,'ffbe64','-',1,.42)+e(422,189,118,118,'fff6d2')
    for a,b,k in [(25,110,.49),(257,93,.37),(524,133,.41),(450,216,.58),(112,190,.62)]:
        s+=fog(a,b,k)
    for j,(color,y) in enumerate([('@cliff',205),('@hills',248)]):
        for i in range(9):
            x=59+i*74
            h=y-38*sin(i*7.92+j*2.6)
            s+=p(f'{x-13} 307 Q{x} {h} {x+25} {h} q28 -32 47 7 Q{x+91} {h+57} {x+112} 307Z',color)
    s+=r(41,297,718,56,'@water')
    for i in range(62):
        s+=e(76+i*537%658,299+i*29%49,6+(i%7)*4,1.5,'fcf7bc','-',1,.81)
    s+=pagoda(629,274,.56,'a75a35','236371','47807e','ffda84')
    s+=pagoda(698,277,.34,'b25c38','375d69','619185','ffda84')
    s+=p('504 323Q557 232 656 249T758 198L758 353H594Z','629985')
    s+=p('44 205Q79 269 197 272L302 337L41 353Z','397e76')
    for x,y,z in [(79,270,1.35),(116,272,.79),(154,291,.65),(688,280,.91),(720,285,1.18),(575,281,.72)]:
        s+=pine(x,y,z,'236472','589270')
    for i in range(3):
        x,y=517+31*i,100+(i%2)*19
        s+=L(f'{x} {y} q6 -3 12 4q7 -10 18 -10','705452',2)
    for i in range(2):
        b=p('38 302Q157 299 181 326Q280 326 334 355H39Z','27616a')
        b+=p('47 308Q78 313 107 327L73 319L98 349L41 346Z','174552')
        for x,y,a,k in [(88,347,-16,.75),(110,350,29,.7),(122,349,53,.62),(149,350,69,.47)]:
            b+=leaf(x,y,k,a,'@leaf')
        s+=g('translate(800 0) scale(-1 1)',b) if i else b
    s+=r(39,352,722,184,'fff0c7')+r(40,352,720,5,'ad6941')+r(41,533,718,4,'bf8239')
    s+=r(51,32,698,505,'-','ac6f32',2,rad=5)
    for x in [27,773]:
        s+=r(x-17,14,34,538,'@cedar',ink,4,rad=10)
        for y in [1,514]:
            s+=r(x-23,y+3,46,41,'@gold',ink,4,rad=7)+r(x-22,y+13,44,19,'@jade',ink,2)
            s+=gem(x,y+22,.73,'@berry')
    for x in [70,710]:
        s+=L(f'{x-7} 69v-24h26m-26 15h17v-15 M{x-7} 503v22h26m-26 -14h17v14','ad713c',3)
    render('silk',800,560,s,defs+de,1.5)
def discs():
    s=E(190,190,181,181,'@gold',5)+E(190,190,171,171,'@jade',4)+e(190,190,156,156,'@parchment','ffe397',3)
    s+=e(190,190,136,136,'-','dea55e',1.8)
    for j in range(12):
        a=j*30
        s+=at(190,190,L('-29 -161L-19 -165H-8L0 -160L8 -165H19L29 -161','f8c651',2.5),1,a)
    for j in range(4):s+=at(190,190,gem(0,-165,.88,'@berry'),1,90*j)
    s+=e(190,295,90,12,'9e632c','-',1,.26)
    render('aureole',380,380,s,defs+grad('parchment','efb75b','fff4bb','f8c276'),1.4)
    # A different engraved face on each rank, readable even without colour.
    seals=[]
    for i,col in enumerate(['@stone','@gold','@pond','@violet','@berry']):
        bg=E(50,50,44,44,'@gold',4)+E(50,50,37,37,col,3)
        for j in range(i+1):
            bg+=at(50,50,p('0 -43L4 -36L0 -31L-4 -36Z',white),1,(j-i/2)*23)
        symbols=[P('32 43H68V67H32Z','@light',3)+L('36 52H64M50 43V67',ink,3),
                 P('22 43L40 49L50 31L60 49L78 43L68 66H32Z','@light',3),
                 P('49 24L72 52L49 78L26 52Z','@light',3)+p('50 38L61 53L50 64L39 53Z','0173a7'),
                 P('19 66L38 41L44 49L56 28L81 66Z','@light',3)+L('38 66L50 55L58 66',ink,2),
                 P('50 19L57 43L80 39L64 55L73 74L50 63L28 74L34 55L19 39L42 43Z','@light',3)+e(50,50,6,6,'cb3436')]
        seals.append(at(100*i,0,bg+symbols[i]))
    render('seals',500,100,''.join(seals),defs,2)
    # Brush and paper ledger for the journal tab.
    body=P('21 14L79 21L79 95L21 88Z','@jade',4)+P('25 19L75 25L75 87L25 81Z','@light',2.5)
    body+=p('27 79L49 50L55 57L65 41L72 84Z','5c9c83')+e(46,37,9,9,'f0713e')
    for x,y in [(11,8),(75,14)]:
        body+=r(x,y,16,86,'@berry',ink,3,rad=5)
        for y2 in [y,y+71]:body+=r(x-1,y2,18,14,'@gold',ink,3,rad=3)
    body+=at(63,65,r(-5,-60,10,64,'@gold',ink,3,rad=4)+P('0 0Q-12 4 -5 23Q9 17 0 0Z','@night',3),1,37)
    render('book',106,106,body,defs,3)
    body=P('49 5L94 35L86 74L51 99L13 75L7 35Z','@gold',5)+E(51,52,34,34,'@berry',3.5)
    for x,y in [(32,47),(44,36),(59,36),(71,47)]:
        body+=E(x,y,5.4,7.8,'@light',2.3)
    body+=P('32 66Q49 33 70 65Q75 79 52 72Q31 78 32 66Z','@light',2.8)
    render('seal',106,106,body,defs,3)



def runes():
    # Hand-cut, single-colour glyphs for native skills. The fourth cell stays free for the hero.
    c='@glyph'
    sym=[
        p('86 139Q75 108 49 95L80 107Q53 106 37 66Q77 64 86 103Q84 42 141 36Q130 100 94 101L124 64Q97 87 94 110Q132 92 145 106Q105 112 93 139Z',c),
        p('80 42L124 36L93 78L128 71L62 143L80 96L50 100Z M45 90Q26 45 65 42L57 57Q40 60 45 90 M131 97Q155 132 99 142L115 122Q137 120 131 97',c),
        p('29 124L53 72L74 91L97 35L141 122L103 108L95 79L76 115L56 100L48 126Z M43 134L97 118L140 134Z',c),
        '',
        p('89 32Q77 57 61 76C13 141 138 163 132 97Q130 74 89 32 M89 66Q139 122 86 126Q42 120 89 66Z',c)+e(77,104,6,10,c),
        p('34 115Q56 105 56 80Q59 50 79 50L79 37L101 37L101 50Q121 50 124 80L128 99L147 115L145 123H34Z M72 128H108Q90 151 72 128',c)+L('51 104H128','ab5b22',6),
        p('34 134Q40 50 143 36L128 64L94 77L122 75Q113 92 80 95L99 102L58 116L88 73Q38 125 34 134Z',c),
        p('118 41Q51 30 45 93Q44 138 94 139Q128 138 141 105Q97 137 72 99Q51 62 118 41Z M107 55L113 76L133 84L113 89L105 112L99 90L79 84L100 77Z',c),
        ''.join(at(90,89,p('0 -8Q-28 -28 0 -57Q28 -28 0 -8Z',c),1,n*60) for n in range(6))+e(90,89,9,9,c),
        p('35 51L76 68L89 36L103 68L145 51L117 99L108 80L89 64L75 81L64 100Z M83 78L105 78L95 97L111 94L74 145L83 108L67 112Z',c)]
    colors=['20885b','7838c4','b45121','de3927','008aca','ce7907','0a978a','4383db','d53d6e','4c34b0']
    art=''
    de=grad('rim','fff6a7','ffb343','aa4430','ffd65a')+grad('glyph','fffef9','fff0b9')
    for i,color in enumerate(colors):
        if i==3:continue
        de+=grad('core'+str(i),'211937',color,color)
        core=E(90,91,85,85,'@rim',4)+E(90,90,74,74,'@core'+str(i),5)+e(90,90,66,66,'-',ivory,2,.6)
        core+=at(0,4,sym[i].replace('url(#glyph)','#271737'),1,0,.5)+sym[i]
        core+=L('41 47Q78 4 132 35',ivory,3)
        art+=at(i%5*180,i//5*180,core)
    render('sigils',900,360,art,de,1.6)

if __name__=='__main__':
    panel()
    discs()
    runes()
