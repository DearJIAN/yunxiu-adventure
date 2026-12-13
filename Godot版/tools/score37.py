"""Render the four chapter cues and Foley locally. Requires NumPy, SciPy and ffmpeg."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt
ROOT = Path(__file__).resolve().parents[1]
RATE = 44100
rng = np.random.default_rng(3712)
tau = np.pi*2

def noise(t,band):
    x=sosfilt(butter(2,band,btype='bandpass',fs=RATE,output='sos'),rng.normal(size=len(t)))
    return x/max(0.0001,x.std())

def note(midi,seconds,kind):
    t=np.arange(round(seconds*RATE))/RATE
    hz=440*2**((midi-69)/12)
    ph=tau*hz*t
    if kind=='reed':
        p=ph+0.36*np.sin(31*t)*np.minimum(1,t*3)-0.92*(1-np.exp(-45*t))
        wave=np.sin(p)+.24*np.sin(2*p)+.06*np.sin(3*p)+.034*noise(t,[2300,5800])
        wave*=np.minimum(1,t*14)*(.86+.12*np.cos(10*t))
    elif kind=='bow':
        p=ph+.18*np.sin(29*t)
        wave=(np.sin(p)+.17*np.sin(2*p)+.066*np.sin(3*p))*np.sin(np.pi*t/seconds)**.8
    elif kind=='drum':
        wave=np.sin(440*t+10*(1-np.exp(-47*t)))*np.exp(-9*t)+.2*noise(t,[160,870])*np.exp(-31*t)
    else:
        wave=sum(np.sin(ph*k*(1+0.00013*k*k))*np.exp(-t*(1.35+0.65*k))/k for k in range(1,7))
        wave+=.08*noise(t,[1800,6100])*np.exp(-80*t)
    return wave*np.minimum(1,t*240)*np.minimum(1,(seconds-t)*9)

def render(path,data):
    data=data/np.max(np.abs(data))*.81
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(RATE),'-ac',str(data.shape[1]),'-i','pipe:0','-b:a','192k',str(path)],input=data.astype('<f4').tobytes(),check=True)

# Scale degrees in half-beats. A dot holds the previous tone and a dash rests.
scores=[
 (72,50,'2.35.6.. 5..3.2.- 1.23..5. 2...---- 6.75.3.2 3...5..- 2.31.2.. 1...----'),
 (58,48,'6...5..- 3..2.... -1..2.3. 5...---- 7.6.53.. 2...3..- 5..3.2.. 1....---'),
 (92,55,'1.235.32 3.5.6..- 5.653.21 2..3.5.- 6.785.63 5.32.1.- 2.3.21.. 1...----'),
 (112,45,'1.15-135 6.53.21- 1.356.75 3.2.1.2. 6.65-653 5.32-123 5.65.321 2.3.5.6.')]
scale=[0,2,5,7,9,12,14,17]
for i,(bpm,root,phrase) in enumerate(scores):
    unit=30/bpm
    length=round(RATE*128*unit)
    out=np.zeros((length,2))
    def play(when,pitch,dur,kind,gain,pan):
        y=note(pitch,dur*unit,kind)*gain
        at=round(when*unit*RATE)%length
        wave=y[:,None]*np.sqrt([1-pan,pan])
        n=min(length-at,len(y))
        out[at:at+n]+=wave[:n]
        out[:len(y)-n]+=wave[n:]
    for bar in range(16):
        base=root+[0,-3,-5,-7,-3,-5,-7,0][bar%8]
        play(bar*8,base-12,8.6,'bow',.34,.54)
        for j,degree in enumerate([0,7,12,7] if i!=3 else [0,12,7,12,0,7,12,7]):
            play(bar*8+j*(1 if i==3 else 2)+.015,base+degree,5,'string',.30 if j==0 else .19,.21)
        if i>=2:
            for j in ([0,5] if i==2 else [0,3,4,6,7]):
                play(bar*8+j,0,1.8,'drum',.48 if j==0 else .24,.5)
    seq=phrase.replace(' ','')
    assert len(seq)==64
    for j,c in enumerate(seq*2):
        if not c.isdigit(): continue
        span=1
        while j%64+span<64 and seq[j%64+span]=='.': span+=1
        pitch=root+12+scale[int(c)-1]
        play(j,pitch,span*.94 if i!=2 else span+2,'string' if i==2 or j>=64 and i==1 else 'reed',.45,.61)
        if j>=64 and j%4==0: play(j+.5,pitch-12,3,'string',.27,.8)
    for dt,gain in [(.09,.12),(.154,.13),(.289,.09),(.46,.065)]:
        out+=np.roll(out[:,::-1],int(dt*RATE),axis=0)*gain
    render(ROOT/'music'/f'{i+28}.mp3',out)

for i,name in enumerate(['thunder','gust','water','ember','stone','sweep','wood','gravel','cricket','bamboo']):
    t=np.arange(int(RATE*[.68,.63,.73,.66,.49,.36,.12,.16,1.9,1.4][i]))/RATE
    f=t/t[-1]
    rumble=noise(t,[52,230])
    air=noise(t,[1200,5200])
    if i==0: y=rumble*np.exp(-5*f)+air*.72*np.exp(-22*f)
    elif i==1: y=noise(t,[440,1460])*np.sin(np.pi*f)**2+.5*np.sin(t*2200+np.sin(8*t)*30)
    elif i==2: y=air*.15+sum(np.sin((t-v)*h*(1+t-v))*np.exp(-32*np.maximum(t-v,0))*(t>v) for h,v in [(5100,.01),(7100,.13),(6000,.26)])
    elif i==3: y=rumble*.9+air*(.09+.6*np.maximum(np.sin(t*61),0)**18)
    elif i==4: y=rumble+air*.23*np.cos(37*t)**8
    elif i==5: y=noise(t,[370,2600])*np.sin(np.pi*f)**3+.25*np.sin(7800*t)
    elif i==6: y=np.sin(1060*t)+.5*np.sin(2630*t)+.27*rumble
    elif i==7: y=rumble+.56*air*np.sin(91*t)**2
    elif i==8: y=np.sin(24160*t)*np.maximum(0,np.sin(98*t))**3*np.maximum(0,np.sin(12*t))
    else: y=noise(t,[1850,5700])*(.3+.65*np.sin(7*t)**2)+np.sin(2460*t)*.45*np.exp(-5*t)
    y*=np.minimum(1,t*300)*np.minimum(1,(1-f)*18)*np.exp(-f*(5 if i in [4,6,7] else 1))
    render(ROOT/'assets'/'sfx'/(name+'37.mp3'),y[:,None])

# The promise at the inn is heard in the ravine, slightly flat on the last call.
signal=np.zeros(round(RATE*1.67))
for at,duration,pitch in [(0,.18,920),(.31,.18,920),(.65,.81,735)]:
    t=np.arange(int(RATE*duration))/RATE
    call=np.sin(tau*pitch*t+.38*np.sin(t*27)-.85*np.exp(-34*t))+.022*noise(t,[900,2600])
    call*=np.minimum(1,30*t)*np.minimum(1,(duration-t)*14)
    for delay,level in [(0,1),(.18,.14)]:
        idx=int((at+delay)*RATE)
        signal[idx:idx+len(t)]+=call*level
render(ROOT/'assets'/'sfx'/'whistle37.mp3',signal[:,None])
