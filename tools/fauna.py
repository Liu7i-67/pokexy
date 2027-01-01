"""The non-hero spirits. All figures face right in a 300 x 240 design space.
Each drawing is assembled in painter's order. Articulation rotates at anatomical
joints; the atlas is generated from the same drawings as the journal and portraits.
Run python tools/fauna.py. No external images required.
"""
from pathlib import Path
from attacks import Attack
from PIL import Image, ImageDraw, ImageOps
from paint import g, at, p, r, e, grad
import math, io, resvg_py
ink='281b2e'
ivory='fff4d6'
gold='ffd45c'
white='fffdf1'
ramen='ff8648'
pal={
'gold':'fff49c ffca3e ec7729','light':'ffffff fff5d1 f1b678','clay':'ffb873 dd6533 973044',
'grass':'ceff73 7dcc30 198446','jade':'48dfbd 049373 105664','leaf':'72e180 1ba859 05585b',
'berry':'ffac65 f33641 9d1836','rose':'ffecbb ff8979 df2661','bark':'bb6940 7c382d 442235',
'violet':'e0b3fc 9960df 5133b0','night':'6153aa 3b306d 221c49','silk':'ff94c2 d34391 782867',
'stone':'a3bac3 627489 393657','slate':'57637d 383757 20203b','lava':'fff486 ff9633 e8311a',
'pond':'9bf7fc 24b1da 2352a2','deep':'46caca 1174a3 193e77','china':'fffdf2 b4edfa 669ede',
'ice':'fbffff a0f5ff 437fd6','snow':'ffffff fff6ee b5bded','purple':'ac99ff 7559d3 493779',
'wind':'d0ffdb 4edac5 088ba0','bronze':'ffe484 d99b3e 864622','fur':'ffde88 f5a442 c85025'}
defs=''.join(grad(k,*v.split()) for k,v in pal.items())
def P(d,f,w=5):
    return p(d,f,ink,w)
def L(d,col=ink,w=3):
    return p(d,'-',col,w)
def E(x,y,rx,ry,f,w=5):
    return e(x,y,rx,ry,f,ink,w)
def turn(s,x,y,degrees):
    return g(f'rotate({degrees} {x} {y})',s)
def flip(s,x=0):
    return g(f'translate({x*2} 0) scale(-1 1)',s)
def zoom(s,x,y,sx,sy):
    return g(f'translate({x} {y}) scale({sx} {sy}) translate({-x} {-y})',s)
def iris(x,y,z=1,shade='fc8823',reverse=False,tilt=-6):
    if blink:
        return at(x,y,L('-12 1Q0 11 12 -1',ink,5),z)
    s=E(0,0,11.7,15.7,ink,2)+e(.5,3,9.8,11.8,shade)+e(1,-2,8.7,11.7,ink)
    s+=p('-9 3Q-1 16 9 3Q5 19 -4 14Z','fff7ac','-',1,.84)
    s+=e(4,-7,4.7,4.9,'ffffff')+e(-4,6,2.3,2.3,white)+e(-5,-7,1.7,1.7,'baffff')
    s+=p('-17 -13Q-1 -19 9 -11L-11 -6Z',ink)
    if fierce:s+=L('-16 -18Q-1 -16 13 -8',ink,4)
    return at(x,y,flip(s) if reverse else s,z,tilt)
def grin(x,y,z=1):
    s=p('-6 -6Q0 -9 7 -6L1 0Z',ink)
    if cast:
        s+=P('-13 0Q-3 6 13 -1Q13 15 2 15Q-9 16 -13 0','b72347',3)+p('-6 10Q1 4 10 9Q1 17 -6 10','ff8790')
    else:s+=L('-12 2Q-5 7 0 0Q6 6 12 0',ink,3)
    return at(x,y,s,z)
def gem(x,y,z=1,c='@pond'):
    return at(x,y,P('0 -18L14 -1L0 17L-14 0Z','@gold',3)+p('0 -12L9 0L0 11L-9 0Z',c)+p('0 -10L6 -1L-2 2L-7 0Z',white),z)
def foot(x,y,z,angle,fill='@bark'):
    return at(x,y,P('-15 -25Q-24 -18 -20 -3Q-11 4 15 0Q24 -1 21 -10Q19 -18 10 -18L8 -27Z',fill,4)
        +L('5 -2Q3 -9 8 -11 M13 -2Q11 -8 15 -10',ink,2.8),z,angle)
def paw(x,y,z=1,angle=0,fill='@light'):
    return at(x,y,E(0,0,16,15,fill,4)+L('0 6L1 13M8 4L9 11',ink,2.4),z,angle)
def cord(x,y,z=1,a=0):
    s=P('-4 0Q-9 19 -22 27L-9 24L-13 40Q2 33 3 13Q5 31 19 34L14 23L24 25Q8 7 7 -1Z','@berry',3.5)
    s+=E(0,0,9,9,'@gold',3)+L('-6 2H6 M0 3V8',ink,2.4)
    return at(x,y,s,z,a)
def stroke_glow(x,y):
    return at(x,y,p('0 -14Q1 -2 11 0Q1 1 0 14Q-2 1 -11 0Q-2 -2 0 -14','fffba0'))
def leaf(x,y,z,a,fill='@grass'):
    s=P('0 0Q-34 -21 -17 -57Q-8 -71 0 -91Q35 -42 16 -14Q11 -4 0 0Z',fill)
    s+=p('-1 -6Q-15 -37 1 -78Q20 -31 -1 -6', 'ecff88','-',1,.47)
    s+=L('0 -5Q-4 -34 0 -64M-2 -24L10 -39M-2 -39L-12 -47','116746',3)
    return at(x,y,s,z,a)
def joint(original, first, second, third):
    """Override one articulated part during a combo, in wind-up/contact/follow/return order."""
    return hit.sample(first,second,third) if hit else original

def sprout(adult):
    # Leaf-eared seed courier. The curled seedling tail becomes a flower parasol.
    s=''
    if adult:
        for i in range(9):
            a=40*i+joint(flare*14+breath*2,[-5,9,17,4],[16,-21,-35,-38],[-13,23,54,76])
            petal=P('-7 0Q-49 -48 -28 -84L-7 -115L3 -105L14 -116Q52 -74 21 -25L9 1Z','@rose',4)
            petal+=p('-6 -5Q-24 -60 -7 -102L3 -84L14 -105Q33 -60 4 -4','f8465b')
            petal+=p('-2 -32Q-12 -56 -4 -79Q11 -58 -2 -32',gold)
            s+=at(127,113,petal,joint(.97+flare*.07,[.81,.97,1,.97],[.96,.88,.98,.97],[.67,1.07,1.12,.99]),a)
        s+=E(127,113,65,65,'@gold',5)
        s+=leaf(99,181,.96,-82+stride*7,'@jade')+leaf(114,175,.83,-115+stride*9)
    else:
        tail=P('126 180Q72 225 31 181C-3 146 16 85 67 95C83 98 94 108 91 130Q73 155 48 140Q66 175 110 141Z','@leaf',6)
        tail+=p('26 162Q4 130 37 108Q53 94 74 107Q41 100 36 130Q31 160 68 176L53 179L78 191Q42 187 26 162','b4eb42')
        tail+=L('77 112Q42 97 43 136Q47 158 72 163','f9ffae',5)
        s+=turn(tail,110,176,joint(5*breath+9*stride-12*flare,[-20,25,13,4],[18,-28,-11,0],[21,-33,-22,-8]))
    s+=foot(113-18*stride,225-step_a,.98,16*stride)+foot(184+17*stride,225-step_b,.87,-15*stride)
    torso=P('123 134Q72 166 97 197Q115 218 168 205Q212 200 196 145Z','@leaf')
    torso+=e(160,175,31,28,'@light')+p('144 191Q137 175 148 167Q145 179 154 183Q156 165 173 161Q176 186 154 196Z','8bc533')
    torso+=P('105 132Q65 141 80 181L114 173L139 150L152 166L170 152L203 164L207 145Z','@jade',4)
    torso+=p('85 171L116 142L102 168Z M184 154L180 143L199 156Z','70e389')
    torso+=cord(144,158,.77,13+stride*14)
    s+=at(dx,dy,torso)
    # Front rake is a germinating nut with a three-leaf crown.
    stalk=P('206 192Q225 171 217 147L229 148Q239 184 217 204Z','@bark',4)
    stalk+=leaf(228,156,.43,-54)+leaf(226,154,.51,38)+leaf(226,156,.40,79,'@leaf')
    stalk+=P('211 140Q220 124 235 133Q250 140 235 156Q214 164 211 140Z','@gold',3.6)
    if adult:
        stalk+=leaf(238,150,.57,71,'@jade')+leaf(238,145,.59,38)
        stalk+=E(230,147,17,16,'@berry',4)+e(226,141,6,5,ivory)
    s+=turn(P("182 164Q195 156 218 166L219 184L181 186Z","@leaf",4)+stalk+paw(219,176,.92,-41),210,188,joint(-16+40*flare+stride*7,[-32,43,68,6],[-29,25,19,-4],[71,13,-21,-12]))
    if not adult:s+=paw(103+dx+stride*12,181+dy,1.01,11+stride*24)
    # Seed mask, cheeks and bud-shaped brows stay through evolution.
    face=leaf(156,79,.86,33+4*breath+11*flare)
    face+=leaf(128,82,1.06,-52-9*breath-18*flare)
    face+=P('91 90Q92 66 117 56Q137 46 173 52Q214 55 215 106L229 115L214 121L223 128L199 136Q158 170 103 142L72 134L81 127L69 117L82 113L67 103L88 104Z','@grass',5.5)
    face+=p('81 108L107 112Q129 79 164 114Q186 84 211 106L221 116L205 121L213 127Q186 137 170 143Q124 157 89 131L101 126L78 119L94 118Z','@light')
    face+=p('95 115Q119 87 143 101L122 114L131 119L100 124L106 117Z M179 107Q199 87 214 109L209 115L189 120Z','2c6f40')
    face+=p('104 91Q125 69 142 93Q119 87 104 91M181 88Q202 69 208 90Q193 83 181 88',ivory)
    face+=iris(132,111,1.03,'c37918')+iris(192,106,.86,'c37918',True,8)+grin(165,126)
    face+=e(111,129,10,4,'ff9360')+e(207,121,6,3,'ff9360')
    face+=P('131 62Q107 64 103 39Q133 35 147 54Q153 28 184 31Q186 61 158 62Z','@leaf',4)
    face+=E(145,54,17,16,'@berry',4)+e(139,48,6,4,'fff8c9')
    if adult:
        face+=P('120 55L111 29L132 43L145 15L156 42L177 28L170 57L146 73Z','@gold',4)+gem(145,51,.96,'@berry')
        face+=p('94 114L111 106L102 115L121 112L107 122Z M209 104L201 111L212 108Z','ffbc45')
        s+=P('109 151Q82 171 57 182Q65 197 90 191L72 210Q109 214 126 187L132 163Z','@rose',4)
        s+=p('78 185L105 171L100 179L110 175L84 201L101 181Z',ivory)
        s+=paw(110+dx+stride*12,171+dy,.94,11+stride*24)
    return s+at(dx,dy+breath*2,turn(face,152,142,angle))
