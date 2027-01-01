"""Decorative silk panel and soft light stamp for the menus and spells."""
from paint import at, r, e, p, grad, render, g
from horizons import glow
defs=grad('base','173c50','142b40','0e1e34','101b30')+glow('jade','64e8cf')
s=r(0,0,1276,726,'@base',rad=26)
s+=e(224,151,310,144,'@jade','-',1,.075)
for side in (0,1):
    corner=''
    for i in range(6):
        corner+=at(2+i*66,724,p('0 0V-17Q14 -52 33 -52T66 -17V0M4 -15Q33 -79 62 -15M9 -10Q33 -65 57 -10M16 -6Q33 -49 50 -6','-','87e1c4',2,.08))
    corner+=p('16 101V48H48V21H119M25 82V63H63V29H95M16 50V24L25 16H51','-','fdd797',2,.74)
    corner+=p('25 33L32 25L40 33L32 41Z','ffe2a6')
    s+=g('translate(1276 0) scale(-1 1)' if side else 'translate(0 0)',corner)
s+=r(18,115,1240,1,'84d5c8','-',1,.32)
render('inlay',1276,726,s,defs)
render('radiance',256,256,e(128,128,128,128,'@light'),glow('light','ffffff'))
