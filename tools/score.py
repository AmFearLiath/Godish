"""Original score and foley. Python 3 + NumPy."""
import numpy as np
import wave
from pathlib import Path
out=Path(__file__).resolve().parents[1]/"game/assets"
sr=22050
rng=np.random.default_rng(42)
def save(name,mix):
    with wave.open(str(out/(name+'.wav')),'wb') as f:
        f.setparams((1,2,sr,0,'NONE',''))
        f.writeframes((np.tanh(mix)*30100).astype('<i2').tobytes())

def note(mix,at,midi,dur,vol,bend=0,attack=.011):
    t=np.arange(int(sr*dur))/sr
    x=t*2*np.pi*440*2**((midi-69)/12)*(1+bend*t)
    env=(1-np.exp(-t/attack))*np.exp(-t*4/dur)*np.minimum(1,(dur-t)*15)
    a=env*(np.sin(x)+.36*np.sin(2.002*x)+.13*np.sin(3.01*x)+.09*np.sin(5.1*x)*np.exp(-9*t))
    for delay,k in [(0,1),(.247,.17),(.51,.08)]:
        mix[(np.arange(len(t))+int((at+delay)*sr))%len(mix)]+=a*k*vol

mix=np.zeros(sr*48)
for j,root in enumerate([50,45,47,43,50,45,40,43,47,43,50,45,43,40,45,50]):
    note(mix,j*3,root-12,4,.102,attack=.14)
    for i,interval in enumerate([0,7,12,16 if root in [43,45,50] else 15,21,19]):
        if i==4 and j%2: continue
        note(mix,j*3+i*.49,root+interval,2.4,.064,attack=.028)
    for i,m in enumerate([[74,78,81],[83,0,81],[78,76,74],[71,0,69],[74,76,78],[73,0,69],[71,74,76],[67,0,0]][j%8]):
        if m: note(mix,j*3+i*.75,m-(12 if j>7 else 0),2,.072,attack=.082)
noise=np.convolve(rng.normal(size=len(mix)),np.ones(55)/55,'same')
mix+=noise*(.035+.026*np.sin(np.arange(len(mix))*2*np.pi/(sr*8)))
save('tide',mix)
for name,notes in dict(pick=[76,83],grow=[69,73,76,83],quake=[43,38,31],earth=[46,52],laugh=[78,80,87],bell=[74,81,86,90],build=[54,61,66],no=[49,48]).items():
    mix=np.zeros(sr*2)
    for i,m in enumerate(notes):
        note(mix,.105*i,m,.32 if name=='laugh' else .94,.24,.63 if name=='laugh' else -.19 if m<55 else 0)
    if name in ['earth','quake','build']:
        mix+=np.convolve(rng.normal(size=len(mix)),np.ones(13)/13,'same')*.36*np.exp(-np.arange(len(mix))/sr*7)
    save(name,mix)

# Circular filtered noise beds for a continuous offshore gale.
t=np.arange(12*sr)/sr
def surf(width):
    raw=rng.normal(size=len(t))
    return np.convolve(np.r_[raw[1-width:],raw],np.ones(width)/width,'valid')
swell=.73+.18*np.sin(t*np.pi/3)+.09*np.sin(t*np.pi*7/6)
save('gale',(surf(91)*.96+surf(26)*.23+surf(4)*.053)*swell+surf(7)*.035)
mix=np.zeros(4*sr)
for start,key in [(0,38),(.12,45),(1.21,50)]:
    note(mix,start,key,2.1,.23,attack=.13)
save('horn',mix)
