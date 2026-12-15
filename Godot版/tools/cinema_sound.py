"""Rebuild the original cinematic foley, no samples or references required.

From the Godot project run: python tools/cinema_sound.py --output <empty-folder>
Requires Python 3.10+, NumPy, SciPy and ffmpeg with libvorbis. The output
folder mirrors assets/ under res://. Import the Ogg files as one-shots.
For reproducibility the integer seed is different for every move and cue.
"""
from pathlib import Path
import argparse, subprocess, math
import numpy as np
from scipy.signal import butter, sosfilt

RATE=48000
T=math.tau
D=(0,2,5,7,9,12,14,17,19)
# name, seed note, colour, opening phrase in five-tone scale, timed contacts
SOLO=[
 ("天河落",62,"rain",[0,3,5,7],["blade","rain","blade"]),
 ("莲华生",65,"lotus",[3,2,3,5],["lotus"]),
 ("九霄劫",53,"thunder",[0,2,3,0],["bolt","thunder","bolt","seal"]),
 ("凤鸣天阙",60,"fire",[2,3,5,7],["wing","fire"]),
 ("百川归海",55,"wave",[5,3,2,0,3],["rain","wave","rain","wave","tide"]),
 ("孤城落日",50,"sunset",[5,3,1,0],["sunset"]),
 ("剑心无尘",65,"blade",[0,3,0,5],["blade"]),
 ("天罚九重",50,"bolt",[0,1,3,5,6],["blade","bolt","blade","bolt","blade","thunder"]),
 ("万物生",67,"spring",[0,1,2,5],["spring"]),
 ("还魂引",62,"spirit",[5,3,5,6,5],["spirit"]),
 ("千蝶乱",65,"moth",[0,3,1,3,5],["moth","moth","moth","venom"]),
 ("碧海潮生",55,"tide",[0,2,3,2,5],["tide"]),
 ("千峰雪",67,"ice",[5,2,3,0],["ice"]),
 ("日坠长河",55,"fire",[5,2,0,2],["fire","tide"]),
 ("神霄五殛",48,"thunder",[0,3,2,5,3],["bolt","bolt","thunder","bolt","thunder"]),
 ("山河印",50,"stone",[0,2,0,3],["stone"]),
 ("不动明王",53,"ward",[3,0,3,2],["ward"]),
 ("浴火朝阳",65,"wing",[0,1,3,5,6],["fire"]),
 ("八方归风",62,"wind",[3,2,5,3],["wind"]),
 ("天枢列宿",67,"star",[0,3,5,7,5],["star","star","star","seal"])]
JOINT=[
 ("冰火九重天",60,"ice",[5,3,5,0,3],["ice","rain","fire","fire"]),
 ("万剑归宗",62,"blade",[0,2,3,5,3],["blade"]*8),
 ("九霄神雷",50,"bolt",[3,2,0,1,3],["thunder","bolt","thunder","bolt","thunder"]),
 ("星河落九天",65,"star",[0,3,5,7],["star","star","star","star","stone"]),
 ("青莲渡世",67,"lotus",[0,1,2,3,5],["lotus"]),
 ("风雷天动",55,"wind",[0,3,1,2,5],["wind","thunder","wind","bolt","thunder"]),
 ("五灵镇魔阵",50,"seal",[0,2,3,5,7],["fire","spring","wave","bolt","lock"])]
BLOOM=("lotus","spring","spirit","ward")
LOW=("thunder","bolt","stone","lock","seal","sunset")
GUST=("wind","moth","wing","venom","fire")
GLASS=("ice","rain","wave","star","tide")
def pitch(m): return 440*2**((m-69)/12)

