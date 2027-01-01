"""Paint original equipment, menu, combat and elemental sprites. Run from project root."""
from paint import at, e, g, grad, p, r, render, Path
import json

INK='2b1528'
G,W,J,R,D='@gold','fff9cf','@jade','@red','@ink'
defs=grad('gold','fffec2','ffdb62','ff9e26','ac4c23','ffdf6d')+grad('ink','544365','30213d','16152d')
defs+=grad('jade','c3fff0','24e9cf','00868e','123561')+grad('red','ffbc59','ff512a','ba1428','5a0d35')
defs+=grad('steel','ffffff','adeffd','65aaca','304775')+grad('paper','fffec7','ffdf99','c26e31')
palette=[('ffe35e','ff481c','820d29'),('fff18c','ffa92a','843c14'),('ffc7ff','ad64fc','521c92'),
         ('cdffb1','16dba9','005b69'),('ecffff','51d8ff','1948a0'),('ffd7f4','ff4595','741d61'),
         ('faff84','7bdb31','157840'),('ffecac','da874c','654037')]
for i,colors in enumerate(palette):
    defs+=grad('s'+str(i),*colors)+grad('b'+str(i),colors[2],'352041','11142d',colors[1])
icons={}

def add(name,body):
    assert name not in icons
    icons[name]=body

def path(d,f=G,w=5): return p(d,f,INK,w)
def oval(x,y,a,b,f,w=5): return e(x,y,a,b,f,INK,w)
def box(x,y,a,b,f,z=4,w=5): return r(x,y,a,b,f,INK,w,rad=z)
def line(d,f=W,w=3): return p(d,'-',f,w)
def flip(s): return g('scale(-1 1)',s)
def pair(s): return s+flip(s)
def turn(s,n): return ''.join(at(0,0,s,1,360*i/n) for i in range(n))
def spark(x,y,z=1): return at(x,y,p('0 -18L4 -4L15 0L4 4L0 18L-4 4L-15 0L-4 -4Z','fffed3'),z)
def gem(x,y,f=J,z=1):
    return at(x,y,path('0 -26L21 0L0 26L-21 0Z',G,4)+path('0 -18L14 0L0 18L-14 0Z',f,3)+p('0 -15V0H-11Z',W),z)
def tassel(x,y,z=1,f=R):
    return at(x,y,path('0 0Q-4 26 -15 37L3 31L13 40L8 0Z',f,4)+oval(4,2,8,7,G,3)+line('1 14L-4 26','ffb24d'),z)
def cloud(x,y,z=1,f=G):
    return at(x,y,path('-24 4Q-30 -8 -18 -10C-10 -37 28 -21 13 -3Q9 3 4 0L49 9L9 15L-52 11Z',f,4)+line('-17 1Q-12 -22 6 -10Q11 -1 1 -5','fffcc4',3),z)
def paw(f=G):
    return (path('-29 20C-26 7 -11 -5 0 -5S33 11 29 22S7 28 0 27S-33 36 -29 20Z',f,4)+
            pair(oval(11,-21,9,13,f,4)+oval(30,-7,7,10,f,4)))
def frame(body,i=1):
    rim=oval(0,2,72,72,D,5)+oval(0,-1,70,70,G,4)+oval(0,-1,62,62,'@b'+str(i),5)
    rim+=e(0,-1,55,55,'-',palette[i][0],2,.62)
    rim+=turn(path('43 -48Q43 -61 29 -67L49 -62L61 -48L66 -30Q56 -43 43 -43Z',G,3),4)
    return rim+at(0,-2,body,.83)+gem(0,62,'@s'+str(i),.44)+spark(-44,-46,.61)
def weapon(f):
    blade=path('-13 26L-16 -35L0 -78L17 -35L12 26Z','@steel')
    blade+=p('-10 16L-12 -35L0 -68L0 12Z',W)+p('0 -56L9 -34L6 19L0 25Z',f)
    blade+=box(-7,19,14,47,R)+line('-4 39L4 33M-4 51L4 45','ffba50',4)
    blade+=path('0 15Q26 28 43 3Q45 25 17 35H-17Q-45 25 -43 3Q-26 28 0 15Z',G)
    return at(0,2,blade+gem(0,23,f,.83)+gem(0,64,G,.56),1,42)+spark(47,-47,.73)