def storm(adult):
    # Ear dishes listen for lightning, then discharge through the wing tips.
    s=''
    def wing(far):
        if adult:
            w=P('0 12Q-39 -97 -117 -102L-95 -74L-145 -87L-115 -49L-144 -49Q-107 -13 -127 33Q-76 0 -83 60Q-33 23 -37 87L5 54Z','@night',5.5)
            w+=p('-10 29Q-27 -34 -108 -68L-87 -40L-117 -41L-102 12Q-80 -9 -74 35Q-55 12 -40 35Z','@violet')
            w+=P('-29 15L-113 -59L-80 -52L-110 -89L-32 -35L-60 -40Z','@gold',3.3)
            w+=p('-98 1L-92 -18L-67 -7L-77 -27L-44 6L-74 -2L-57 23Z','70ecff')
            w+=L('-108 12Q-122 -2 -115 -23','ffda60',3)
        else:
            w=P('0 23Q-23 -66 -101 -71Q-93 -47 -85 -46L-109 -47Q-79 -15 -105 24Q-65 -3 -54 42Q-27 15 -14 63L12 44Z','@night',5.3)
            w+=p('-10 24Q-34 -24 -84 -46L-71 -32L-91 -36Q-74 -18 -88 8Q-66 0 -52 26Q-32 7 -15 40Z','@silk')
            w+=p('-76 -35L-19 2L-42 -1L-22 22L-62 -5L-43 -3Z','ffdd65')
            w+=L('-52 30Q-52 3 -74 -20','4f1b55',3)
        ang=18*breath+26*stride+27*coil-36*flare
        if hit:
            if adult:
                ang=joint(ang,[22,-44,-57,-14],[-28,9,17,5],[36,-9,-29,-4])
                if far and hit.step==1:
                    ang=-ang-19
            else:
                ang=joint(ang,[14,-29,-42,-9],[-39,12,26,7],[27,-52,-68,-19])
                if far and hit.step==1:
                    ang=-ang-11
        return at(182 if far else 113,109 if far else 118,flip(w) if far else w,.73 if far else .89,-ang if far else ang)
    s+=wing(True)+P('126 118Q86 164 100 192L111 186L96 219L121 212L110 231L154 197Q190 198 195 144Z','@night')
    s+=P('101 212L124 193L125 202L151 188L113 224L120 207Z','@gold',3)
    s+=wing(False)
    s+=P('116 116Q83 162 128 188L146 205L161 189Q202 185 196 131Z','@violet')
    s+=P('96 125Q107 160 133 165L149 188L175 162L201 151L186 126Z','@light',4)
    s+=gem(149,161,.92,'@pond' if adult else '@silk')
    for a,b in [(127,188),(177,187)]:
        s+=at(a,b,P('-9 -7Q-18 11 -3 18L1 12L9 17L16 2L8 -8Z','@gold',3),.84,-18)
    ear=P('-15 4Q-43 -23 -21 -74Q7 -57 16 -16L7 1Z','@violet')
    ear+=p('-16 -8Q-31 -21 -19 -61Q-1 -41 1 -14Z','59254c')+p('-19 -17L-19 -37L-11 -28L-11 -42L-4 -15Z','ff98a0')
    face=at(127,89,ear,1,-15-coil*10)+at(195,74,flip(ear),.87,12+coil*13)
    face+=P('103 88Q111 53 155 56Q199 44 218 87L231 96L221 103L228 117L205 122Q178 155 119 137L88 127L96 115L78 110Z','@night',5.2)
    face+=p('89 107L119 105Q123 73 160 91L170 105L184 83Q202 67 216 92L211 106L221 114L195 115Q175 140 129 129L104 122L111 116Z','@violet')
    face+=p('120 119Q134 97 163 115Q180 111 193 111L207 114Q179 146 130 134Z',ivory)
    if adult and not cast:
        face+=L("148 121Q165 127 187 117",ink,3)+P("177 121L180 129L185 119Z",white,2)
    else:
        face+=P('152 119Q167 123 185 115L175 137L161 134Z','822445',2.5)
        face+=p('154 121L160 131L164 121 M172 120L177 128L183 118',white)
    iris_color='37e6fe' if adult else 'ffac13'
    face+=iris(144,103,1.07,iris_color)+iris(199,99,.85,iris_color,True,8)
    if adult and not blink:face+=L("124 82L156 96M185 94L209 81",ink,5)
    face+=p('161 112Q167 108 174 111L168 116Z',ink)
    face+=p('112 99L131 112L117 112L126 123L101 106L116 108Z M216 98L206 108L214 111Z',gold)
    if adult:
        s+=P('117 165L89 184L107 184L88 215L126 192L111 194L135 169 M169 164L186 197L187 183L209 199L191 165Z','@gold',3.6)
        face+=P('158 96L129 80L106 77L92 39L128 62L121 45L148 58L157 18L175 58L201 41L196 59L224 34L211 73L186 80Z','@gold',4)
        face+=gem(160,67,1.26,'@pond')
    else:
        face+=P('125 71L146 66L134 46L172 59L161 66L178 74L144 85L151 75Z','@gold',3)
    return at(0,dy,s+at(dx,0,turn(face,155,128,angle)))


def draw(key,frame=0):
    global frame_ix,blink,fierce,cast,dx,dy,angle,step_a,step_b,breath,stride,coil,flare
    global hit
    hit = Attack(*divmod(frame-12,4)) if frame>=12 else None
    if hit:
        frame = (5,6,7,9)[hit.phase]
    frame_ix=frame
    blink=frame in [2,8]
    fierce=frame in [5,6,7,9,10,11]
    cast=frame==6
    breath=[0,1,0,0,0,0,0,.4,0,0,-.5,.6][frame]
    stride=[0,0,0,1,-1,0,0,0,0,0,0,0][frame]
    coil=int(frame==5)
    flare=[0,0,0,0,0,0,1,.31,0,0,.18,.68][frame]
    step_a=max(0,stride*12)
    step_b=max(0,-stride*12)
    dx=[0,0,0,4,5,-9,13,6,-7,0,4,-2][frame]
    dy=[0,-4,2,-5,-5,12,-2,4,6,-1,0,-4][frame]
    angle=[-3,0,0,6,2,-11,9,4,-14,3,-6,5][frame]
    if hit:
        # Settle the face and weight separately from articulated weapons.
        dx=joint(dx,[-5,6,3,1],[-4,4,6,1],[-6,7,5,0])
        dy=joint(dy,[4,0,3,1],[0,3,1,0],[9,-2,-4,0])
        angle=joint(angle,[-9,6,11,3],[8,-8,-5,-1],[11,-10,-14,-3])
        stride=joint(stride,[0,.5,.25,0],[.3,-.6,-.35,0],[-.3,.7,.5,.1])
        flare=joint(flare,[0,.68,.3,.1],[.2,.85,.52,.1],[0,1,.74,.18])
    if key in ['bud','bloom']:
        figure=sprout(key=='bloom')
    elif key=='volt':
        figure=zoom(storm(True),150,112,.91,.96)
    elif key=='dusk':
        figure=storm(False)
    else:
        figure=globals()[key]()
    return hit.body(key,figure) if hit else figure

def raster(s,z=1):
    data=f'<svg xmlns="http://www.w3.org/2000/svg" width="480" height="360" viewBox="-90 -70 480 360" stroke-linecap="round" stroke-linejoin="round"><defs>{defs}</defs>{s}</svg>'
    return Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=data,zoom=z,skip_system_fonts=True))).convert('RGBA')

def review(keys,frames=(0,5,6)):
    out=Image.new('RGB',(len(frames)*360,len(keys)*280),'#fdf2d7')
    for y,k in enumerate(keys):
        for x,f in enumerate(frames):
            a=raster(draw(k,f),2).resize((480,360),Image.Resampling.LANCZOS).crop((60,30,420,310))
            out.paste(a,(x*360,y*280),a)
    out.save("build/QA/draw.png")


def warden():
    # A shrine guardian. The mane curls like carved clouds around a basalt muzzle.
    def bracer():
        s=P('-31 -27L-15 -47L12 -43L30 -31L37 -3L33 18L15 34L-22 33L-42 14L-45 -11Z','@slate',6)
        s+=P('-31 -17L-19 -36L10 -33L26 -26L27 -10L13 1L-16 -2Z','@stone',3.5)
        s+=p('-24 -23L-16 -34L9 -31L-11 -29Z','dde6da')
        s+=P('-40 -6L-19 -11L0 -1L-1 23L-13 32L-34 25L-42 16Z','@stone',4)
        s+=P('1 -3L19 -10L33 -1L29 19L14 27L-1 22Z','@stone',3)
        s+=p('-36 2L-22 -4L-12 0L-25 4L-27 18Z M6 2L19 -4L27 0L12 7L7 16Z','@lava')
        s+=P('-46 -14L-33 -32L-20 -30L-15 -17L-25 -6L-32 6L-49 2Z','@slate',4)
        return s
    s=foot(112-20*stride,225-step_a,1.36,6*stride,'@slate')+foot(184+18*stride,225-step_b,1.29,-6*stride,'@slate')
    s+=P('73 121Q141 80 195 115L211 161L185 202L151 192L132 197L83 183Z','@slate',6)
    s+=P('92 135L141 149L210 121L191 169L155 194L113 166Z','@stone',4)
    s+=P('110 135L156 157L195 136L179 169L154 183L123 164Z','@gold',4)+gem(155,169,1.22,'@berry')
    s+=P('184 110L217 99L247 126L243 169L194 147Z','@stone')
    rear_x=joint(233-flare*39,[221,195,190,221],[246,206,199,222],[184,232,214,215])
    rear_y=joint(153+dy,[149,155,157,152],[73,168,181,155],[169,143,157,152])
    s+=at(rear_x,rear_y,flip(bracer()),1,-12-28*coil)
    # Horned stone-lion face, one ear and a single chipped brow.
    face=P('83 57L72 23Q103 27 113 40L142 11L172 26L181 16L204 45L227 35L220 66L237 83L225 93L235 113L211 116L195 141L166 152L144 145L126 155L115 139L90 144L95 125L67 111L79 96L54 81Z','@slate',6)
    face+=P('93 59L114 40L165 29L196 47L213 78L213 105L192 131L137 131L104 116L90 91Z','@stone',4)
    face+=P('120 62Q70 71 40 16Q33 77 92 87L118 82Z M191 53Q215 47 223 9Q247 51 212 80L193 79Z','@gold',5)
    face+=p('49 40Q78 78 110 68L94 79Q62 73 49 40 M225 29Q222 53 207 60L215 70Q230 49 225 29','bf4b26')
    face+=L('69 51L61 60 M89 61L82 77 M220 46L232 51','833b2c',3)
    face+=P('96 84L128 68L156 88L171 79L189 66L214 69L219 96L194 117L154 122L117 113Z',ink)
    if blink:face+=L('111 87L147 95 M189 91L207 81',gold,5)
    else:
        face+=p('110 84L153 94Q121 115 110 84 M186 92L209 76Q209 102 186 92Z','@lava')
        face+=e(136,94,3,7,ink)+e(199,87,2.6,6,ink)+e(140,93,2,2,white)+e(201,85,1.6,1.6,white)
    face+=P('80 86L95 60L129 57L154 69L164 88L133 76L109 76L102 84Z M172 79L184 59L202 52L218 57L212 69L196 64Z','@stone',4)
    face+=p('94 69L110 61L133 63L109 68L100 75Z M195 57L202 56L211 59L202 60Z','fff5be')
    face+=P('138 43L159 23L180 39L176 58L168 73L152 61Z','@gold',3)+gem(161,45,.81,'@berry')
    face+=P('132 113Q158 96 174 108Q201 92 212 110L201 135L171 142L141 134Z','@stone',4)
    face+=P('142 119Q174 126 203 114L186 138L159 139Z','@berry' if cast else ink,3)
    face+=P('148 120L159 121L156 134Z M188 119L197 116L194 130Z',ivory,2.2)
    face+=P('152 103L171 95L188 100L188 109L173 118L152 112Z','@slate',3)
    face+=p('158 106L168 108L167 113Z M185 104L176 108L179 111Z','ec9037')
    face+=P('114 97Q79 89 87 113Q93 122 102 117Q100 131 130 132L122 142Q159 148 165 116L153 122Q136 124 134 111Z','@lava',4)
    face+=L('93 108Q104 101 113 112L125 122L138 125','fff394',4)
    face+=p('157 138L174 142L187 135L181 153L168 161Z','ff8431')
    s+=at(dx,dy,turn(face,158,111,angle*.55))
    # Fist draws back before the heavy strike, with shoulder rotating separately.
    x=67-13*coil+186*flare+29*int(frame_ix==7)+11*stride
    y=168+14*coil-7*flare+8*stride
    x=joint(x,[55,251,176,84],[48,201,166,84],[97,259,266,98])
    y=joint(y,[163,145,159,167],[61,178,178,154],[177,118,66,145])
    if hit and hit.step==2 and hit.phase in (1,2):
        s+=P(f'70 132L178 147L{x-10} {y-18}L{x+4} {y+18}L185 186L73 163Z','@slate')
    else:
        s+=P(f'92 114L117 139L{x+16} {y+18}L{x-13} {y-14}L46 128Z','@slate')
    s+=at(76,126,P('-43 -10L-22 -30L10 -33L37 -10L23 22L-37 21Z','@stone')+p('-35 -8L-22 -25L6 -28L-17 -20L-29 -4Z','c9d1c0')+P('-41 -2L-20 9L28 5L30 18L-26 22L-44 12Z','@gold',3.5),1,angle)
    return s+at(x,y,bracer(),1.22,-12-32*coil+31*flare)