class Paint:
 def __init__(self,key,length):
  self.buf=np.zeros((round(RATE*length),2))
  self.rng=np.random.default_rng(key)
  self.length=length
 def clock(self,sec):
  return np.arange(round(RATE*sec))/RATE
 def noise(self,t,lo,hi):
  n=sosfilt(butter(2,[lo,hi],btype='bandpass',fs=RATE,output='sos'),self.rng.normal(size=len(t)))
  return n/max(.001,np.std(n))
 def put(self,at,y,vol,pan=0):
  start=round(at*RATE)
  n=min(len(y),len(self.buf)-start)
  if n<=0:return
  l=np.cos((np.asarray(pan)+1)*math.pi/4)
  r=np.sin((np.asarray(pan)+1)*math.pi/4)
  v=vol*y[:n]
  self.buf[start:start+n,0]+=v*(l if l.ndim==0 else l[:n])
  self.buf[start:start+n,1]+=v*(r if r.ndim==0 else r[:n])
 def ring(self,at,sec,note,volume,pan=0,material="qin",slide=0):
  t=self.clock(sec)
  f=pitch(note)
  vib=0.25*np.sin(33*t)*(np.minimum(1,t*8))
  x=T*f*t+slide*(1-np.exp(-27*t))
  phase=self.rng.uniform(-.2,.2)
  if material=='bell':
   ratios=[1,2.014,2.72,4.20,5.39,7.67]
   amps=[.87,.46,.18,.22,.10,.045]
   y=sum(amp*np.sin(x*r+phase)*np.exp(-(1.8+i*2)*t) for i,(amp,r) in enumerate(zip(amps,ratios)))
   y+=.04*self.noise(t,4800,11700)*np.exp(-80*t)
   env=np.minimum(1,t*360)*np.exp(-1.2*t/sec)
  elif material=='flute':
   p=x+vib-.85*(1-np.exp(-39*t))
   y=np.sin(p)+.142*np.sin(2*p)+.048*np.sin(3*p)+.02*self.noise(t,1600,5600)
   env=np.sin(math.pi*t/sec)**.96
  elif material=='metal':
   ratios=[1,1.40,2.053,2.898,3.984,5.52,7.37]
   amps=[.64,.14,.28,.40,.12,.07,.035]
   y=sum(amp*np.sin(x*r+phase)*np.exp(-(.9+i*6.0)*t) for i,(amp,r) in enumerate(zip(amps,ratios)))
   y+=.085*self.noise(t,3200,10200)*np.exp(-85*t)
   env=np.minimum(1,t*530)*np.exp(-2*t/sec)
  else:
   y=sum(np.sin(x*k*(1+.00023*k*k)+phase)*np.exp(-t*(2.4+k*1.9))*math.sin(.68*k)/k for k in range(1,10))
   y+=.085*self.noise(t,2000,8700)*np.exp(-126*t)
   env=np.minimum(1,t*490)*np.exp(-1.7*t/sec)
  self.put(at,y*env*np.minimum(1,(sec-t)*35),volume,pan)
 def silk(self,at,sec,vol,lo,hi,pan0,pan1,fall=.44,flutter=0):
  t=self.clock(sec)
  u=t/sec
  a=np.exp(-((u-fall)/.30)**2)
  a*=np.minimum(1,t*220)*np.minimum(1,(sec-t)*44)
  sw=self.noise(t,lo,hi)*.63+self.noise(t,hi*.65,hi*1.6)*.21*np.sin(np.pi*u)
  if flutter: a*=.66+.32*np.sin(T*flutter*t+u*2)
  self.put(at,sw*a,vol,pan0+(pan1-pan0)*u)
 def drum(self,at,sec,vol,freq=66,pan=0,soft=False):
  t=self.clock(sec)
  line=T*freq*t+14*(1-np.exp(-51*t))
  y=np.sin(line)+.25*np.sin(1.49*line+.12)*np.exp(-13*t)
  y+=self.noise(t,135,625)*(.085 if soft else .24)*np.exp(-25*t)
  y+=self.noise(t,1500,3700)*(.035 if soft else .115)*np.exp(-95*t)
  env=np.minimum(1,t*530)*np.exp(-3.7*t/sec)*np.minimum(1,(sec-t)*70)
  self.put(at,y*env,vol,pan)
 def drops(self,at,span,n,vol,base,ice=False):
  for i in range(n):
   sec=self.rng.uniform(.048,.117)
   t=self.clock(sec)
   f=pitch(base+self.rng.choice([0,2,7,9,12,14,19]))*self.rng.uniform(.991,1.009)
   x=T*f*t*(1+(.031 if ice else .43)*t/sec)
   y=np.sin(x)+(.32 if ice else .16)*np.sin(2.332*x)
   a=np.minimum(1,t*425)*np.exp(-4.6*t/sec)
   self.put(at+span*self.rng.random(),y*a,vol*self.rng.uniform(.35,1),self.rng.uniform(-.79,.79))
 def foley(self,kind,at,sec,vol,note,pan,final=False):
  sign=(-1 if pan<0 else 1)
  if kind in GLASS:
   self.silk(at,sec*.88,.21*vol,270,3200,-pan,pan,.36)
   self.ring(at,sec,note+12,.38*vol,pan,"bell",.27)
   self.drops(at,.64*sec,16 if final else 8,.19*vol,note+12,kind=="ice")
   if kind in ("tide","wave"): self.silk(at,sec,.47*vol,88,700,pan,-pan,.25)
   if kind=="star": self.ring(at+.047,sec*.68,note+19,.35*vol,-pan,'bell')
  elif kind in BLOOM:
   self.ring(at,sec,note,.49*vol,-pan,"qin")
   self.ring(at+.033,sec*.89,note+7,.43*vol,pan,'flute')
   self.drops(at,.78*sec,9,.16*vol,note+12)
   if kind=="ward":
    self.ring(at,sec,note-12,.53*vol,.2,'bell')
    self.silk(at,sec,.16*vol,140,810,pan,-pan,.21)
  elif kind=="blade":
   self.silk(at,sec*.69,.32*vol,290,4700,-pan,pan,.12)
   self.ring(at+.006,sec,note+12,.52*vol,pan,'metal',1.6)
   self.ring(at+.018,sec*.74,note-12,.36*vol,-pan,'qin',-1.23)
   if final: self.drops(at+.022,sec*.48,6,.11*vol,note+15,True)
  elif kind in GUST:
   low=147 if kind in ['fire','wing'] else 450
   self.silk(at,sec,.46*vol,low,2240,-pan,pan,.24,16 if kind in ['moth','venom'] else 4)
   if kind in ['fire','wing']:
    self.silk(at,sec*.90,.24*vol,100,410,pan,-pan,.16,23)
    for i in range(11):
     self.silk(at+self.rng.uniform(0,.65*sec),.023,.16*vol,1500,6400,pan,pan,.23)
   if kind in ['moth','venom','wing']:
    self.ring(at+.009,sec*.88,note+7,.43*vol,pan,'flute',1.6)
   elif kind=='wind':
    self.ring(at,sec*.72,note+12,.2*vol,pan,'flute',-4)
  elif kind in LOW:
   stone=kind in ['stone','seal','lock']
   self.silk(at,sec,.52*vol,63,370,pan,-pan,.21)
   self.drum(at+.003,sec*.89,.71*vol,59 if stone else 77,pan*.36)
   if not stone:
    for dt in (0,.024,.062):
     self.silk(at+dt,.073,.31*vol,470,7200,pan,-pan,.17,21)
   else:
    self.ring(at+.014,sec*.90,note-12,.47*vol,-pan,'bell')
   if kind=="lock":
    # The clasp seats 62 ms after the resolved fifth event, during hitstop.
    for dt,nn,amp,pp in [(0,6,.33,-.53),(.025,3,.42,.40),(.062,12,1,0),(.090,0,.31,.2)]:
     self.ring(at+dt,sec*.59,note+nn,amp*vol,pp,'metal')
    self.drum(at+.062,sec*.65,.78*vol,98)
 def finish(self,peak,rms):
  y=self.buf
  # Early reflections only: the next beat owns its own echo and attack.
  for dt,amp in [(.024,.105),(.045,.078),(.069,.047),(.119,.029)]:
   k=round(RATE*dt)
   y[k:]+=y[:-k,::-1]*amp
  t=self.clock(self.length)
  y=sosfilt(butter(2,43,'highpass',fs=RATE,output='sos'),y,axis=0)
  y*=np.minimum(1,t*550)[:,None]*np.minimum(1,(self.length-t)*43)[:,None]
  y=np.tanh(y*(rms/max(np.mean(y*y)**.5,1e-7))/peak)*peak
  return y.astype('<f4')

