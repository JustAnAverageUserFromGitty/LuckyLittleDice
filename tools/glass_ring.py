# A wet finger on the edge of a glass: four partials of a wine glass, each beating slowly against its twin.
import numpy as np,wave,sys
sr=44100;T=8.0;t=np.arange(int(sr*T))/sr
rng=np.random.default_rng(5)
def per(f):return round(f*T)/T
x=np.zeros_like(t)
for f,a in [(587,1.),(1361,.42),(2489,.20),(3890,.09)]:
    for d,b in [(0,1.),(per(1.25)if f<1000 else per(2.0),.55)]:
        x+=a*b*np.sin(2*np.pi*per(f+d)*t+rng.uniform(0,6.28)+.5*np.sin(2*np.pi*per(.25)*t))
slip=1+.32*np.sin(2*np.pi*per(.75)*t)+.18*np.sin(2*np.pi*per(1.625)*t+1.)
n=np.fft.irfft(np.fft.rfft(rng.normal(size=t.size))*np.exp(-((np.fft.rfftfreq(t.size,1/sr)-1361)/420.)**2),t.size)
x=x*slip+n/np.abs(n).max()*.30
x=x/np.abs(x).max()*.5
w=wave.open(sys.argv[1],'wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(sr);w.writeframes((x*32767).astype('<i2').tobytes());w.close()