def koi():
    # Porcelain kettle: the tail pours into the lid and the spout fires.
    a=joint(9*stride+5*breath-28*coil+24*flare,[-9,17,26,8],[35,-43,-31,-7],[-27,38,29,7])
    s=turn(P('96 145Q28 135 23 188Q3 166 27 136L12 139Q10 111 34 106Q4 90 12 50Q38 74 65 74Q106 73 89 137Z','@pond')
         +p('19 64Q28 86 57 91L28 89L43 103L30 101L55 117L17 129Q20 114 44 112Q22 98 19 64',ivory)
         +p('54 83Q103 88 78 141L64 119Q86 129 69 108Q83 100 54 83','@berry')
         +L('30 165Q43 128 81 138M33 121L60 118 M41 84L68 99','fff3af',3.5),92,132,a)
    s+=P('207 105Q217 57 264 78L276 67L290 83L270 105Q255 98 243 126Z','@china',5)
    s+=P('265 75L280 63L295 82L285 94Z','@gold',4)+L('244 84L255 103','2463ab',5)
    s+=P('65 118Q52 60 105 49Q142 41 158 69L144 84Q99 43 86 115Z','@gold',5)
    s+=P('76 120Q72 64 129 56Q157 50 169 59Q214 49 233 103L191 146Z','@china',5)
    s+=L('86 91Q101 90 103 77Q113 87 126 76T158 76T188 69','1b619e',4)
    s+=L('94 98Q123 85 151 90Q186 94 207 76','299aba',3.3)
    lid=P('97 51Q129 23 151 29Q183 24 199 48L203 56Q132 69 92 61Z','@pond',5)
    lid+=P('95 52Q153 55 200 45L203 55Q163 69 93 61Z','@gold',3)+E(146,28,13,12,'@berry',4)+e(142,24,5,3,white)
    s+=at(0,joint(-8*flare+3*breath,[0,-6,-3,0],[0,-8,-6,0],[0,-15,-19,-3]),turn(lid,103,55,joint(-6*coil,[0,-5,2,0],[5,-7,-2,0],[0,-19,-12,3])))
    s+=P('76 119Q105 87 177 95Q208 81 239 95Q259 111 256 140Q272 172 223 190Q143 218 105 169Q79 149 58 153L66 119Z','@pond',5.6)
    s+=p('96 151Q147 182 176 161Q216 139 253 145Q260 180 212 190Q138 210 96 151','@light')
    s+=P('165 124Q174 85 213 89L229 77L225 91L243 87L238 100L255 101L245 117Q211 106 195 132Z','@berry',4)
    s+=p('184 110Q192 92 219 94L205 102Z',gold)
    s+=iris(207,140,1.09,'20b7c8',False,-7)+iris(245,133,.59,'20b7c8',True,6)
    s+=P('219 158Q230 146 238 151Q250 147 249 159Q245 171 232 170Q221 171 219 158Z','@berry',3.6)
    s+=e(236,160,8,6 if cast else 2.4,ink)
    for j in range(3):
        s+=L(f'{111+j*17} {110+j*4}q-11 22 11 19',ivory,3)
    fin=P('145 140C98 126 90 170 70 180L96 179L87 197Q145 202 155 159Z','@berry',4.5)
    fin+=p('82 176L119 150L99 174L131 153L105 192L99 193L107 174Z',gold)
    s+=turn(fin,147,145,-a)
    s+=turn(P('140 187Q141 228 179 217L176 201L198 215L187 191Z','@pond',4),161,195,-a)
    for w,c in [(7,ink),(3.2,gold)]:
        s+=L('222 160C176 131 143 181 176 184Q186 183 182 173 M247 155Q287 132 278 169Q267 180 264 166',c,w)
    return at(dx*.53,dy+3*breath,turn(s,170,122,angle*.54))
def bell():
    # The shell is a temple bell. Feet and clapper swing in opposite phases.
    s=P('79 160Q23 132 13 158L38 164L23 178L72 189Z','@jade')
    s+=foot(112-12*stride,218-step_b,1.2,10*stride,'@jade')+foot(215+14*stride,222-step_a,1.1,3,'@jade')
    s+=P('44 153Q81 112 153 118Q202 125 224 172Q202 221 115 203Q43 201 44 153Z','@light')
    s+=L('70 183L100 192L136 180L166 191L199 180 M136 181L136 199','bb6f3a',4)
    for x,f in [(58,1),(164,-1)]:
        s+=at(x+stride*13*f,193-7*stride*f,foot(0,33,1.36,-15*stride*f,'@jade')+P('-23 -6Q-3 -15 21 -3L20 11L-22 11Z','@gold',3.5))
    head=P('166 143Q180 93 220 95Q264 92 272 126L285 137L275 154Q282 184 238 185L204 182L191 194L168 181Z','@jade',5.2)
    head+=p('192 158Q223 147 242 155L275 142Q282 173 255 179Q214 185 192 158','@light')
    head+=P('171 140Q178 106 194 99L207 100L223 76L238 93L257 88L269 109L252 114L229 107L207 133Z','@bronze')
    head+=p('187 118L199 103L211 105L223 86L231 95L222 96L213 113Z',gold)
    head+=iris(229,137,.95,'ffa93e')+iris(266,132,.56,'ffb733',True)+L('238 168Q255 166 266 155',ink,3)
    head+=p('248 145L254 150L248 149 M266 144L269 145L264 147Z',ink)
    head+=p('200 143L212 140L214 146L202 151Z M190 155L197 152L202 158L197 163Z',gold)
    neck=joint(dx+14*flare-9*coil,[-25,20,10,0],[0,-43,-31,-12],[-36,21,16,1])
    nod=joint(angle,[-9,4,10,3],[7,11,5,0],[13,-16,-23,-5])
    s+=at(neck,dy,turn(head,183,163,nod))
    shell=E(111,43,32,29,'@bronze')+E(111,43,16,15,'184856',4)
    shell+=P('24 152Q42 137 42 93Q50 45 95 47L132 44Q180 47 187 89Q189 122 206 141L199 165Q95 202 19 166Z','@bronze',6)
    shell+=p('53 100Q57 61 100 54L135 51L99 60Q63 73 62 120Z','fff3a4')
    shell+=P('41 99Q106 122 185 86L192 119Q105 154 38 132Z','@jade',4)
    shell+=P('27 145Q94 170 199 134L207 149L198 166Q96 200 18 166Z','@gold',4)
    shell+=L('32 159Q94 184 195 151','954121',4)
    for x,y in [(53,121),(83,124),(113,122),(143,116),(173,108)]:
        shell+=at(x,y,L('-10 7V-8H8V5H-1V0',gold,3.5),1,-9)
    for x,y in [(74,83),(111,81),(148,74)]:shell+=E(x,y,7,7,'@gold',2.5)+e(x-2,y-2,2,2,white)
    shell+=P('90 47Q79 20 94 18L108 32L128 16Q144 28 125 48Z','@berry',3.7)
    shell+=at(106,44,cord(0,0,1.25),1,-20-13*breath+21*stride)
    shell+=at(105,169,E(0,12,13,14,'@gold',4)+L('-6 14L8 14 M0 14V23',ink,3),1,joint(24*stride+28*flare,[-19,34,19,4],[37,-62,-41,16],[-54,55,32,-9]))
    return s+at(0,dy*.57,turn(shell,110,154,joint(angle*.57,[-5,6,3,1],[-12,22,15,3],[9,-16,-22,-7])))


def crane():
    # A red-crowned courier. The beak holds a bamboo reed, and its wing is a fan.
    arc=joint(13*stride+7*breath+19*coil-19*flare,[9,-16,-23,-4],[-21,25,34,10],[24,-35,-43,-13])
    feathers=P('0 0Q-84 -5 -129 -54Q-108 -50 -89 -57L-115 -82Q-90 -77 -73 -82L-104 -112L-65 -103L-74 -139Q-14 -106 4 -39Z','@night',5.5)
    feathers+=p('-13 -20L-87 -49L-75 -56L-21 -37L-83 -74L-67 -79L-18 -52L-62 -98L-43 -94L-6 -63Z','@wind')
    feathers+=P('10 -12Q-7 -6 -29 -17Q-72 -28 -89 -48L-48 -44L-81 -66L-48 -63L-73 -89L-39 -79L-48 -107Q6 -80 10 -12Z','@snow',4)
    feathers+=p('1 -26Q-5 -62 -40 -81L-26 -57L-55 -71L-29 -45L-56 -51Q-46 -32 1 -26','9ce5d9')
    feathers+=P('-5 -27Q-8 -50 -31 -60Q-20 -38 -37 -42L-50 -43Q-36 -19 -5 -27Z','@jade',3)
    feathers+=L('-8 -32L-32 -37',gold,2.7)
    s=at(162,142,flip(feathers),.85,-arc-2)
    s+=turn(P('140 142Q63 145 15 191Q56 179 73 186L30 218L121 197L87 222L176 177Z','@night',5)+p('58 193L122 160L99 185L125 177L92 200Z','@wind'),129,169,arc*.43)
    s+=turn(L('135 161L105 197L62 205M170 160L144 207L101 211',ink,8)+L('135 161L105 197L62 205M170 160L144 207L101 211',gold,3),149,158,-stride*12)
    s+=P('65 158Q91 129 145 126C195 118 125 69 180 45L207 65Q222 89 202 122Q228 159 176 189Q125 210 65 158Z','@snow',5.7)
    s+=p('151 120Q184 112 165 83L208 73Q207 112 191 117Q192 155 131 160L121 134Z','@night')
    s+=p('128 188Q197 168 202 132Q216 181 160 190Z','8dd9d5')
    s+=P('148 103Q170 126 207 96L215 112Q175 148 146 119Z','@berry',4)+cord(196,124,.82,38+arc)
    face=P('152 65Q133 79 113 60Q129 62 140 43Q151 17 184 17Q222 11 237 50L243 59L231 74Q210 102 174 92L138 81Z','@snow',5)
    face+=p('119 63Q151 68 166 52L182 64L148 77L178 88L148 84L126 74L142 71Z','269fa1')
    face+=P('136 51Q142 25 167 24Q170 18 160 8Q195 8 207 24L223 44Q203 37 185 46L153 43Z','@berry',4.5)
    face+=p('148 38Q168 34 176 16L192 27Q172 26 167 39Z',gold)
    face+=p('154 57Q177 59 199 46Q223 41 231 57Q228 75 211 76L193 71L179 74L181 66Z','1b2840')
    face+=P('220 60L237 49L285 70L237 77L219 71Z','@gold',4)+L('220 65L277 70',ink,2.5)
    face+=iris(205,61,.96,'ec5824')+p('177 83L190 73L183 84L192 81L190 87Z','ea6645')
    face+=L('255 70Q249 99 214 119',ink,4)+at(249,91,leaf(0,0,.48,-134,'@grass'),.99,arc*.35)
    s+=at(dx*.6,dy*.6,turn(face,187,83,joint(angle*.5,[-14,15,19,3],[7,-12,-8,-1],[-8,4,9,2])))
    s+=at(133,149,feathers,1,arc-6)
    s+=gem(124,124,.78,'@berry')
    return s