def make(pack,id,name,note,kind,phrase,hits,cue,k):
 key=(1000 if pack=='solo_sound' else 2000)+id*16+k
 final=cue=="last"
 length={"open":1.083,"release":.316,"tail":.433,"last":.462}.get(cue,.226)
 p=Paint(key,length)
 side=(-1 if id%2 else 1)
 if cue=="open":
  material="flute" if kind in BLOOM else 'bell' if kind in GLASS else 'qin'
  if kind in LOW:
   p.drum(.005,.66,.64,pitch(note-12))
  else:
   p.ring(.006,.69,note-12,.43,.15*side,"qin")
  p.silk(.0,.96,.195 if kind in BLOOM else .27,120,1060,-.76*side,.68*side,.76)
  p.silk(.30,.738,.12,690,4520,.67*side,-.5*side,.82)
  spacing=.75/(len(phrase)-1)
  for j,degree in enumerate(phrase):
   at=.017+j*spacing
   pan=(j/(len(phrase)-1)-.5)*side
   p.ring(at,.47 if material=='flute' else .59,note+D[degree],.48 if j else .64,pan,material)
   if j in (0,len(phrase)-1): p.ring(at+.026,.58,note+D[degree]+7,.21,-pan,'qin')
  p.foley(kind,.22,.45,.55,note,.55*side)
  p.foley("fire" if pack=='sfx/combo' and id==0 else kind,.77,.28,.54,note+7,-.4*side)
  if pack=='sfx/combo' and id==6:
   for i in range(5):
    p.ring(.053+i*.177,.31,note+12+D[i],.39,(-1)**i*.48,'bell')
  return p.finish(.55,.136)
 if cue=="release":
  p.silk(0,.29,.46,170,2000,-.72*side,.69*side,.60,6)
  p.foley(kind,.044,.22,.73,note+7,.64*side)
  if kind not in BLOOM: p.drum(.196,.12,.4,112)
  return p.finish(.56,.158)
 if cue=="tail":
  p.ring(.002,.393,note,.42,.08*side,'bell' if kind in BLOOM or kind in GLASS else 'qin')
  p.ring(.056,.38,note+7,.26,-.28*side,'flute' if kind in BLOOM else 'bell')
  if kind not in BLOOM:
   p.silk(0,.36,.27,164,1150,-.52*side,.04,.12)
  if kind in GLASS or kind in BLOOM: p.drops(.022,.16,4,.13,note+12)
  if kind in LOW: p.drum(0,.384,.43,65,soft=True)
  return p.finish(.42,.107)
 j=k-2
 role=hits[j]
 pitch_offset=[0,2,5,7,9,12,14,17][j] if not final else (0 if role in LOW else 7)
 pan=side*[.59,-.51,.28,-.38,.46,-.4,.56,0][j] if not final else .05
 if pack=='sfx/combo' and id==1: pitch_offset=[0,2,7,0,5,9,12,0][j]
 if pack=='sfx/combo' and id==3: pitch_offset=[7,9,12,14,0][j]
 if pack=='sfx/combo' and id==2: pan=[-.63,.51,-.3,.29,.018][j]
 p.foley(role,0,length*.94,1,note+pitch_offset,pan,final)
 if role not in BLOOM:
  p.drum(0,length*.88,.69 if final else .45,64 if final else 93+.5*pitch_offset,pan*.28)
 else:
  p.ring(.056,.32,note+12,.34,.39,'bell')
 if final:
  p.ring(.021,.40,note-12,.31,-.09,'qin')
 return p.finish(.68 if final else .57,.187 if final else .149)

