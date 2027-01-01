"""Apply edge lighting to fresh hero, fauna and inventory artwork exactly once.
Run after hero.py, fauna.py, treasures.py, court.py, archipelago.py, void_art.py
and horizons.py. Operates on premultiplied coverage, preserving atlas gutters.
"""
from pathlib import Path
import cv2
import numpy as np
from fauna import PROFILES

def finish(key):
    file=Path('art',key+'.png')
    img=cv2.imread(str(file),cv2.IMREAD_UNCHANGED)
    if img.shape[-1]!=4:
        return
    rgb=img[:,:,:3].astype(np.float32)
    alpha=img[:,:,3].astype(np.float32)/255
    # Rim, upper left bounce light, and a second cool reflection from below.
    d=5 if key.endswith('_motion') else 3 if key.endswith('_face') else 8
    soft=cv2.GaussianBlur(alpha,(0,0),d*.68)
    upper=(1-np.roll(soft,(d,d//2),(0,1)))*alpha
    lower=(1-np.roll(soft,(-d,-d//2),(0,1)))*alpha
    v=np.max(rgb,axis=2)
    sheen=cv2.GaussianBlur(np.maximum(0,v-198)*alpha,(0,0),3)*.20
    rgb+=(rgb-rgb.mean(axis=2,keepdims=True))*.065
    rgb+=(255-rgb)*upper[:,:,None]*np.array([.27,.53,.76],np.float32)
    rgb+=(255-rgb)*lower[:,:,None]*np.array([.48,.24,.19],np.float32)
    rgb+=sheen[:,:,None]
    img[:,:,:3]=np.clip(rgb,0,255).astype('uint8')
    cv2.imwrite(str(file),img,[cv2.IMWRITE_PNG_COMPRESSION,6])

LEGACY=['armor','book','call','claw','coin','dash','flare','jar','leap','pouch','ring',
        'seal','seals','sigils','star','sword']

if __name__=='__main__':
    for key in PROFILES:
        for suffix in ('','_motion','_face'):
            finish(key+suffix)
    for key in ['ember','poses','portrait','icon','tails','treasures','silk','plaque','status','terrace','eaves','leaf','garden','aureole']:
        finish(key)
    for key in LEGACY:
        finish(key)
    for path in Path('art').glob('island_*.png'):
        finish(path.stem)