def frost():
    # Lunar mortar and pestle. The ears are shaped like twin ice chisels.
    s=E(71,162,39,34,'@snow',5.2)
    s+=p('44 145Q38 174 76 174Q55 166 57 152L78 156L65 139Q91 132 99 169Q65 209 40 175Z','a9e2ff')
    s+=P('86 122Q40 194 99 205Q146 224 190 190L175 120Z','@snow',5.5)
    s+=foot(103-21*stride,226-step_a,1.09,8*stride,'@snow')+foot(181+21*stride,225-step_b,1,-8*stride,'@snow')
    s+=P('88 136Q90 178 123 200L162 169L193 175L187 138Z','@purple',4)
    s+=P('83 143Q65 169 32 175L61 182L49 203Q107 194 113 145Z','@purple',4)
    s+=p('58 180Q80 174 91 157L80 183L67 194L72 183Z','98ecff')
    s+=gem(123,169,.86,'@ice')
    ear=P('-18 2L-29 -47L-20 -40Q-29 -76 1 -95Q24 -67 15 -39L24 -53L16 -8L6 4Z','@ice',4.8)
    ear+=p('-10 -3Q-22 -44 0 -80Q12 -53 4 -33L12 -35L6 -11Z','@purple')
    ear+=p('-10 -27L-6 -49L0 -39L7 -55L4 -13Z','efa4d8')
    ear+=p('-13 -48L-13 -63L0 -89L-3 -66Z',white)
    face=at(120,96,ear,1,-48-9*breath-10*stride+coil*19)+at(164,98,ear,1,14+6*breath+8*stride-coil*12)
    face+=P('82 102Q86 74 119 66Q135 63 145 62Q170 54 184 61Q217 67 217 100L226 108L220 112Q232 130 211 143Q196 159 148 157Q104 164 75 143L84 139L63 127L74 120L71 111Z','@snow',5.2)
    face+=p('83 107Q91 80 114 79L147 92L116 86L118 99L102 95L109 114L82 121L88 127L77 126Z M188 78L209 83L216 105Z','8cd9f7')
    face+=p('82 139Q96 141 108 151L142 154L131 145L171 151L203 140Q179 164 131 155L107 155Z','b7b6f5')
    face+=P('107 72L111 60L141 67L154 57L164 68L197 61L188 79L153 91Z','@purple',3.5)
    face+=P('145 46Q130 67 154 71Q169 72 174 56Q183 79 158 86Q117 84 131 55Z','@gold',3.3)
    face+=gem(155,79,.67,'@ice')
    face+=iris(131,117,1.04,'9f79e9')+iris(193,110,.84,'9f79e9',True)+grin(166,130,.84)
    face+=e(109,132,10,4,'fe96ac')+e(208,124,7,3,'fe96ac')
    face+=p('97 109L100 117L109 121L100 123L98 131L94 123L86 120L95 117Z',white)
    s+=at(dx*.58,dy*.6,turn(face,149,117,angle*.49))
    cup=P('158 168Q214 209 267 138Q266 192 228 204Q193 217 158 168Z','@ice',5)
    cup+=p('181 184L201 191L194 190L213 202L227 185L226 200L247 172L229 180Z','498dda')
    cup+=L('190 183Q223 197 254 160',white,3)
    cup+=gem(217,193,.59,'@purple')
    s+=turn(cup,218,177,joint(6*stride,[-8,14,8,2],[17,-7,-4,0],[26,-20,-36,-9]))
    mallet=r(-10,-72,20,96,'@gold',ink,4,rad=9)+P('-15 -75L0 -103L18 -75L13 -47L-12 -48Z','@ice',4)
    mallet+=p('0 -97L10 -74L-5 -61L-11 -73Z',white)+P('-16 -53H17V-41H-16Z','@purple',3)
    mx=joint(179+29*flare,[196,189,192,184],[166,208,200,181],[175,211,209,185])
    my=joint(175-16*coil,[142,171,179,174],[174,155,153,171],[183,150,121,159])
    swing=joint(47-17*coil+26*flare+5*stride,[14,94,103,58],[49,71,45,46],[104,62,19,37])
    s+=at(mx,my,mallet+paw(0,0,.99,0,'@snow'),.92,swing)
    s+=paw(144+flare*15,182-6*coil,1,18,'@snow')
    return s


# Portrait framing is independent of the feet-anchored animation.
# Centre x/y, diameter, warm/cool backplate, signature emission in the release pose.
# Shapes are anchored at the feet. Swing the appendages independently of
# the body's recoil so anticipation remains legible at battle scale.
def trot(xs,fill):
    s=''
    for i,x in enumerate(xs):
        d=(-1 if i%2 else 1)*stride
        y=224-max(0,d*14)
        s+=P(f'{x-13} 167 L{x+12} 166 L{x+d*13+12} {y-10} h-24Z',fill,4)
        s+=foot(x+d*13,y,.88,d*13,'@slate')
    return s

def emberhog():
    s=''
    for i in range(6):
        quill=P('0 0 Q-40 -34 -24 -76 L-16 -61 L0 -117 Q13 -82 30 -71 L22 -68 Q39 -28 0 0Z','@clay')
        quill+=p('-17 -65L0 -111L20 -74L4 -83L-2 -54L-7 -75Z','@lava')+L('-9 -47L0 -32L13 -49','ffce59',4)
        s+=at(121,143,quill,joint(1.05+.14*flare-.13*coil,[.88,1.07,1,.99],[.77,1.19,1.15,1.03],[.78,.95,.98,1]),
              -104+i*25+joint(-14*coil+flare*(i*6-14)+breath*3,[8,-8,-5,0],[-23,25,18,4],[-11,9,7,1]))
    if hit and hit.step==1:
        s=turn(s,126,145,[-14,13,11,2][hit.phase])
    s+=E(131,151,93,61,'@bark')+P('58 165Q86 143 111 164Q142 128 146 89Q214 55 240 127L275 148Q243 204 147 207Q81 213 58 165Z','@light')
    s+=E(155,108,23,24,'@clay')+E(155,108,12,13,'@rose',3)
    s+=P('145 152Q156 118 190 118L176 108Q222 100 234 149L211 170Z','@fur',3)
    s+=iris(198,138,1.15)+iris(238,131,.77,reverse=True)
    s+=E(268,146,14,11,'@slate',4)+e(272,141,5,3,white)+L('224 162Q241 179 254 158')
    s+=e(173,156,13,6,'ff9d79')+paw(146+flare*26,179,.97,-26,'@clay')
    if hit and hit.step==2 and hit.phase in (1,2):
        return zoom(s,145,141,.89,.96)
    return trot([88,178],'@bark')+at(dx,dy,s)

def tilehorn():
    s=P('76 152Q3 148 29 106Q36 132 85 119Z','@clay')+E(123,144,89,61,'@stone')
    for j in range(3):
        s+=at(57+j*34,96-j*7,P('-29 14Q-6 -32 34 -9L48 33L5 28Z','@deep')+L('-17 10Q6 -10 26 -4',ivory,4))
    head=P('163 100L132 53Q173 42 187 82Q228 69 244 114L276 145Q287 195 217 195L167 189Q116 143 163 100Z','@stone')
    head+=P('159 108L204 117L183 80Q155 78 159 108Z','@china',3)+iris(202,128,1.13)
    head+=E(244,165,43,27,'@light')+e(262,158,6,8,ink)+L('211 171Q227 182 243 174',ink,4)
    head+=P('224 138Q262 95 281 37Q288 88 273 136Z','@gold')
    for j in range(3):
        head+=at(254+9*j,125-22*j,P('-29 5L-13 -17Q5 -1 28 -16L22 6Q1 16 -29 5Z','@jade',4)+L('-18 1Q2 9 21 -1',ivory),1-.21*j)
    s+=turn(head,162,146,joint(15*coil-17*flare+angle*.3,[-9,8,6,2],[2,16,13,3],[18,-16,-27,-7]))
    return trot([77,174,113,211],'@stone')+at(dx,dy,s)

def kite():
    s=L('149 129C89 190 66 180 10 146',ink,9)+L('149 129C89 190 66 180 10 146',gold,4)
    for i in range(3):
        s+=at(21+i*30,155+i*7,P('-4 0L-19 -25L8 -17L6 0L21 21L-6 19Z','@berry',3),.88,angle+19*i)
    wing=P('0 0L-125 -100L-94 -27L-47 41Z','@wind')+P('-125 -100L-31 -61L0 0Z','@gold')
    wing+=P('-95 -72L-49 -48L-36 -13L-74 -32Z','@berry',3)+L('-45 19L-91 -46L-19 -1',ivory,5)
    tilt=22*stride-16*coil+28*flare+breath*7
    far=joint(-tilt,[-15,29,19,4],[19,-26,-21,-3],[-18,48,54,14])
    near=joint(tilt,[-20,24,17,6],[15,-38,-27,-9],[22,-41,-55,-16])
    s+=at(182,123,flip(wing),.82,far)+at(145,120,wing,1,near)
    s+=P('70 145L153 73Q180 46 221 87L263 139L204 155L161 186Z','@jade')
    s+=P('94 149Q156 153 185 116Q200 135 256 138Q194 211 94 149Z','@light',3)
    s+=iris(158,125,1.06,'27ceff')+iris(216,119,.92,reverse=True)+grin(193,144,.9)
    s+=gem(186,93,1.05,'@berry')+cord(134,171,.8,22+angle)
    return at(dx,dy+6,s)