def render(root):
 for pack,roster in (('solo_sound',SOLO),('sfx/combo',JOINT)):
  for i,score in enumerate(roster):
   folder=root/'assets'/pack/str(i)
   folder.mkdir(parents=True,exist_ok=True)
   n=len(score[-1])
   cues=['open','release']+['hit%d'%j for j in range(1,n)]+['last','tail']
   for k,cue in enumerate(cues):
    a=make(pack,i,*score,cue,k)
    target=folder/(cue+'.ogg')
    subprocess.run(['ffmpeg','-hide_banner','-v','error','-nostdin','-y','-fflags','+bitexact',
       '-f','f32le','-ar',str(RATE),'-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','6',
       '-flags:a','+bitexact','-fflags','+bitexact','-map_metadata','-1',str(target)],check=True,input=a.tobytes())
    print(pack,i,score[0],cue,round(20*np.log10(np.abs(a).max()),2),round(10*np.log10(np.mean(a*a)),2),flush=True)

if __name__=='__main__':
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument("--output",type=Path,required=True,help="fresh staging Godot root")
 args=parser.parse_args()
 for folder in ('assets/sfx/combo','assets/solo_sound'):
  if (args.output/folder).exists(): parser.error('Use a new staging folder; will not overwrite existing audio.')
 render(args.output)
