"""Build two short wildlife samples from USFWS public domain recordings."""
import hashlib, io, pathlib, subprocess
import numpy as np
import soundfile as sf

for name, out, seconds in [('Alligatorbellow1.ogg','bellow',1.45),('Loons.ogg','loon',1.15)]:
    md = hashlib.md5(name.encode()).hexdigest()
    url = f'https://upload.wikimedia.org/wikipedia/commons/{md[0]}/{md[:2]}/{name}'
    raw = subprocess.check_output(['curl','-fsSL','--retry','3','--max-time','35','-A','AmberNest/0.2 (https://github.com/RadoKopacha/Apex-Pack-Tactics)',url])
    x, rate = sf.read(io.BytesIO(raw),always_2d=True)
    x = x.mean(axis=1)
    x -= x.mean()
    n = int(seconds*rate)
    assert len(x)>n
    start = max(range(0,len(x)-n,rate//30),key=lambda j: np.mean(x[j:j+n]**2))
    sample=x[start:start+n].copy()
    fade=rate//12
    sample[:fade]*=np.linspace(0,1,fade)
    sample[-fade:]*=np.linspace(1,0,fade)
    sample*=.84/max(abs(sample))
    assert np.isfinite(sample).all() and np.std(sample)>.015
    sf.write('game/'+out+'.wav',sample,rate,subtype='PCM_16')
    print('CALL_OK',name,len(sample),rate)
