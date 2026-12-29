"""Erzeugt alle Geraeusche und die Musik. Braucht numpy und ffmpeg.
Musik, Toene und Rauschen sind selbst berechnet, Stimmen und Wasser sind CC0-Aufnahmen (tools/aufnahmen/QUELLEN.md).
Endet ein Name auf _1, _2 ..., waehlt das Spiel zufaellig eine der Varianten."""
import numpy as np, os, wave, subprocess, glob
R=32000; HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'..','audio'); rng=np.random.default_rng(7)
def t(d): return np.arange(int(R*d))/R
def filt(x,g):
    n=len(x)+2048; X=np.fft.rfft(x,n); return np.fft.irfft(X*g(np.fft.rfftfreq(n,1/R)),n)[:len(x)]
def lp(x,f): return filt(x,lambda q:1/(1+(q/f)**4))
def hp(x,f): return filt(x,lambda q:(q/f)**4/(1+(q/f)**4))
def bp(x,a,b): return filt(x,lambda q:np.exp(-((q-(a+b)/2)/((b-a)/1.6))**2))
def noise(d): return rng.standard_normal(int(R*d))
def tone(f,d,dec,h=((1,1),(2,.25),(3,.08))):
    x=t(d); return sum(a*np.sin(2*np.pi*f*k*x)*np.exp(-x*dec*k**.7) for k,a in h)
def sweep(fs,d):
    x=t(d); f=np.interp(x/d,np.linspace(0,1,len(fs)),fs); return 2*np.pi*np.cumsum(f)/R
def mix(*parts):
    """(Startzeit, Signal, Lautstaerke) uebereinanderlegen."""
    y=np.zeros(max(int(R*a)+len(x) for a,x,_ in parts))
    for a,x,v in parts: k=int(R*a); y[k:k+len(x)]+=x*v
    return y
def rec(name,pitch=1.0,slow=1.0):
    """CC0-Aufnahme laden, Stille abschneiden, auf Spitze 1 bringen. pitch>1 = hoeher und kuerzer, slow>1 = nur laenger."""
    f=glob.glob(f'{HERE}/aufnahmen/*/{name}.ogg')[0]; a=f'aresample={R},asetrate={int(R*pitch)},aresample={R}'
    while slow>2: a+=',atempo=0.5'; slow/=2
    if slow>1: a+=f',atempo={1/slow}'
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-af',a,'-f','f32le','-'],capture_output=True,check=True).stdout,'<f4').astype(float)
    x=hp(x,70); on=np.flatnonzero(np.abs(x)>.02*np.abs(x).max()); x=x[on[0]:on[-1]+1]; return x/np.abs(x).max()
_n=noise(.5)*np.exp(-t(.5)*11); IR=lp(hp(_n,250),4200); IR/=np.sqrt((IR**2).sum())
def room(x,wet=.12):
    """Kleiner, weicher Raum, damit nichts trocken und piepsig klingt."""
    k=min(int(R*.02),len(x)//4); x=x.copy(); x[-k:]*=np.linspace(1,0,k)  # sonst knackt das Ende
    n=len(x)+len(IR); y=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(IR,n),n)*wet; y[:len(x)]+=x; return y
