"""Publish a roster sheet and a list of loose UI assets using the game files."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageOps
from zipfile import ZipFile, ZIP_DEFLATED
from math import cos,sin,pi
from functools import lru_cache
from fauna import PROFILES
from paint import pagoda,pine,at,p,grad,e,r,resvg_py
from io import BytesIO
# Evolution pairs sit together. The third column contains the heavy silhouettes.
rows=[
    ('bud','青芽兽','木','萌芽','卷尾护种，叶杖催芽','8eb858'),
    ('bloom','花冠灵','木','万花','转动花盘，播撒花粉','ea8080'),
    ('koi','壶泉鲤','水','涌泉','背负瓷壶，跃水行雨','52b9bc'),
    ('dusk','夜翼蝠','雷','电弧','用耳辨雨，翼间藏电','aa82d7'),
    ('volt','震霄蝠','雷','霆怒','额冠引雷，双翼分流','7664c1'),
    ('warden','玄岩王','土','山镇','双拳镇山，庇护幼兽','d68044'),
    ('crane','衔风鹤','风','风羽','衔叶试风，展翅驱雾','55bda1'),
    ('frost','霜月兔','冰','冰棱','捣开湖冰，为鱼引气','7fabe8'),
    ('bell','金钟龟','金','金鸣','摆动钟舌，鸣声引航','d89f36')]
S=2
cream='#fff2cb'
dark='#192c38'
red='#ae422b'
out=Path('build')
@lru_cache(None)
def font(size):
    return ImageFont.truetype('art/ZCOOLKuaiLe-Regular.ttf',size*S)
def text(draw,x,y,s,size,col,anchor='lm'):
    draw.text((x*S,y*S),s,fill=col,font=font(size),anchor=anchor)
def art(im,key,x,y,w,h,folder=Path("art")):
    a=Image.open(folder/(key+".png")).convert('RGBA')
    a=a.crop(a.getbbox())
    a.thumbnail((w*S,h*S),Image.Resampling.LANCZOS)
    im.paste(a,(int(x*S-a.width/2),int(y*S-a.height/2)),a)
def background():
    de=grad('paper','ffedc1','fff7de','f6d799')
    s=r(0,0,1380,1188,'@paper')+r(0,0,1380,98,'113448')+r(0,94,1380,5,'cd9745')
    s+=e(1245,24,54,54,'fbc362')
    for x,k in [(1040,.67),(1120,.41),(1330,.74)]:
        s+=pine(x,92,k,'0d2638','266063')
    s+=pagoda(1212,94,.38,'193047','173047','267477','ec7647')
    for j in range(2):
        for i in range(3):
            x=i*460+230
            s+=p(f'{x-206} {468+354*j} h412','-','d4af70',1.4)
            if i<2:s+=p(f'{x+230} {137+354*j} v298','-','d4af70',1.4)
    for x in [460,920]:s+=p(f'{x} 846v296','-','d4af70',1.4)
    for n,row in enumerate(rows):
        x=n%3*460+230
        y=n//3*354+252
        s+=e(x,y,119,119,row[-1],'-',1,.25)+e(x,y,126,126,'-',row[-1],1.4,.78)
        s+=e(x,y+117,93,9,'a37850','-',1,.22)
        s+=r(x-196,y-97,35,40,'af432e',rad=6)
        for dx,dy in [(131,-56),(153,-30),(-138,36)]:
            s+=at(x+dx,y+dy,p('0 -11Q1 -1 9 0Q2 1 0 11Q-1 1 -9 0Q-1 -1 0 -11Z',row[-1]))
    s+=r(0,1170,1380,18,'143649')
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="1380" height="1188"><defs>{de}</defs>{s}</svg>'
    return Image.open(BytesIO(resvg_py.svg_to_bytes(svg_string=svg,zoom=S))).convert('RGB')
def gallery():
    out.mkdir(exist_ok=True)
    im=background()
    d=ImageDraw.Draw(im)
    text(d,45,48,"灵兽行记",54,cream)
    text(d,305,49,"九 兽 绘 卷",36,'#ffce76')
    for i,(key,name,element,skill,detail,accent) in enumerate(rows):
        x=i%3*460+230
        y=i//3*354+252
        art(im,key,x,y,350,236)
        text(d,x-178,y-77,element,24,cream,'mm')
        text(d,x-178,y-37,skill[0],22,red,'mm')
        text(d,x-178,y-10,skill[1],22,red,'mm')
        text(d,x,y+151,name,34,dark,'mm')
        text(d,x,y+188,detail,21,'#724633','mm')
    im.save(out/'Spirits.png')
    im.resize((1380,1188),Image.Resampling.LANCZOS).save(out/'Roster.jpg',quality=95)
    with ZipFile(out/'SpiritArt.zip','w',ZIP_DEFLATED) as z:
        for key in PROFILES:
            for suffix in ['','_face','_motion']:
                z.write('art/'+key+suffix+'.png')
        for item in ['silk','seals','aureole','sigils','book','seal']:
            z.write('art/'+item+'.png')
        z.write(out/'Spirits.png','Spirits.png')
        if Path('docs/九兽美术.md').exists():
            z.write('docs/九兽美术.md')
if __name__=='__main__':
    gallery()

