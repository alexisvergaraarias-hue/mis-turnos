"""Crea los tonos del despertador (música original, sin muestras de nadie)."""
import numpy as np,subprocess,wave
SR=44100
def note(f,l,kind):
    n=int(SR*l);t=np.arange(n)/SR
    if kind=='bell':return sum(a*np.sin(2*np.pi*f*r*t)*np.exp(-t/(l*.45/r**.5)) for r,a in((1,1),(2.0,.5),(2.76,.32),(5.4,.12)))*np.minimum(1,t/.004)
    if kind=='mar':return (np.sin(2*np.pi*f*t)*np.exp(-t/.28)+.35*np.sin(2*np.pi*f*4*t)*np.exp(-t/.06))*np.minimum(1,t/.003)
    if kind=='pad':return sum(np.sin(2*np.pi*f*d*t+p) for d,p in((1,0),(1.004,1),(.996,2),(2,.5)))/3*np.sin(np.pi*np.arange(n)/n)**.7
    if kind=='beep':return np.sign(np.sin(2*np.pi*f*t))*.35*np.clip(np.minimum(t/.004,(l-t)/.004),0,1)
    if kind=='pluck':return sum((1/k)*np.sin(2*np.pi*f*k*t)*np.exp(-t*k/.7) for k in range(1,7))*np.minimum(1,t/.002)
def song(dur,ev):
    n=int(SR*dur);x=np.zeros(n*(int(6/dur)+2))
    for s,f,l,k,g in ev:
        y=note(f,l,k)*g;i=int(s*SR);x[i:i+len(y)]+=y[:len(x)-i]
    o=x.reshape(-1,n).sum(0);return o/np.abs(o).max()*.89
M=lambda m:440*2**((m-69)/12)
S={};ev=[]
for i,ch in enumerate(((60,64,67,71),(57,60,64,67),(53,57,60,64),(55,59,62,67))):
    ev+=[(i*4,M(c),4.6,'pad',.3) for c in ch]
    for j,c in enumerate((0,1,2,3,2,1,2,3)):ev.append((i*4+j*.5,M(ch[c]+12),1.6,'bell',.35))
S['amanecer']=song(16,ev)
S['campanas']=song(12,[(i*1.5,M(m),4,'bell',.7) for i,m in enumerate((76,72,74,67,67,74,76,72))])
S['marimba']=song(8,[(i*.25,M(m),.9,'mar',.6) for i,m in enumerate((72,76,79,84,79,76,74,77,81,86,81,77,71,74,79,83,79,74,72,76,79,88,84,79,76,79,72,76,79,84,79,76))])
S['guitarra']=song(12,[(b*3+j*.375,M(c),2.4,'pluck',.45) for b,ch in enumerate(((52,59,64,67,71,67,64,59),(48,55,60,64,67,64,60,55),(55,59,62,67,71,67,62,59),(50,57,62,66,69,66,62,57))) for j,c in enumerate(ch)])
S['clasica']=song(2,[(j*.25,1046 if j%2 else 988,.13,'beep',1) for j in range(4)])
for k,x in S.items():
    w=wave.open('/tmp/x.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((x*32000).astype('<i2').tobytes());w.close()
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/x.wav','-b:a','96k',f'app/assets/www/tonos/{k}.mp3'],check=True)