def mantis():
    s=P('146 183Q45 195 13 109Q82 99 146 149Z','@bronze')+P('146 181L29 82Q117 78 146 146Z','@grass')
    s+=L('57 102L125 151',ivory,4)+P('114 188Q110 151 142 107L180 112L158 190Z','@jade')
    blade=P('0 0Q15 -65 79 -94Q61 -58 60 -33L49 -39L47 -17L34 -24L24 0Z','@gold')
    blade+=p('6 -12Q23 -59 70 -86Q41 -50 29 -18Z',ivory)+E(10,-3,12,12,'@jade',3)
    if hit:
        s+=P('149 126L176 165L221 156L222 143L190 145L178 109Z','@jade',4)
    s+=at(218,149,blade,.69,joint(angle-27*coil+35*flare,[28,2,10,3],[-12,57,70,20],[57,6,-12,5]))
    head=L('133 56Q126 2 83 1M173 46Q186 -3 222 3',ink,6)+E(82,1,7,7,'@gold',3)+E(222,3,7,7,'@gold',3)
    head+=P('87 42Q164 21 228 49Q225 112 170 126Q108 109 87 42Z','@grass')
    head+=P('121 86L162 99L211 77Q207 113 171 125Q145 121 121 86Z','@light',3)+gem(160,61,.9,'@jade')
    for i,x in enumerate([114,213]):
        head+=E(x,69,24-i*4,30,'@gold')+iris(x+5,70,1.16-i*.15,'5aea8b',i==1)
    s+=turn(head+grin(173,106,.74),150,112,angle*.52)
    s+=P('130 128L101 154L179 188L199 169L127 159L151 140Z','@grass')
    s+=at(173+flare*13,181,blade,.99,joint(-18*coil+42*flare+4*breath,[-8,55,59,17],[62,6,-5,6],[70,24,6,3]))
    return trot([99,159],'@jade')+at(dx,dy,s)

def lotus():
    s=E(132,155,84,58,'@jade')+E(88,171,42,35,'@grass')
    s+=P('85 112Q79 56 185 58Q254 64 267 113Q289 164 185 170Q75 170 85 112Z','@grass')
    throat=joint(10*coil-13*flare,[7,-8,-4,0],[2,-12,-6,-2],[19,-17,-10,-1])
    s+=E(189,154,54+throat,51+(throat*.6 if hit else 6*coil-10*flare),'@light')
    s+=L('170 171Q196 178 220 166M175 182Q192 189 209 180','e8a752',3)
    for i,x in enumerate([137,232]):
        s+=E(x,83,35-i*5,37-i*3,'@jade')+E(x+3,85,27-i*5,29-i*3,'@light',3)+iris(x+9,86,1.24-i*.16,'08b9b1',i==1)
    s+=e(128,124,17,7,'ff897d')+e(244,120,12,6,'ff897d')+grin(203,131,1.26)
    reach=joint(0,[-6,13,5,1],[11,-10,-5,0],[-4,24,17,5])
    s+=paw(136-reach,178,1,15,'@jade')+paw(239+reach,173-reach,.85,-14,'@jade')
    bowl=L('78 168Q55 137 65 86',ink,11)+L('78 168Q55 137 65 86','66b83c',5)
    bowl+=P('6 57Q63 30 125 55Q105 106 62 102Q23 98 6 57Z','@leaf')+E(65,56,59,15,'@wind',4)
    for i in [-1,1,0]:
        bowl+=at(64,54,P('0 0Q-26 -12 0 -49Q28 -10 0 0Z','@rose',3),.93,i*(52+flare*21))
    bowl+=E(66,55,15,7,'@gold',3)+e(49,64,8,4,white)
    return foot(85-step_a,224,1.3,0,'@jade')+foot(212+step_b,224,1.2,0,'@jade')+at(dx,dy,s+turn(bowl,76,158,joint(angle*.65,[-5,11,9,2],[14,-9,-12,2],[-7,16,10,3])))


def reed():
    s=leaf(71,147,.63,-54+angle)+E(114,151,69,41,'@fur')+P('112 181Q154 146 142 93L195 93L177 176Q145 195 112 181Z','@light')
    for x in [73,96,119]:
        s+=e(x,137+(x%5)*3,7,6,ivory)
    head=''
    for x in [142,200]:
        for j in range(3):
            h=[59,84,47][j]
            pipe=r(-7,-h,14,h,'@grass',ink,3)+E(0,-h,8,4,'@bark',3)+L('-7 -23H7',ink,4)
            head+=at(x,71,pipe,1,(j-1)*19-12)
    head+=P('157 82Q85 31 86 62Q92 99 157 99M216 77Q242 45 271 52Q260 89 219 93Z','@fur')
    head+=L('103 64L141 85M257 60L226 82',ivory,6)
    head+=P('135 93Q127 46 191 51Q238 56 242 104L265 120Q258 151 184 145Q139 142 135 93Z','@fur')
    head+=P('154 120Q188 126 213 101L259 118Q274 144 225 148Q175 155 154 120Z','@light',3)
    head+=E(254,117,13,9,ink,2)+iris(184,98,1.1,'12cf83')+iris(229,91,.75,reverse=True)+L('219 130Q232 138 246 129')
    head+=gem(202,69,.64,'@jade')+leaf(140,77,.5,-57-angle)
    s+=turn(head,168,131,joint(angle*.25+18*coil-11*flare,[-8,14,18,3],[16,-10,-13,-3],[24,-8,-12,-3]))+cord(164,150,.95,angle)
    return trot([74,151,101,177],'@bark')+at(dx,dy,s)

def sail():
    sailfin=P('0 0L-60 -94L-20 -79L0 -127L31 -84L59 -98L49 10Z','@ice')
    sailfin+=p('-44 -76L-20 -65L0 -117L22 -76L-3 -50Z',white)+L('-20 -79L-2 -20L29 -84M1 -90L-3 -51','458adc',4)
    s=at(113,139,sailfin,1,joint(-13-29*coil+15*flare+angle*.3,[-23,7,4,-9],[3,-46,-53,-23],[-53,16,11,-9]))
    tail=P('0 0Q-69 -7 -64 -62L-35 -35Q-38 -95 -13 -84L12 -14Z','@deep')
    s+=at(76,172,tail,.95,-10+stride*15+angle)
    s+=P('55 143Q114 176 161 99Q229 41 261 121Q285 211 166 216Q47 217 55 143Z','@china')
    s+=E(210,128,68,61,'@snow')+P('148 109Q164 55 228 68L256 83L217 87L190 107Z','@pond',3)
    s+=iris(191,120,1.13,'4574ef')+iris(253,111,.83,reverse=True)
    s+=E(233,143,32,21,'@light',3)+grin(237,144,1.3)
    s+=L('201 140L159 132M205 149L165 157M264 135L290 123M264 144L295 150',ink,3)
    for j in range(3):
        s+=e(82+j*19,175-j*8,6,5,'5181c8')
    fin=P('0 0Q39 5 61 48Q-17 48 0 0Z','@pond')+L('11 23L30 41M24 23L42 42',ivory)
    s+=at(145,173,flip(fin),1,-stride*16+flare*23)+at(232,177,fin,.93,joint(-37*flare+stride*12,[-64,5,3,-5],[9,-31,-37,-19],[7,-56,-71,-23]))
    return at(dx,dy,s)

def fanbird():
    s=''
    for i in range(-3,4):
        plume=P('0 0C-5 -54 -49 -103 0 -128C46 -105 13 -66 0 0Z','@berry',4)
        plume+=P('0 -57Q-31 -86 0 -114Q30 -79 0 -57Z','@gold',3)+gem(0,-85,.86,'@jade')
        s+=at(147,139,plume,1.08,-55+i*joint(20+5*flare-9*coil,[9,17,15,19],[15,22,21,20],[6,28,29,22])+joint(breath*3,[8,-10,-5,0],[-23,15,10,1],[9,-2,2,0]))
    s+=foot(169,208,.8,11,'@gold')+foot(222,204,.76,-3,'@gold')
    s+=E(187,146,65,53,'@clay')+E(204,159,42,37,'@light',3)
    s+=P('139 94Q134 47 181 51L161 26Q189 21 201 44Q207 17 237 18L225 49Q272 72 251 124Q185 170 139 94Z','@lava')
    s+=P('154 83L183 93L206 78L227 94L257 77Q259 147 192 136Q143 130 154 83Z','@light',3)
    s+=iris(182,94,1.06)+iris(237,88,.87,reverse=True)+P('204 105L220 92L269 109L222 119Z','@gold',4)
    s+=e(175,117,13,6,'ff8c82')+gem(211,62,.71,'@berry')
    wing=P('0 0Q-54 0 -89 32L-67 31L-80 48L-45 43L-53 57Q0 53 0 0Z','@clay')+L('-18 22L-57 34M-25 13L-68 23',gold,5)
    s+=at(166,131,wing,1.03,joint(stride*32+31*coil-33*flare+breath*8,[19,-24,-33,-5],[-27,42,52,16],[55,-41,-50,-12]))
    return at(dx,dy,s)

def thunderclaw():
    s=''
    for i in range(3):
        for sign in [-1,1]:
            leg=P('0 0L64 -8L82 48L52 20L0 32Z','@clay')+L('51 0L48 16',ink,4)
            s+=at(130+sign*(55-19*i),162+i*8,leg if sign==1 else flip(leg),1,(i-1)*sign*6+stride*9)
    s+=P('62 111L33 89L78 93Q123 60 179 97L210 89L191 113Q219 201 142 204Q49 211 62 111Z','@berry')
    s+=P('70 148Q151 162 188 143Q179 226 95 198Z','@light',3)+L('92 168Q132 178 171 164M106 185H154','cb7236',4)
    for i,x in enumerate([101,164]):
        s+=E(x,99,26,31,'@clay')+iris(x+3,98,1.21,'ffb532',i==1)
    s+=grin(138,135,1.15)+gem(132,71,.9,'@violet')
    s+=at(62,156,P('0 0Q-63 13 -65 -47L-37 -27L-41 -71Q24 -57 0 0Z','@lava'),1,joint(angle+18*flare,[-11,22,12,1],[41,-27,-18,-6],[-11,44,27,7]))
    drum=P('181 158L214 107L246 121L223 175Z','@clay')
    drum+=P('209 89Q191 38 239 4L245 39L274 14Q304 68 261 92Z','@lava')
    drum+=E(242,101,55,56,'@bronze')+E(242,101,42,43,'@night',4)
    for j in range(10):
        drum+=at(242,101,e(0,-49,4,4,white),1,36*j)
    drum+=P('251 68L212 105H236L228 134L270 91H246Z','@gold',3)
    rotation=joint(-24*coil+17*flare+angle*.36,[-16,16,9,2],[-21,66,57,15],[47,-18,-39,-9])
    drum=turn(drum,198,153,rotation)
    if hit:
        drum=at(joint(0,[0,-13,-8,0],[0,-57,-50,-9],[-32,0,0,0]),0,drum)
    return at(dx-10*flare,dy,s+drum)