def armor(f):
    a=path('-50 -49L-15 -54L0 -27L17 -54L50 -49L36 2L49 48L0 66L-49 48L-36 2Z',f)
    a+=pair(path('4 -15L23 -52L44 -45L23 -10L0 17L-7 3Z',G,4)+path('19 -45Q31 -70 66 -50L54 -44L71 -22L34 -14Z',f)+
            path('29 -24L68 -38L73 -17L35 -8Z',G,4)+line('16 24L38 16M15 40L44 31','ffd063',6))
    return a+path('-40 1Q0 19 40 1L42 18L0 30L-42 18Z',D,4)+gem(0,16,G,.87)+spark(-37,-45,.75)
def charm(f):
    return tassel(0,33,.96)+oval(0,-8,46,46,G)+oval(0,-8,36,36,f,4)+oval(0,-8,14,14,D,4)+line('-26 -21Q-18 -39 0 -37')+gem(0,-47,f,.8)+pair(path('21 8Q45 4 57 -25Q64 17 38 28L44 18L23 25Z',G,4))+spark(-29,-27,.9)
def boot(f):
    return (path('-37 -58L30 -48L19 -7Q31 9 53 0L64 -9Q78 31 29 50H-50L-39 9Z',f)+
            path('-53 30Q21 45 65 7L60 33L29 55H-54Z',G)+path('-46 -63L40 -52L33 -29L-48 -40Z',G)+
            path('-4 -8Q-31 -2 -68 -32Q-57 -5 -31 1L-60 -4Q-50 13 -17 16Z','@steel')+gem(0,5,f,.8))
def gourd(f):
    return (path('-13 -59H12L11 -48C38 -44 37 -13 20 -7C71 26 35 64 0 64S-69 25 -20 -7Q-46 -36 -10 -48Z',f)+
            box(-17,-69,34,16,G)+oval(0,-4,31,9,R,4)+gem(0,20,G,.98)+line('-30 15Q-38 23 -32 38',W,5)+tassel(34,1,1.2))
def fan(f):
    s=path('0 48Q-54 6 -72 -27Q0 -96 72 -26Q44 17 0 48Z',f)
    for angle in range(-40,41,20):
        s+=at(0,45,line('0 0V-88',INK,6)+line('0 0V-88','ffe08b',3),1,angle)
    return s+path('-67 -26Q-1 -87 67 -26L62 -15Q0 -72 -62 -15Z',G,3)+gem(0,39,f,.78)
def drum(f):
    return oval(0,12,58,51,R)+box(-58,-16,116,43,f)+oval(0,29,58,29,G)+oval(0,-10,59,41,G)+oval(0,-11,49,33,'@paper',3)+at(0,-11,paw(R),.66)+pair(at(23,1,box(-6,-53,12,89,G)+oval(0,-52,14,16,R),1,30))
def pearl(f):
    return oval(0,-4,47,47,f)+e(-15,-25,17,10,W)+pair(path('0 49Q26 44 65 -12Q64 29 41 37L53 35L30 54L0 62Z',G))+gem(0,45,f,.82)+spark(22,-22,1.2)
def mirror(f): return oval(0,0,59,59,G)+oval(0,0,47,47,f)+turn(gem(0,52,J,.62),4)+p('20 -32Q-4 -4 28 19Q-6 37 -27 7Q-36 -18 20 -32Z',W)+spark(16,-3,.74)
for i,relic in enumerate([gourd,boot,mirror,pearl,fan,drum]):
    for j,make in enumerate([weapon,armor,charm,relic]):
        add('gear'+str(i*4+j),make('@s'+str(i)))
add('book',at(0,-3,path('-48 -54H39L49 56H-48Q-61 52 -53 36Z','@jade')+box(-48,33,102,28,'@paper',7)+
    box(-42,-59,97,96,'@s4',7)+box(-50,-61,19,104,R,6)+line('-39 -42H-24M-39 -9H-24M-39 19H-24',W,5)+at(14,-9,paw(),.82)+tassel(31,45,.76),1,-12)+spark(41,-46))
add('seal',at(0,-2,path('0 -68L51 -41L45 27L0 62L-45 27L-51 -41Z',G)+path('0 -53L40 -32L34 21L0 45L-34 21L-40 -32Z',R,4)+at(0,-4,paw(W),.86)+gem(0,49,J,.64),1,10)+spark(-28,-36,.83))
add('pouch',path('-35 -19L-49 -51L-18 -44L-3 -68L16 -46L46 -52L30 -18Q85 29 43 55Q0 74 -49 52Q-77 26 -35 -19Z',R)+
    path('-48 36Q-21 53 0 44Q29 55 49 36Q51 66 0 65Q-47 65 -48 36Z',G,4)+box(-40,-30,80,16,G,8)+
    pair(line('0 -17Q51 -55 53 -24Q48 -9 2 -16',INK,9)+line('0 -17Q51 -55 53 -24Q48 -9 2 -16','ffdb64',5))+
    gem(0,10,J,1.22)+tassel(48,-1,1,J)+spark(-28,-4,.83))
