import wave,math,random,struct
R=random.Random(181)
for name,f,h,d,m in [('slash',720,45,.16,.74),('hit',221,34,.18,.58),('jump',295,780,.14,.02),('fire',148,52,.49,.74),('coin',1060,1750,.15,.01),('hurt',310,74,.27,.24),('roar',106,28,.65,.43),('tap',760,370,.08,.03)]:
    with wave.open('sound/'+name+'.wav','wb') as w:
        w.setparams((1,2,22050,0,'NONE','NONE'))
        phase=noise=0
        out=[]
        for i in range(int(d*22050)):
            t=i/(d*22050)
            phase+=math.tau*(f+(h-f)*t)/22050
            noise=.73*noise+.27*R.uniform(-1,1)
            v=math.sin(phase)*(1-m)+noise*m*2
            v*=min(t*23,1)*(1-t)**1.7
            out.append(struct.pack('<h',int(v*15900)))
        w.writeframes(b''.join(out))

