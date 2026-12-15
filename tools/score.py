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
# Small resonant bodies, felt and paper. Keep the score's random stream independent.
def foley():
    rng = np.random.default_rng(907)
    def render(key, duration, knocks=(), brushes=(), tones=()):
        t = np.arange(round(sr*duration))/sr
        mix = np.zeros_like(t)
        for start, pitch, decay, gain in knocks:
            x = np.maximum(0, t-start)
            for ratio, level, damp in [(1,.69,1), (2.31,.34,1.3), (3.77,.16,2), (6.28,.07,3)]:
                phase = 2*np.pi*pitch*ratio*x*(1+.04*np.exp(-x/.008))
                mix += gain*level*np.sin(phase)*(1-np.exp(-x/.0016))*np.exp(-damp*x/decay)
        for start, length, width, gain in brushes:
            noise = rng.normal(size=t.size)
            def low(w):
                return np.convolve(noise, np.hanning(w)/np.hanning(w).sum(), 'same')
            rustle = (low(width)-low(4*width))*np.sqrt(width)
            pos = np.clip((t-start)/length, 0, 1)
            mix += gain*rustle*np.sin(np.pi*pos)**1.4*(1-pos)**2
        for start, pitch, decay, gain in tones:
            x = np.maximum(0, t-start)
            mix += gain*np.sin(2*np.pi*pitch*x)*(1-np.exp(-80*x))*np.exp(-x/decay)
        mix *= np.clip((duration-t)/.014,0,1)
        save(key, mix)

    for i, freq in enumerate((293,314,279)):
        render('menu'+str(i), .104, [(0,freq,.016,.32),(.007,151,.018,.14)], [(0,.032,11,.067)])
    render('open', .23, [(.012,230,.029,.19)], [(0,.21,15,.10),(.056,.136,9,.04)])
    render('close', .19, [(.067,168,.024,.22)], [(0,.151,21,.11)])
    render('pick', .16, [(0,337,.023,.34),(.023,506,.017,.19)], [(0,.095,14,.08)])
    render('drop', .21, [(0,212,.028,.41),(.041,166,.024,.18)], [(0,.107,20,.14)])
    render('build', .39, [(0,175,.037,.39),(.13,245,.043,.47)], [(0,.137,18,.15),(.13,.15,9,.084)])
    render('earth', .245, [(0,104,.04,.32)], [(0,.20,45,.4),(.02,.18,12,.065),(.066,.14,28,.12)])
    render('no', .24, [(0,180,.024,.31),(.072,133,.032,.24)], [(0,.14,26,.1)])
    render('quake', 1.15, [(0,63,.18,.7),(.086,81,.13,.36)], [(0,1.,68,.48),(.08,.52,14,.15)])
    render('grow', .67, [(0,331,.041,.19)], [(0,.45,18,.083)], [(0,440,.124,.15),(.07,659,.102,.093)])
    render('laugh', .4, [(0,320,.048,.29),(.098,392,.034,.25),(.171,296,.026,.18)])
    render('bell', 1.32, [(0,293,.052,.23)], tones=[(0,587,.31,.173),(.094,880,.249,.12),(.168,1175,.18,.058)])

foley()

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