add('jar',pair(oval(45,-4,23,25,G)+box(23,29,18,34,G))+oval(0,11,49,43,'@jade')+box(-51,-13,102,15,G)+oval(0,-26,43,18,G)+
    path('-21 -39Q-28 -48 -16 -61L-10 -49Q0 -55 5 -75Q10 -53 20 -60Q32 -40 14 -36Z',R,4)+gem(0,19,R,1)+pair(cloud(33,26,.45)))
add('armory',flip(weapon('@s4'))+weapon(R)+gem(0,14,J,.9))
star=path('0 -66L19 -23L68 -15L32 17L43 62L0 40L-43 62L-32 17L-68 -15L-19 -23Z',G)+turn(p('0 0L0 -56L13 -16Z','fffddb'),5)
add('star',star)
add('reward',box(-58,-18,116,74,R,11)+box(-62,-37,124,51,G,17)+box(-48,-27,96,33,R,10)+
    pair(box(31,-30,13,83,G,4,3))+at(0,-35,star,.55)+box(-61,0,122,12,G)+gem(0,15,J,.86)+spark(-44,-34))
add('team',pair(path('0 -31L-65 -56Q-72 -24 -50 -5L-54 12Q-20 60 0 60Z','@paper')+path('-55 -42L-28 -28L-51 -14Z',R,3)+
    path('-53 -4Q-30 -24 -7 12L-12 28Q-38 28 -53 -4Z',D,3)+oval(-24,4,7,10,W,2))+gem(0,-28,R,.84)+path('-8 24H8L0 32Z',INK,3)+tassel(0,48,.73))
add('coin',oval(0,2,65,65,G)+oval(0,-4,61,61,G,4)+e(0,-4,49,49,'-','954425',6)+box(-19,-23,38,38,D,4,4)+line('-40 -2Q-39 -38 -8 -44',W,5)+spark(35,-37))
add('pill',oval(0,4,47,48,'@red')+e(-15,-17,16,11,W)+at(0,1,e(0,0,68,19,'-','ffcd52',7),1,-28)+spark(30,-43,1.2)+spark(-38,39,.72))

def crystal(f):
    return path('0 -68L43 -31L37 30L0 65L-37 30L-43 -31Z',f)+p('-38 -29L-17 -16L0 -61Z',W)+p('-17 -16L18 -16L0 57Z',W,'-',0,.46)+line('-38 -29L-17 -16H18L39 -29M-17 -16L0 59L18 -16',W,2)
bolt=path('6 -64L-43 9L-9 5L-17 65L46 -16L6 -10L35 -64Z',G)+p('11 -58L-31 2L-1 -2L-9 42L12 -11L-10 -8L21 -58Z',W)
add('essence',at(-34,19,crystal('@s5'),.6,-28)+at(35,17,crystal('@s4'),.57,30)+crystal('@s2')+at(0,-2,bolt,.63))
for i,n in enumerate([7,6,4,2,1]):
    token=path('0 -69L43 -45L38 28L0 57L-38 28L-43 -45Z',G)+path('0 -56L32 -38L27 22L0 42L-27 22L-32 -38Z','@s'+str(n),4)
    add('token'+str(i),tassel(0,39,.92)+token+at(0,-10,paw(W),.62)+gem(0,42,'@s'+str(n),.55)+''.join(oval((j-i*.5)*12,17,4,4,W,2) for j in range(i+1)))