def sand():
    s=P('148 167Q31 209 43 105Q-17 155 59 206Q145 244 227 191Z','@bronze')
    s+=E(49,105,17,22,'@gold')+gem(49,106,.8,'@berry')
    s=turn(s,137,188,joint(0,[8,-11,-14,-4],[-14,24,30,8],[27,-17,-23,-6]))
    s+=E(139,200,94,24,'@fur')+L('78 200Q115 185 203 206','9d4634',5)
    hood=P('137 189Q89 157 126 129Q69 69 147 36Q248 4 266 83Q256 129 222 138Q260 167 241 193Z','@jade')
    hood+=P('139 98L228 91L202 143L229 191L140 190L166 144Z','@light',4)
    hood+=p('156 115H214L186 141L213 182H151L181 145Z','efa435')+L('150 186L185 164L215 186',gold,4)
    hood+=P('141 54L126 15L161 29Q212 5 250 49L273 29L265 72Q302 114 210 116Q142 108 141 54Z','@fur')
    hood+=P('163 84Q229 92 252 77L277 84Q277 115 216 118Q173 115 163 84Z','@light',3)
    hood+=iris(198,72,1.12,'36cb9b')+iris(250,65,.85,reverse=True)+gem(222,42,.9,'@berry')
    hood+=L('209 99Q228 105 260 94',ink,3)+L('247 99L282 114L298 109M282 114L289 126','cd2550',4)
    pitch=joint(angle*.6,[-12,6,4,2],[10,-11,-7,-3],[-19,8,5,2])
    if hit:
        hood=zoom(hood,182,190,1,joint(1,[.93,.97,.98,1],[.99,.88,.92,.98],[.7,1.05,1.06,1.01]))
    return at(dx+4*flare,dy,turn(hood,182,190,pitch))+s


# Third journal page. The same articulated parts are used for the portrait,
# the spell wind-up and release, and all three basic attacks.
def maple():
    tail=P('146 172C32 253 5 142 60 139Q35 164 73 174Q103 176 116 140Z','@fur')
    tail+=L('66 186Q93 202 126 174','fff3ab',9)
    wing=P('152 123L76 155L83 128L17 97L54 88L26 37L93 65L101 22L138 71Z','@berry')
    wing+=p('149 120L63 111L90 94L61 64L108 85L107 54Z','ff9353')
    wing+=L('151 124L53 58M111 94L100 54M103 89L54 99',gold,4)
    lift=joint(stride*18+coil*21-22*flare,[14,-18,-9,0],[-10,20,26,6],[22,-26,-18,2])
    s=turn(tail,132,153,-lift*.6)+flip(zoom(wing,148,117,.88,.9),150)
    s+=E(157,137,65,49,'@light')+turn(wing,152,123,lift)
    s+=paw(118,172,.85)+paw(192,175,.83)
    s+=E(149,69,25,26,'@fur')+E(149,69,14,16,'@rose',3)+E(226,60,20,21,'@fur')
    s+=P('126 111Q125 57 192 53Q243 50 256 98L268 112Q255 148 196 149Q148 149 120 124L138 120Z','@fur')
    s+=P('137 113Q158 77 194 101Q223 69 251 100L259 112Q238 146 194 143Q149 140 137 113','@light',0)
    s+=iris(180,105,1.15,'38bb77')+iris(234,99,.93,reverse=True)+grin(213,119)
    s+=leaf(190,69,.53,-41)+paw(218+flare*40,150+lift*.47,1,-22,'@fur')
    return at(dx,dy,turn(s,150,124,angle*.35))

def tapir():
    smoke=P('115 149Q31 121 51 91Q16 95 27 64Q38 42 60 58C38 4 119 12 99 50Q147 47 119 88Z','@light')
    smoke+=L('62 65Q96 43 96 74Q93 92 75 80','e89558',5)
    s=turn(smoke,110,145,breath*7-angle)+E(128,150,94,58,'@berry')
    s+=P('41 143Q85 115 75 102Q123 74 160 99L171 187Q112 231 63 179Q109 180 99 154Z','@light')
    s+=E(195,114,65,63,'@clay')+E(145,70,29,32,'@slate')+E(145,70,16,19,'@rose',3)
    s+=P('182 75L197 41L208 65L228 52L220 88L203 102Z','@lava',3)
    s+=P('153 134Q170 91 203 112Q224 87 252 112Q261 166 211 173Q169 165 153 134','@light',0)
    s+=iris(185,120,1.03)+iris(235,111,.72,reverse=True)
    nose=P('210 129C222 101 253 163 265 115L287 122Q271 202 213 153','@berry',4)
    nose+=E(276,119,15,9,'@lava',4)+e(277,119,7,4,ink)+L('229 141L225 153M243 145L241 158',gold,4)
    s+=turn(nose,214,136,joint(22*coil-20*flare,[24,-4,-10,0],[-34,24,27,3],[35,-38,-43,-5]))
    s+=cord(155,165,.78,28)
    return trot([78,181],'@clay')+at(dx,dy,s)

def badger():
    s=turn(P('98 175Q22 198 20 109L49 118L55 87Q93 117 98 175Z','@slate')+L('49 135L69 155',ivory,11),90,161,angle)
    s+=E(136,161,89,49,'@slate')
    coin=E(104,100,67,67,'@bronze')+E(104,100,54,54,'@gold',4)
    coin+=P('84 80H124V120H84Z','@slate',4)+L('61 90V110M94 57H114M94 142H114','be5624',6)+stroke_glow(76,69)
    s+=turn(coin,104,100,angle*1.4)
    s+=E(159,76,26,24,'@slate')+E(160,75,14,13,'@light',3)
    s+=P('132 127Q135 59 205 62Q245 63 257 116L279 133Q267 171 214 169Q159 182 132 127Z','@light')
    s+=p('140 137Q149 87 177 77L213 132L167 158Z M231 77L231 134L261 124Z','39344d')
    s+=iris(181,117,1,'ffb214')+iris(239,113,.73,reverse=True)+E(267,133,14,10,ink,3)+L('224 148Q240 157 252 144')
    claw=E(194,177,40,24,'@bark')
    for j in range(3):
        claw+=at(213,162+j*14,P('0 0Q30 -12 54 3L5 14Z','@gold',3),1,j*8-10)
    reach=joint(20*flare,[-7,17,14,0],[0,7,10,-3],[-12,23,14,0])
    s+=at(reach,0,turn(claw,164,168,joint(-angle,[12,-12,-4,0],[-42,14,22,2],[17,-44,-52,-8])))
    return trot([90,186],'@slate')+at(dx,dy,s)

def swift():
    tail=P('134 146Q63 141 12 212L93 175L65 225L153 167Z','@night')+L('129 160L58 181','79ffde',5)
    wing=P('146 143Q72 130 31 21Q85 55 130 45Q166 59 171 119Z','@deep')
    wing+=P('49 46Q91 82 130 69L118 80L144 97L112 99L144 128Q78 104 49 46Z','@wind',3)
    wing+=L('75 76Q104 94 115 90',white,4)
    a=joint(stride*24+coil*23-26*flare,[17,-13,-19,0],[-22,20,27,4],[23,-28,-25,-3])
    s=turn(tail,134,146,-angle)+turn(flip(wing,150),155,130,-a*.6)
    s+=P('86 165Q112 123 153 98Q184 28 244 81Q294 140 191 167Q154 184 86 165Z','@night')
    s+=P('104 161Q163 161 206 119L245 126Q209 187 104 161Z','@light',3)
    s+=turn(wing,146,135,a)+P('171 82L145 48Q174 54 194 71L187 49L220 72Z','@wind',4)
    s+=p('174 97Q188 75 228 94L246 119Q194 150 174 97Z','b8ffeb')
    s+=iris(209,107,1.11,'2ec295')+P('236 109L292 100L247 125L228 119Z','@gold',4)
    s+=L('241 115L273 107',ink,2.5)+cord(194,150,.8,36)
    return at(dx,dy,turn(s,150,125,angle*.58))

def snail():
    s=P('37 201Q116 193 155 135L255 139Q240 178 284 205Q269 230 192 220L82 222Q45 219 37 201Z','@wind')
    s+=L('78 208Q106 199 129 210T181 209T232 207','fff6bd',5)
    shell=E(108,124,80,77,'@deep')+E(108,124,64,63,'@pond',4)
    shell+=L('148 158C92 222 14 115 88 83C153 54 173 152 110 149C77 147 84 111 110 119',ink,12)
    shell+=L('148 158C92 222 14 115 88 83C153 54 173 152 110 149C77 147 84 111 110 119',gold,5)
    shell+=E(105,53,63,18,'@slate')+E(105,49,50,10,'@pond',3)+e(96,46,26,3,white)
    s+=turn(shell,108,155,angle*.67)
    head=E(215,145,54,51,'@wind')+e(218,162,42,29,ivory)
    for i,x in enumerate([190,242]):
        stalk=P('-7 0L-9 -56H9L8 0','@jade',4)+E(0,-53,23,25,'@light',4)+iris(5,-53,1,'208ed5',i==1)
        head+=at(x,124,stalk,1,(-1 if i==0 else 1)*(11+coil*22-8*flare+stride*8))
    head+=E(247,150,15+11*flare,12,'@deep',4)+e(254,149,5+6*flare,6,ink)+e(197,148,10,6,'ff827a')
    return s+at(dx,dy,turn(head,217,184,joint(angle,[-11,5,10,0],[18,-10,-6,2],[22,-17,-20,0])))

def capbear():
    s=E(151,162,67,51,'@bark')+E(167,164,44,42,'@light',3)
    s+=E(165,111,70,50,'@fur')+E(183,131,43,24,'@light',3)+grin(189,130,1.13)
    s+=iris(147,118,1.05)+iris(212,115,.89,reverse=True)
    s+=paw(103,167,1.52,51,'@fur')
    cap=P('53 90Q39 73 82 59C109 -9 196 -9 231 39Q281 69 258 87Q139 134 53 90Z','@berry')
    cap+=E(155,84,104,16,'@light',4)
    for x,y,z in [(89,61,9),(130,33,18),(191,44,14),(225,58,7)]:
        cap+=e(x,y,z,z*.65,ivory)
    cap+=leaf(102,69,.62,-70)+E(101,89,25,24,'@bark')+E(101,89,14,12,'@rose',3)+E(229,84,20,18,'@bark')
    s+=turn(cap,155,92,angle*.54)
    arm=E(208,171,44,25,'@bark')+paw(243,169,1.64,-82,'@fur')+e(252,163,9,13,'ff876c')
    s+=turn(arm,181,171,joint(-35*flare+18*coil,[18,-9,1,0],[-63,10,22,2],[25,-58,-65,-9]))
    return trot([111,185],'@bark')+at(dx,dy,s)

def stoat():
    tail=P('102 172Q37 171 63 85L94 77L53 13L24 85L43 88Q-9 190 89 203Z','@snow')
    tail+=P('34 99L22 67L54 4L88 66L80 99L57 81Z','@ice',4)+L('54 19L56 78M32 68L56 78L76 66','2374ac',3)
    arc=joint(-12*coil+47*flare,[-8,16,23,4],[0,55,66,7],[-13,83,99,18])
    s=turn(tail,84,173,arc)
    s+=P('59 158Q105 124 137 146Q167 142 182 104L238 141Q216 210 101 200Q59 199 59 158Z','@snow')
    s+=P('89 163Q160 173 168 130L190 145Q160 187 89 163Z','@deep',3)
    s+=E(225,81,18,24,'@ice')+E(206,125,64,47,'@snow')+E(155,99,24,27,'@ice')+E(155,99,12,15,'@night',3)
    s+=P('162 117L185 113L173 97L223 136L190 147Z','@deep',3)
    s+=iris(201,123,.98,'42cbff')+iris(250,118,.75,reverse=True)+grin(235,143)+gem(221,97,.84)
    s+=paw(216+31*flare,182-22*flare,1.07,-33,'@ice')
    return trot([95,183],'@snow')+at(dx,dy,turn(s,151,166,angle*.62))