def loud(x):
    """Gehoerte Lautstaerke in dB: A-bewertet, lauteste 100 ms."""
    def A(q):
        q2=q*q; return 1.26*12194**2*q2*q2/((q2+20.6**2)*np.sqrt((q2+107.7**2)*(q2+737.9**2))*(q2+12194**2)+1e-9)
    y=np.append(filt(x,A)**2,np.zeros(R//10)); c=np.cumsum(y); w=R//10; return 10*np.log10((c[w:]-c[:-w]).max()/w+1e-12)
def write(n,x):
    with wave.open(f'{OUT}/{n}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes())
GAIN=3  # alles gemeinsam lauter oder leiser
def save(n,x,db,fade=.03,loop=False):
    """Auf eine gehoerte Lautstaerke bringen; Spitzen bleiben unter 0.8."""
    if not loop:
        a=min(int(R*.003),len(x)//4); b=min(int(R*fade),len(x)//2); x=x.copy(); x[:a]*=np.linspace(0,1,a); x[-b:]*=np.linspace(1,0,b)**2
    x=x*10**((db+GAIN-loud(x))/20); x*=min(1,.8/np.abs(x).max()); write(n,x)
    print(f'{n:12s} {len(x)/R:5.2f} s  {loud(x):6.1f} dB  Spitze {np.abs(x).max():.2f}')
os.makedirs(OUT,exist_ok=True)
for f in glob.glob(f'{OUT}/*.wav'): os.remove(f)

# --- Tippen und Belohnung: Holz und Glocken --------------------------------
def wood(f): return mix((0,tone(f,.22,26,((1,1),(3.9,.22),(9.2,.05))),1),(0,bp(noise(.012),900,3000)*np.exp(-t(.012)*300),.12))
for i,f in enumerate((587.3,659.3,784)): save(f'pop_{i+1}',room(wood(f),.1),-25)
BELL=((1,1),(2,.3),(3.01,.12),(5.4,.05))
save('chime',room(mix(*[(.1*i,tone(f,1.5,3.6,BELL)*np.minimum(t(1.5)*300,1),.9) for i,f in enumerate((523.25,659.25,783.99,1046.5))],(.42,tone(1318.5,1.4,3.6,BELL),.45)),.3),-20,.4)
save('lamp',mix((0,bp(noise(.02),1200,4200)*np.exp(-t(.02)*260),1),(.055,bp(noise(.02),800,2600)*np.exp(-t(.02)*260),.7),(.0,tone(180,.09,60),.35)),-29)

# --- Essen und Trinken -----------------------------------------------------
for i,n in enumerate(('eat_01','eat_02','eat_04')): save(f'munch_{i+1}',lp(rec(n,1.1),4500),-23)
def gulp(a,b,c):
    d=.24; x=t(d); g=np.sin(sweep([a,b,c],d))*np.exp(-((x-.1)/.055)**2)+.3*np.sin(2*sweep([a,b,c],d))*np.exp(-((x-.11)/.04)**2)
    suck=bp(noise(.12),1100,2600)*np.sin(np.pi*t(.12)/.12)**2/3
    return room(mix((0,suck,.16),(.07,g,1)),.08)
for i,v in enumerate(((300,190,420),(280,180,380),(320,205,460))): save(f'gulp_{i+1}',gulp(*v),-25)

# --- Stimmen ---------------------------------------------------------------
# Karamell: echter Chihuahua-Welpe und ein Dackel, etwas tiefer und weicher.
for i,(n,p) in enumerate((('welpe_a',.92),('welpe_b',.95),('welpe_c',1.0),('dackel',1.2))): save(f'yip_{i+1}',room(lp(rec(n,p),5000),.1),-23)
fiep=rec('welpe_fiep',.62,2.0); d=len(fiep)/R
save('yawn_dog',room(lp(mix((0,fiep*np.sin(np.pi*np.linspace(0,1,len(fiep)))**.6,1),(0,bp(noise(d),500,2200)*np.sin(np.pi*t(d)/d)/3,.25)),3000),.15),-28,.2)
# Kaetzchen: echte Katze, etwas hoeher; Schnurren ist berechnet.
for i,(n,p) in enumerate((('miau_a',1.12),('miau_b',1.05),('miau_c',1.1),('miau_d',1.15))): save(f'meow_{i+1}',room(lp(rec(n,p),6000),.1),-24,.08)
gm=rec('miau_gaehn',.8,1.7); save('yawn_cat',room(lp(gm*np.sin(np.pi*np.linspace(.03,1,len(gm)))**.8,2600),.15),-28,.2)
x=t(2.4); atem=.55+.45*np.sin(2*np.pi*x/1.2-np.pi/2)
save('purr',lp(hp((lp(noise(2.4),420)+.25*np.sin(2*np.pi*52*x))*(np.maximum(0,np.sin(2*np.pi*26*x))**1.5)*atem,90),900),-32,.3)
# Haeschen: Hasen sind leise. Schnueffeln und ein zartes, berechnetes Fiepen.
def mup(a,b,c,d=.11):
    p=sweep([a,b,c],d); x=t(d)/d; return (np.sin(p)+.28*np.sin(2*p)+.1*np.sin(3*p))*np.sin(np.pi*x**.7)**1.4
def schnuff(d=.055): return bp(noise(d),1300,3600)*np.sin(np.pi*t(d)/d)**2/3
save('hase_1',room(mix((0,schnuff(),.3),(.1,schnuff(),.35),(.2,schnuff(),.3),(.32,mup(1150,1500,1250),1),(.47,mup(1250,1650,1400),.9)),.14),-26)
save('hase_2',room(mix((0,mup(1300,1700,1350),1),(.2,schnuff(),.35),(.29,schnuff(),.3)),.14),-26)
save('hase_3',room(mix((0,schnuff(),.35),(.09,schnuff(),.35),(.22,mup(1000,1350,1500,.16),1)),.14),-26)
save('yawn_bunny',room(mix((0,mup(900,1300,760,.75),.8),(0,schnuff(.7),.2)),.18),-30,.2)
# Eselbaby: ein kleines, weiches I-Aah, ganz berechnet (Stimmlippen-Obertoene mit Vokalfaerbung).
def vokal(f0,d,F,rau=.0,hauch=.03):
    """f0: Tonhoehenverlauf, F: Verlauf der Vokalfaerbung als Liste von (Formanten in Hz)."""
    x=t(d); u=x/d; ip=lambda v:np.interp(u,np.linspace(0,1,len(v)),v); ph=2*np.pi*np.cumsum(ip(f0)*(1+.012*np.sin(2*np.pi*5.5*x)))/R; f=ip(f0); y=np.zeros(len(x))
    for k in range(1,24):
        q=f*k; g=sum(w/(1+((q-ip([p[j] for p in F]))/b)**2) for j,(w,b) in enumerate(((1,150),(.5,220),(.22,320)))); y+=np.sin(k*ph)*(g+.02)/k**.55*(q<7000)
    y*=1-rau*(.5+.5*np.sin(2*np.pi*31*x)); return y+hauch*np.abs(y).max()*bp(noise(d),900,3200)
huelle=lambda y,a=.12,b=.35:y*np.minimum(1,np.linspace(0,1,len(y))/a)**.8*np.minimum(1,np.linspace(1,0,len(y))/b)**1.2
IH=(430,2500,3300); AH=(1000,1500,3100); MH=(330,1100,2500)
def iah(h=1.,d=1.): return mix((0,huelle(vokal([500*h,610*h,590*h],.24*d,[IH,IH],.1,.12)),.62),(.25*d,huelle(vokal([400*h,385*h,300*h],.52*d,[(700,1700,3100),AH,(800,1300,2900)],.3),.08,.5),1))
save('esel_1',room(lp(iah(),4800),.14),-25,.1)
save('esel_2',room(lp(mix((0,iah(1.08,.8),1),(.68,iah(1.02,.9),.85)),4800),.14),-25,.1)
save('esel_3',room(lp(huelle(vokal([300,345,320,290],.62,[MH,(450,1200,2600),MH]),.1,.4)*(.6+.4*np.sin(2*np.pi*13*t(.62))),2600),.14),-27,.1)
save('yawn_donkey',room(lp(huelle(vokal([330,430,390,250],1.5,[MH,AH,AH,(500,1100,2600)],.12,.08),.3,.5),2600),.16),-29,.25)
# Schafbaby: ein helles, weiches Maeh mit dem typischen Zittern, ganz berechnet.
def maeh(h=1.,d=.75,tief=.42):
    AE=[(420,1200,2700),(760,1750,2750),(720,1700,2700),(620,1600,2600)]
    y=vokal([430*h,520*h,505*h,470*h,410*h],d,AE,0,.05); x=t(d); u=x/d
    zit=1-tief*np.clip((u-.16)/.15,0,1)*(.5+.5*np.sin(2*np.pi*8.5*x)); return huelle(y*zit,.1,.35)
save('schaf_1',room(lp(maeh(),5200),.14),-25,.1)
save('schaf_2',room(lp(mix((0,maeh(1.08,.42),1),(.5,maeh(1.02,.7),.9)),5200),.14),-25,.1)
save('schaf_3',room(lp(maeh(.92,.55,.3),3200),.14),-27,.1)
save('yawn_lamb',room(lp(huelle(vokal([380,500,450,300],1.4,[(420,1200,2700),(850,1500,2800),(850,1450,2800),(500,1100,2600)],.05,.08),.3,.5),2800),.16),-29,.25)
# Babys: echtes Kinderlachen, leicht hoeher, und eine echte Babystimme. Nichts davon klingt nach Hund.
for i,(n,p) in enumerate((('lachen_a',1.08),('lachen_b',1.2),('lachen_c',1.12),('lachen_d',1.18))): save(f'giggle_{i+1}',room(lp(rec(n,p),6000),.1),-22,.08)
aah=rec('baby_aah',.95,1.35); save('yawn',room(lp(aah*np.sin(np.pi*np.linspace(.03,1,len(aah)))**.8,1900),.15),-28,.25)
mm=rec('baby_mm',.9,1.4); save('mmh',room(lp(mm*np.sin(np.pi*np.linspace(.03,1,len(mm)))**.8,900),.15),-28,.15)
def breath(d,a,b): return bp(noise(d),a,b)*np.sin(np.pi*t(d)/d)**2
save('snore',room(mix((0,breath(.75,350,900),.7),(.85,breath(.95,250,650),1)),.1),-36,.2)

# --- Wasser und Pflege -----------------------------------------------------
for i,n in enumerate(('splash_02','splash_04','splash_11')): save(f'splash_{i+1}',room(lp(rec(n),5500),.12),-23,.12)
def endless(x,over=.4):
    k=int(R*over); r=np.linspace(0,np.pi/2,k); y=x[k:].copy(); y[-k:]=y[-k:]*np.cos(r)+x[:k]*np.sin(r); return y
rain=rec('loop_rain'); wat=rec('loop_water_02'); k=min(len(rain),len(wat)); r=lambda x:x[:k]/np.sqrt((x[:k]**2).mean())
save('shower',endless(lp(r(rain)*.8+r(wat)*.5,4500)),-30,loop=True)
for i,(n,p) in enumerate((('burble_01',1.15),('burble_02',1.1),('burble_01',1.35))):
    x=rec(n,p)[:int(R*.42)]; save(f'scrub_{i+1}',lp(hp(x,300),4200)*np.sin(np.pi*np.linspace(.05,1,len(x)))**.7,-29,.08)
for i,p in enumerate((1.0,1.18,.86)): save(f'plop_{i+1}',room(mix((0,rec('bubble_02',1.25*p),1),(0,rec('plop_01',1.1*p),.35)),.08),-24)
def stroke(d,a,b):
    x=t(d); grain=lp(np.abs(noise(d)),140); return bp(noise(d),a,b)*grain/grain.max()*np.sin(np.pi*(x/d)**.7)**1.6
for i,v in enumerate(((.34,1400,3800),(.38,1200,3400),(.3,1600,4200))): save(f'brush_{i+1}',stroke(*v),-31)
flap=sum(np.roll(np.exp(-((t(1.0)-.09)/.018)**2),int(R*.072*i))*(1-abs(i-5)/8) for i in range(11))
save('shake',room(mix((0,bp(noise(1.0),180,1100)*flap,1),(.1,rec('splash_14'),.12),(.45,rec('splash_14',1.2),.1)),.1),-26,.15)
save('decke',lp(hp(mix((0,stroke(.38,500,2400),1),(.2,stroke(.3,400,1800),.7)),200),3000),-31,.1)

# --- Spielplatz ------------------------------------------------------------
# Klangspiel: ganze C-Dur-Tonleiter von C bis C, damit sich Kinderlieder spielen lassen.
for i,f in enumerate((523.25,587.33,659.25,698.46,783.99,880.0,987.77,1046.5)):
    save(f'ton{i+1}',room(mix((0,tone(f,1.3,5.5,((1,1),(3.0,.16),(5.8,.05)))*np.minimum(t(1.3)*500,1),1),(0,wood(f)*.5,.5)),.2),-22,.3)
save('wusch',lp(hp(noise(.6)*np.sin(np.pi*(t(.6)/.6)**.8)**2,250),1500),-32,.15)
save('busch',lp(hp(mix((0,stroke(.3,1200,4200),1),(.16,stroke(.34,1000,3800),.8)),500),5000),-29,.1)

# --- Ball und Herz ---------------------------------------------------------
def ball(a,b): return mix((0,np.sin(sweep([a,b,b*.86,b*.95],.3))*np.exp(-t(.3)*12),1),(0,np.sin(2*sweep([a,b,b*.86,b*.95],.3))*np.exp(-t(.3)*18),.22),(0,lp(noise(.03),900)*np.exp(-t(.03)*150),.25))
for i,v in enumerate(((170,360),(185,400))): save(f'boing_{i+1}',room(ball(*v),.1),-25)
x=t(.8); lub=lambda c,f: np.where(x>c,np.sin(2*np.pi*f*(x-c))*np.exp(-np.maximum(x-c,0)*20)*np.minimum((x-c)*120,1),0)
save('heart',lub(.02,95)+.8*lub(.26,115)+.45*lub(.02,190)+.4*lub(.26,230)+.12*lub(.02,380)+.1*lub(.26,460),-30)

# Musik: eigene, ruhige Spieluhr-Melodie, 16 Takte im 3/4-Takt, nahtlose Schleife
beat=60/92; bars=16; N=int(R*beat*3*bars); m=np.zeros(N)
def add(f,b,v,dec,d=2.4,h=((1,1),(2,.18),(4,.07))):
    s=tone(f,d,dec,h)*v; k=np.minimum(np.arange(len(s))/80,1); i=(int(R*b*beat)+np.arange(len(s)))%N; np.add.at(m,i,s*k)
def hz(n): return 440*2**((n-69)/12)
ch={'C':(48,55,64),'F':(41,57,60),'G':(43,55,59),'a':(45,57,60),'d':(50,57,65),'e':(52,55,59)}
prog='C a F G C a d G F C d a F G C C'.split()
mel=[[76,None,79],[72,None,None],[77,76,72],[74,None,None],[76,None,79],[81,None,79],[77,None,74],[79,None,None],
     [81,None,77],[79,None,76],[77,76,74],[76,None,72],[69,72,77],[74,None,71],[72,None,None],[None,None,None]]
for b,(c,l) in enumerate(zip(prog,mel)):
    a=ch[c]; add(hz(a[0]),b*3,.30,1.6,3,((1,1),(2,.2)))
    for j in (1,2):
        for n in a[1:]: add(hz(n),b*3+j,.10,3)
    for j,n in enumerate(l):
        if n: add(hz(n),b*3+j,.34,2.4)
write('music',m/np.abs(m).max()*.4)
subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'{OUT}/music.wav','-c:a','libvorbis','-q:a','4',f'{OUT}/music.ogg'],check=True); os.remove(f'{OUT}/music.wav')