flame=path('4 -66Q3 -38 28 -21L33 -40Q69 17 22 48Q0 64 -27 47Q-66 24 -37 -28L-29 -10Q-7 -28 4 -66Z',R)+p('-26 14Q-11 10 3 -28L27 8Q40 45 0 50Q-20 47 -26 14Z','ffda45')+p('1 0Q29 39 0 44Q-14 39 1 0Z',W)
feather=path('-48 57Q-49 9 -17 -28Q6 -56 65 -60L49 -31L32 -25L49 -24Q36 0 5 5L22 8Q10 27 -23 30Z','@steel')+line('-51 58Q-9 1 43 -41',INK,7)+line('-51 55Q-9 -2 43 -44',W,3)
wave=path('-55 13Q-21 32 -9 -20C1 -76 68 -56 58 -9Q37 -43 25 -10Q16 21 45 15Q-14 83 -55 13Z','@s4')+line('-38 26Q-7 44 8 -8T46 -32',W,7)+oval(-29,-19,11,13,'@s4',3)
sprout=path('-3 51Q-49 21 -55 -53Q-5 -47 4 -2Q19 -39 59 -38Q53 12 -3 51Z','@s6')+line('-36 -29Q-6 1 -2 42Q7 7 38 -18',W,5)
ice=turn(path('0 0L-13 -37L0 -65L13 -37Z','@s4',3)+line('0 -45V0',W,3),6)+gem(0,0,'@steel',.94)
rock=path('-61 37L-50 -17L-29 -10L-14 -53L25 -50L39 -4L56 0L64 37Z','@s7')+p('-51 -12L-34 -3L-43 16L-59 31Z M-12 -46L21 -43L7 -31L-24 -17Z','ffe4ac')+line('10 -20L-8 8L8 10L0 30','ffdb5b',5)
flower=turn(path('0 -4Q-37 -40 0 -62Q37 -40 0 -4Z','@s5',4),6)+oval(0,0,22,21,G)
gust=path('-62 -4Q12 -10 15 -26Q23 -54 -11 -35Q8 -73 42 -48Q79 11 -62 -4Z','@jade')+path('-34 14Q22 18 61 -14Q37 55 -19 47L10 27Z','@steel')
metal=turn(path('0 0L-14 -32L0 -61L14 -32Z',G,4),4)+gem(0,0,R,.86)
elements={'木':(sprout,6),'雷':(bolt,2),'土':(rock,7),'火':(flame,0),'水':(wave,4),'金':(metal,1),'风':(gust,3),'冰':(ice,4)}
for el,(symbol,i) in elements.items(): add('el'+el,symbol)
for j,el in enumerate('木雷土火水金风冰'):
    symbol,i=elements[el]
    add('stone'+str(j),crystal('@s'+str(i))+at(0,-2,symbol,.54)+spark(-23,-32,.77))
for k,el in enumerate('木雷土火水金风冰木雷风土木雷土火水金风冰'):
    symbol,i=elements[el]
    if k==8: symbol,i=flower,5
    if k==9: symbol=pair(at(32,0,bolt,.58))+bolt
    if k==6: symbol=feather
    if k>=10: symbol=turn(at(0,-47,cloud(0,0,.47)),3)+at(0,0,symbol,.75)
    add('move'+str(k),frame(symbol,i))