def moth():
    wing=P('135 135Q46 155 28 64C4 -15 121 25 146 100Z','@purple')
    wing+=P('125 127Q57 129 41 61Q106 33 125 127Z','@ice',3)+gem(81,89,1.57,'@silk')
    wing+=P('129 124Q19 121 54 187Q79 217 90 233L90 192Q136 183 129 124Z','@deep')
    wing+=E(90,160,22,18,'@ice',3)+stroke_glow(91,159)
    a=joint(stride*17+angle,[12,-13,-17,0],[-17,17,21,2],[19,-21,-20,-3])
    s=turn(flip(wing,150),165,120,-a)+turn(wing,135,120,a)
    s+=E(153,174,36,49,'@gold')+L('126 191Q154 201 181 191M128 208Q154 216 177 208','c85137',4)
    s+=E(159,141,53,29,'@snow')+paw(125,151,.79)+paw(194,147,.79)
    s+=E(172,102,55,44,'@night')+iris(155,105,1.14,'8ff5ff')+iris(206,99,.91,'8ff5ff',True)
    s+=L('174 119Q182 126 190 118',ivory,3)+gem(182,80,.91,'@ice')
    for i in [-1,1]:
        horn=L('0 0Q-5 -39 30 -47',ink,6)+gem(30,-47,.76,'@ice')
        s+=at(180+24*i,72,horn if i>0 else flip(horn),1,angle*i*1.6)
    return at(dx,dy,turn(s,150,126,angle*.32))

def eel():
    tail=P('128 180Q11 178 56 100L40 116L48 72L31 81L69 8L66 61L88 51L75 107L64 132Q69 155 128 147Z','@gold')
    s=turn(tail,87,151,joint(angle,[-17,12,16,2],[19,-14,-11,-4],[-15,27,32,6]))
    s+=P('53 154C111 117 183 193 143 102L210 110C272 259 72 223 53 154Z','@night')
    s+=L('93 186Q211 227 192 141','ac79ff',10)
    for i in range(4):
        s+=gem(92+i*24,163+i*3,.57,'@lava')
    fin=P('132 119L80 73L117 77L101 40L156 61L153 21L214 74Z','@violet')
    s+=turn(fin,158,93,-angle)+E(196,103,72,49,'@purple')
    s+=P('148 119Q233 132 264 109Q278 139 237 152Q172 166 148 119Z','@light',3)
    s+=iris(191,100,1.09,'ffbd24')+iris(243,95,.82,reverse=True)+L('207 136Q238 140 256 126')
    s+=P('160 98L146 127L141 112L117 134L135 90Z','@gold',3)
    wire=L('0 0Q37 6 42 -19L32 -30L56 -41',ink,9)+L('0 0Q37 6 42 -19L32 -30L56 -41',gold,4)+gem(56,-41,.72,'@lava')
    s+=turn(at(239,116,wire),239,116,joint(angle,[8,21,25,2],[10,-19,-23,-2],[-18,31,36,6]))
    return at(dx-14,dy,turn(s,150,139,angle*.42))

def mammoth():
    s=E(111,145,80,59,'@stone')+E(187,113,69,72,'@stone')
    s+=P('161 93Q130 12 53 56Q14 91 88 175Q156 191 161 93Z','@bronze')
    s+=P('139 92Q111 43 64 76Q60 132 109 149Z','@clay',4)+L('92 85L101 113L116 91',gold,4)
    s+=P('153 72L168 25L214 27L241 76L210 65L191 92L175 63Z','@bark',4)+gem(191,52,1.25,'@lava')
    s+=iris(177,112,1.01)+iris(226,106,.87,reverse=True)+e(164,134,11,6,'f68a7b')
    trunk=P('205 120Q227 106 241 128Q253 163 269 137L291 151Q270 213 226 179Q212 168 205 120Z','@stone')
    trunk+=L('221 148L243 140M229 166L249 154','2f2843',4)+P('259 138L271 119L299 136L289 158Z','@bronze',4)
    s+=turn(trunk,218,133,joint(18*coil-34*flare,[15,-17,-23,-2],[-51,20,28,5],[27,-60,-66,-6]))
    s+=P('163 153Q185 171 219 145Q202 200 160 171Z','@light',4)
    return trot([74,119,165,204],'@stone')+at(dx,dy,s)

# Outer sea. Spell wind-up and each combo move a second joint independently.
def sweep():
    return joint(angle*1.6+flare*12,[-22,19,28,3],[25,-25,-33,-5],[-33,36,41,6])

def otter():
    s=turn(P('132 183Q35 227 25 120Q-6 238 144 206Z','@bark'),112,188,sweep()*.5)
    s+=foot(106,225-step_a,1,stride*22)+foot(179,225-step_b,.95,-stride*20)
    s+=E(146,160,60,53,'@clay')+E(159,167,39,41,'@light',3)
    face=E(101,67,24,23,'@fur')+E(205,63,21,21,'@fur')
    face+=E(153,96,76,56,'@fur')+p('82 100Q101 76 159 106Q201 78 224 94Q223 137 163 149Q96 148 82 100','@light')
    face+=iris(131,95,1.07,'55dcff')+iris(202,91,.91,'55dcff',True)+grin(172,115,1.25)
    face+=e(104,107,9,5,'fa9080')+e(217,101,6,4,'fa9080')
    face+=L('117 114L76 108M117 120L80 127M209 108L235 103M209 115L238 120',ink,2.4)
    face+=P('134 48Q122 32 141 27Q142 15 157 21Q179 17 166 46Z','@china',4)+L('144 31L149 43M156 30V43','289cbb')
    pearl=E(216,157,39,39,'@wind')+e(219,153,32,32,'@china')+e(200,144,8,12,white)+stroke_glow(230,162)
    pearl+=paw(185,179,1.15,14,'@fur')+paw(248,175,.91,-27,'@fur')
    s+=P('102 136Q141 161 201 134L197 153Q159 180 114 156Z','@jade',4)+cord(140,159,.72,angle)
    return s+at(dx,dy,face)+at(14*flare,dy,turn(pearl,161,167,sweep()*.62))

def whale():
    tail=P('94 131Q59 126 53 87Q20 89 8 46Q36 46 54 61Q67 21 101 21Q101 75 70 86Q86 107 133 98Z','@deep')
    s=turn(tail,108,115,sweep()*.62)
    fin=P('102 106Q164 70 161 7Q225 31 207 95Z','@light')+L('165 23L185 93M165 48L141 92','e0954c',5)
    s+=turn(fin,161,93,-sweep()*.38)
    s+=P('61 105C124 135 110 61 224 76C298 85 307 183 225 205Q86 231 61 105Z','@deep')
    s+=P('91 165Q214 191 279 133Q284 199 201 209Q125 216 91 165Z','@china',4)
    s+=L('203 176L192 205M224 170L220 201M249 161L247 190','61a5ce',3)
    s+=iris(198,133,1.28)+iris(259,119,.8,reverse=True)+L('222 152Q237 158 249 145')
    for i in range(3):s+=e(110+17*i,127-i*7,6,5,'8dfbf9')
    s+=gem(225,98,.93,'@pond')
    s+=turn(P('154 160Q161 202 87 218Q102 205 101 188Q112 153 154 160Z','@pond')+L('131 176L110 201',ivory),150,162,sweep())
    s+=L('103 147Q140 163 167 146M123 157Q142 162 150 159','6df3f8',3)
    return at(dx,dy,turn(s,161,125,angle*.45))

def gecko():
    s=P('121 196C-31 213 6 16 84 59C128 89 78 137 62 103Q31 137 116 160Z','@berry')
    s+=P('57 97Q32 87 53 57L50 29L71 48L85 13Q84 42 104 65Q114 99 80 107Q94 86 69 73Z','@lava',4)
    s=turn(s,104,167,sweep()*.38)
    s+=E(147,164,76,40,'@berry')+E(190,121,73,57,'@clay')
    for x,y,z in [(158,92,1.22),(235,88,1)]:
        s+=E(x,y,30*z,32*z,'@gold',4)+iris(x+4,y,1.35*z,'8fffad',x>200)
    s+=P('133 135Q167 145 202 129Q247 115 269 141Q267 186 195 184Q146 180 133 135','@light',4)
    s+=L('158 151Q202 170 254 141',ink,4)+gem(199,107,.77,'@lava')
    for x,y in [(116,140),(98,126),(83,109)]:s+=e(x,y,6,6,gold)
    s=at(dx,dy,s)
    for x,z in [(100,1),(208,-1)]:
        footpad=L('0 -24L-18 -7L8 2',ink,21)+L('0 -24L-18 -7L8 2','ed5338',13)
        for j in [-1,0,1]:footpad+=E(12+j*14,6-abs(j)*4,9,8,'@gold',3)
        s+=at(x+stride*12*z,210-max(0,z*stride*12),footpad,1,sweep()*.27*z)
    return s

def owl():
    s=P('88 151L66 211L125 198L166 229L196 184Z','@night')
    s+=E(157,145,69,70,'@berry')+E(164,158,51,55,'@lava')
    s+=L('139 138Q110 173 144 199M182 138Q211 171 178 199M161 148V208','bf4528',4)
    for side in [1,-1]:
        wing=P('0 0Q49 -49 87 -50L71 -27L91 -32Q84 -11 61 -1L84 -5Q76 23 20 38Z','@berry')
        wing+=P('6 4Q43 -32 65 -33Q50 12 14 20Z','@gold',3)
        s+=at(153+side*51,142,wing if side==1 else flip(wing),.97,side*(angle*1.1-sweep()*.72))
    face=P('87 81L72 16L125 42Q154 33 190 43L244 20L225 80Q247 135 165 149Q75 141 87 81Z','@night')
    for x,z in [(131,1),(198,.88)]:
        face+=E(x,94,38*z,42*z,'@light',4)+E(x,94,27*z,31*z,'@clay',3)+iris(x+5,94,1.38*z,'ffda47',x>160)
    face+=P('150 111L168 99L182 111L166 130Z','@gold',3)+gem(165,60,1,'@lava')
    return at(dx,dy,s+turn(face,160,129,angle*.48))

def ram():
    s=trot([86,122,169,209],'@bark')
    for x,y,d in [(100,129,56),(65,144,34),(104,156,49),(137,127,60),(166,154,47)]:
        s+=E(x,y,d,d,'@snow',4)
    face=E(214,78,42,46,'@bronze')+E(185,109,65,63,'@rose')
    face+=P('146 89Q184 105 206 72Q272 125 226 155Q172 193 146 139Z','@light',3)
    face+=iris(185,112,1.15,'4bb378')+iris(229,105,.81,'4bb378',True)+grin(212,137)
    face+=leaf(156,68,.8,-54)+leaf(163,69,.69,35)+E(164,51,23,22,'@rose',3)+L('166 38Q155 51 161 62','e75569')
    horn=P('169 79C151 13 56 36 82 108C102 153 158 122 137 87Q123 74 112 94Q97 67 150 97Z','@bronze')
    horn+=L('97 55L111 72M84 85L105 88M94 116L111 100M127 123L123 108','954632',4)
    return s+at(dx,dy,turn(face+horn,167,144,sweep()*.42))