add('claw',frame(path('-49 45Q-74 -21 28 -62Q-46 -5 -3 39Z',R)+at(3,-2,weapon(R),.94)+p('-47 27Q-17 -16 54 -36Q-11 5 -27 40Z',W),0))
add('dash',frame(at(-16,8,gust,1.07)+at(16,1,boot(J),.67,-16),3))
add('leap',frame(cloud(0,43,1.14,'@steel')+path('-48 -6L0 -62L48 -6L0 -26Z',G)+path('-39 22L0 -15L39 22L0 11Z',W,4),4))
add('call',frame(at(0,-2,paw(),1.5),2))
add('rage',frame(flame+at(0,8,paw(W),.69),0))
add('joystick',frame(turn(path('0 -54L10 -35L0 -22L-10 -35Z',G,3),4)+gem(0,0,J,1.2),3))
arrow=path('-45 -51L20 -7L-45 43L4 37L58 -7L4 -51Z',G)+line('-24 -42L39 -7L-28 35',W,4)
add('forward',at(-21,0,arrow,.87)+at(24,0,arrow,.87))
add('next',frame(arrow,1))
add('prev',frame(flip(arrow),1))
add('close',frame(at(0,0,box(-12,-58,24,116,G,5,4)+box(-58,-12,116,24,G,6,4)+gem(0,0,R,.6),.94,45),0))
add('pause',frame(pair(box(8,-43,23,86,G,5)),1))
add('resume',frame(path('-32 -47L53 0L-32 47Z',G),3))
add('retry',frame(path('-48 11Q-46 -44 12 -37L9 -58L55 -19L7 9L10 -13Q-34 -15 -23 24Q-9 53 34 24Q9 75 -30 49Q-52 35 -48 11Z',G),4))
add('trash',frame(box(-36,-23,72,85,R,10)+box(-17,-54,34,24,G)+box(-47,-39,94,17,G)+pair(line('13 -7V39',W,6)),0))
add('lock',oval(0,-16,34,44,G)+oval(0,-16,19,27,D)+box(-51,-8,102,69,G,10)+oval(0,18,11,11,D,3)+box(-6,23,12,20,D,2,2))
add('check',path('-62 0L-44 -17L-14 8L44 -51L66 -37L-16 55Z',J))
add('help',frame(path('-40 -22Q-31 -72 20 -50Q66 -30 23 6L13 17H-10Q-13 2 9 -16Q23 -40 2 -39Q-11 -37 -15 -17Z',G,4)+oval(1,42,13,13,G,3),3))
sound=path('-53 -18H-31L6 -48V49L-28 20H-53Z',G)
add('sound',frame(sound+line('22 -20Q39 0 22 21M37 -36Q68 0 37 37',W,8),3))
add('mute',frame(sound+line('21 -19L54 17M21 17L54 -19','ff7548',9),0))
add('supply',crystal('@s2')+at(-24,20,icons['pill'],.64)+at(31,9,icons['token3'],.62,20))
add('hp',path('0 61Q-86 0 -49 -42Q-24 -64 0 -33Q31 -64 53 -35Q80 4 0 61Z',R)+line('-40 -16Q-35 -40 -17 -31',W,6))
add('mp',path('0 -68Q93 39 0 62Q-93 43 0 -68Z','@s4')+line('-20 -1Q-36 20 -18 32',W,6))
add('time',oval(0,0,59,59,G)+oval(0,0,47,47,D)+line('0 -32V0L24 12',W,9)+oval(0,0,8,8,J,3))
add('boss',pair(path('0 -31Q-21 -31 -58 -62L-55 -16L-38 -2L-53 13L-30 21L-22 52L0 61Z',R)+path('-60 -1L-11 11L-14 26Q-42 23 -60 -1Z',W,4))+gem(0,-23,G,.8))
add('wear',frame(path('0 -59L53 -5H21V50H-21V-5H-53Z',G),3))
add('remove',frame(path('0 59L53 5H21V-50H-21V5H-53Z',G),0))
add('map',at(0,0,path('-57 -49L-20 -35L22 -53L59 -37V56L20 40L-20 57L-57 43Z','@paper')+line('-17 -31V49M19 -45V35','ca713d',4)+line('-42 21Q-18 -6 9 -6T44 -25','b52526',5)+gem(32,-18,R,.75),1,-9))
add('sword',weapon(R))
add('armor',armor(J))
add('ring',charm(J))
add('relic',gourd(R))
add('flag',path('-35 66L-27 -55L-14 -55L-18 63Z',G)+path('-21 -48Q12 -67 64 -39L40 -18L59 12Q20 -8 -24 7Z',R)+gem(5,-23,G,.7))
add('fight',at(0,0,icons['armory'],.9))
add('shrine',frame(icons['jar'],1))
add('gift',frame(icons['reward'],0))
add('finish',frame(icons['flag'],3))
add('backpack',frame(icons['pouch'],1))
add('equip',frame(icons['armor'],4))
add('contract',frame(icons['seal'],2))
add('journal',frame(icons['book'],3))
for k,el in enumerate('火土风金水木冰火雷土',20):
    symbol,i=elements[el]
    crest=[flame,rock,gust,weapon(G),wave,sprout,ice,fan(R),drum(G),crystal('@s7')][k-20]
    add('move'+str(k),frame(turn(at(0,-48,gem(0,0,W,.46)),4)+at(0,0,crest,.76),i))

for k,el in enumerate('木火金风水木冰冰雷土',30):
    symbol,i=elements[el]
    crest=[sprout,flame,metal,feather,wave,flower,crystal('@s4'),ice,bolt,rock][k-30]
    add('move'+str(k),frame(turn(at(0,-48,gem(0,0,W,.55)),3)+at(0,0,crest,.72),i))

for k,el in enumerate('水水火火木金金风冰雷',40):
    symbol,i=elements[el]
    crest=[oval(0,0,41,41,'@s4')+gem(0,0,W,1.2),wave,flame,feather,flower,
           crystal(G),weapon(G),gust,ice,bolt][k-40]
    add('move'+str(k),frame(turn(at(0,-48,gem(0,0,G,.6)),6)+at(0,0,crest,.67),i))

if __name__=='__main__':
    n=10
    rows=(len(icons)+n-1)//n
    sheet=''.join(at((i%n)*160+80,(i//n)*160+80,s,.97) for i,s in enumerate(icons.values()))
    render('treasures',n*160,rows*160,sheet,defs,1.2)
    lines=['# Generated by tools/treasures.py','extends RefCounted','const NAMES = [']
    names=list(icons)
    for i in range(0,len(names),n):
        lines.append('    '+json.dumps(names[i:i+n],ensure_ascii=False)[1:-1]+',')
    lines.append(']')
    Path('src/glyphs.gd').write_text('\n'.join(lines)+'\n',encoding='utf8')
    print(len(names),'icons')