def bee():
    wings=''
    for a in [-58,-23,19]:
        wings+=at(136,112,P('0 0Q-74 -49 -29 -97Q20 -120 12 -26Z','@china',4)+L('-5 -13L-21 -78','65a4bf'),.96,a+sweep()*.55)
    s=wings+P('60 141L16 171L68 182Z','@slate')+E(111,150,70,49,'@gold')
    s+=L('83 115Q57 141 82 185M123 111Q91 147 122 190',ink,16)
    s+=E(183,117,66,65,'@fur')
    for x in [157,204]:
        s+=L(f'{x} 63q-4 -21 10 -29',ink,5)+E(x+10,33,8,8,'@gold',3)
    s+=P('132 116Q149 78 186 107Q235 77 247 123Q232 162 193 162Q149 159 132 116','@light',3)
    s+=iris(167,119,1.12)+iris(221,112,.91,reverse=True)+grin(198,135)
    comb=P('220 140L248 124L276 140V172L248 188L220 172Z','@gold')+gem(247,156,1.29,'@lava')
    s+=turn(comb,210,159,sweep()*.68)+paw(211,175,1,10,'@night')
    return at(dx,dy,turn(s,165,133,angle*.6))

def scorpion():
    s=''
    for i in range(6):
        s+=foot(68+26*i,224-(step_a if i%2 else step_b),.68,10*(-1)**i,'@night')
    tail=''
    for j,(x,y) in enumerate([(85,158),(54,132),(46,100),(56,64),(86,42),(122,40)]):
        tail+=E(x,y,23,22,'@purple',4)+gem(x,y,.6,'@gold')
    tail+=P('128 39Q154 -1 195 18Q220 32 216 70Q194 42 166 63Z','@gold')
    s+=turn(tail,82,153,sweep()*.4)
    s+=E(135,155,83,49,'@night')+E(178,133,67,52,'@violet')
    s+=P('130 138Q177 159 240 128L230 164L195 177L150 166Z','@night',3)
    s+=iris(168,122,1.06)+iris(220,117,.93,reverse=True)+gem(192,97,.83)
    for x,y,z,sign in [(245,183,.84,-1),(115,175,.95,1)]:
        claw=P('-41 15Q-59 -26 -23 -48Q9 -63 42 -34Q19 -33 5 -14Q23 -5 49 -14Q42 24 5 30Q-27 36 -41 15Z','@bronze')
        s+=at(x,y,claw+gem(-20,-7,1,'@violet'),z,sign*sweep()*.82)
    return at(dx,dy,s)

def horse():
    tail=P('98 148Q43 116 39 163L14 183Q28 180 32 194Q78 189 98 148M97 135Q56 58 21 97L49 100Q20 116 15 144Q55 109 97 135Z','@wind')
    s=turn(tail,93,144,sweep()*.52)
    s+=P('60 152Q63 115 132 127Q162 125 170 75L222 97Q224 178 186 188H102Q59 193 60 152Z','@china')
    s+=P('172 129L146 153L156 128L95 112L126 96Q94 66 53 83Q98 35 141 53L128 24Q183 34 196 82Z','@jade')
    s+=L('174 74Q135 63 117 73L152 88L138 100','71fdec',6)
    face=P('176 75Q152 41 163 13L199 46Q238 33 245 79L265 103Q276 145 225 142L183 123Z','@snow')
    face+=P('217 58L273 14L246 77Z','@gold')+E(239,119,31,23,'@wind',4)
    face+=iris(206,86,1.21,'269489')+e(250,115,5,5,ink)+gem(184,64,.95)
    s+=L('88 145Q103 127 127 146L143 141L124 158L111 147L95 153','3998b8',5)
    face+=L('213 124Q224 140 242 132',ink,3)
    s+=turn(face,182,111,sweep()*.47)+cord(197,154,.94,-angle)
    return trot([88,121,164,198],'@deep')+at(dx,dy,s)

def sealion():
    tail=P('112 188Q30 194 23 110L65 119Q53 88 83 71Q126 94 99 155Z','@ice')
    s=turn(tail,99,166,sweep()*.8)
    s+=P('64 157Q103 154 136 93L246 119Q288 230 136 212Q73 208 64 157Z','@pond')
    s+=E(190,174,55,38,'@snow',3)
    face=E(186,102,72,65,'@snow')+E(213,128,43,26,'@china',3)
    face+=iris(171,102,1.15,'3aabff')+iris(235,98,.9,'3aabff',True)+grin(213,124,1.16)
    face+=L('181 127L130 122M180 134L134 145M242 126L273 113M244 132L277 131',ink,2.5)
    for x,z in [(142,1),(164,.67),(120,.68)]:
        face+=at(x,64,P('0 0L-16 -33L0 -64L18 -33Z','@ice',4)+p('0 -54L10 -33L0 -11Z',white),z,x-164)
    s+=L('154 174Q174 193 215 173','5cb1e9',6)+gem(182,185,.78,'@ice')
    s+=turn(face,190,135,angle*.65)
    s+=turn(P('167 163Q141 145 97 201Q138 217 167 163Z','@ice'),164,165,sweep()*.53)
    s+=P('215 180Q262 153 279 198Q227 211 215 180','@ice')
    return at(dx,dy,s)

def dragon():
    tail=P('188 129C266 236 88 248 39 152Q18 113 51 77Q50 112 84 135Q129 172 170 112Z','@night')
    tail+=P('65 144C129 206 205 146 193 113L213 147Q169 234 65 144Z','@gold',4)
    tail+=P('34 128L8 93L31 99Q11 56 55 16L51 58L85 36Q84 82 34 128Z','@violet')
    for i in range(4):tail+=gem(79+i*27,173+9*math.sin(i),.6,'@wind')
    s=turn(tail,175,149,sweep()*.42)
    mane=P('211 63Q143 11 80 55L119 67L70 91L116 109L78 131Q153 161 197 113Z','@wind')
    s+=turn(mane,177,86,-sweep()*.6)
    horn=P('0 0L-36 -20L-57 -56L-25 -35L-30 -69L-6 -34L13 -25Z','@gold',4)
    s+=at(226,72,horn,.92,37)+at(172,78,horn,1,-12)
    s+=P('142 114L131 67L172 80Q227 33 247 101L273 112Q288 150 238 153Q166 156 142 114Z','@purple')
    s+=P('150 111L178 125Q196 126 223 111Q257 96 276 122Q288 147 236 154L186 157Z','@china',4)
    s+=iris(195,105,1.26,'ffcc34')+iris(242,97,.78,reverse=True)+gem(216,77,.96,'@wind')+grin(251,129)
    s+=L('226 133C162 126 150 205 80 165M268 129Q300 138 293 91',ink,7)+L('226 133C162 126 150 205 80 165M268 129Q300 138 293 91',gold,3)
    s+=paw(162,167,1.1,-35,'@violet')+paw(224,155,1,8,'@violet')
    s+=L('170 90L188 83L201 91M227 84L240 78',gold,5)
    return at(dx-7,dy,turn(s,161,128,angle*.4))



PROFILES={
    "otter": (159,91,180,'146079','87ffff',254,146),
    "whale": (201,124,209,'253b8a','5efbea',278,133),
    "gecko": (191,117,199,'941239','ffae45',264,148),
    "owl": (163,91,198,'9c2847','ffbd58',236,126),
    "ram": (172,98,211,'b12e64','ffbcb8',246,117),
    "bee": (188,112,176,'814337','ffe568',274,151),
    "scorpion": (171,126,205,'492378','ffe976',274,154),
    "horse": (200,84,191,'136276','8ffac5',272,39),
    "sealion": (191,100,210,'293179','8af4ff',267,125),
    "dragon": (201,94,220,'361c77','77e7ff',273,126),
    "bud": (151,90,178,'486c42','cae77b',273,146),
    "dusk": (160,89,170,'44347d','e18adb',241,109),
    "warden": (149,85,215,'603749','e69644',298,152),
    "koi": (217,124,160,'135581','55e7da',288,96),
    "bell": (222,134,151,'85482b','f9cf58',286,154),
    "crane": (190,74,192,'166369','a4ffe2',284,83),
    "frost": (148,94,188,'554495','b0e5ff',291,150),
    "bloom": (150,90,197,'923456','ffb775',284,146),
    "volt": (159,87,173,'1e2562','897af9',242,105),
    "emberhog": (180,118,204,'962e39','ffb345',278,146),
    "tilehorn": (209,119,184,'385976','f1c876',298,79),
    "kite": (182,120,172,'096a7d','88efda',276,143),
    "mantis": (165,71,179,'397942','dde946',277,151),
    "lotus": (153,104,244,'008d76','d4f55f',229,129),
    "reed": (188,71,212,'307c50','ffcc66',254,64),
    "sail": (183,114,218,'315997','b3ebff',283,144),
    "fanbird": (193,90,178,'992925','ffb240',282,107),
    "thunderclaw": (154,110,210,'5d2795','ed9f68',294,123),
    "sand": (203,89,203,'835135','ffc668',293,113),
    "maple": (190,101,187,'58313a','ffc452',270,140),
    "tapir": (196,112,200,'8e2853','ffb142',289,99),
    "badger": (187,116,197,'71342f','ffd43d',276,162),
    "swift": (195,105,173,'115565','8cfad5',303,109),
    "snail": (202,120,204,'125c94','50f6de',278,151),
    "capbear": (164,99,220,'8e394b','f8b541',247,119),
    "stoat": (199,122,179,'234081','8ffaff',265,137),
    "moth": (171,100,196,'58459b','ffaaeb',257,56),
    "eel": (183,103,197,'442676','ee9cf9',302,84),
    "mammoth": (173,107,218,'6a352b','ffbe88',293,97),
}
def face_icon(key):
    x,y,d,c1,c2,_,_=PROFILES[key]
    backdrop=grad('tint',c1,c2)
    s=r(0,0,256,256,'@tint')+e(128,137,111,111,'-','fff7b1',3,.65)
    for j in range(0,360,30):
        s+=at(128,128,p('-13 -130L0 -56L13 -130Z',ivory),1,j,.13)
    s+=e(128,128,106,106,'-',ivory,9,.25)
    s+=at(128,128,at(-x,-y,draw(key,0)),256/d)
    s+=e(128,128,122,122,'-',ink,7)+e(128,128,118,118,'-',gold,3)
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" stroke-linecap="round" stroke-linejoin="round"><defs>{defs+backdrop}<clipPath id="rim"><circle cx="128" cy="128" r="126"/></clipPath></defs><g clip-path="url(#rim)">{s}</g></svg>'
    return Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=svg,zoom=2,skip_system_fonts=True))).convert("RGBA").resize((256,256),Image.Resampling.LANCZOS)

def make(keys=None):
    folder=Path("art")
    for key in keys or PROFILES:
        high=raster(draw(key),3)
        high=high.crop(high.getbbox())
        high=ImageOps.expand(high,6,(0,0,0,0))
        high.thumbnail((878,688),Image.Resampling.LANCZOS)
        high.save(folder/(key+'.png'))
        face_icon(key).save(folder/(key+'_face.png'))
        sheet=Image.new('RGBA',(4*360,6*300))
        for i in range(24):
            a=raster(draw(key,i),2)
            box=(120,66,840,666)
            left,top,right,bottom=a.getbbox()
            if left<box[0]+2 or top<box[1]+2 or right>box[2]-2 or bottom>box[3]-2:
                raise ValueError((key,i,a.getbbox()))
            f=a.crop(box).resize((360,300),Image.Resampling.LANCZOS)
            sheet.paste(f,((i%4)*360,(i//4)*300))
        sheet.save(folder/(key+'_motion.png'))
        print(key,high.size)

if __name__=='__main__':
    make()

