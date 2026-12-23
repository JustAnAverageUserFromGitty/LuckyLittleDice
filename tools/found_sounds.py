"""Recordings the user found on Freesound (22 Dec 2026), CC0 1.0, checked on their pages:
  703427  "2023-09-23-greenwich-park-003.wav" by ilmari_freesound   https://freesound.org/people/ilmari_freesound/sounds/703427/
  844763  "monster scream 1" by nincamindza07                       https://freesound.org/people/nincamindza07/sounds/844763/
  570599  "Foley_Natural_Wood_Bed_Creaks_Mono.wav" by Nox_Sound     https://freesound.org/people/Nox_Sound/sounds/570599/
  325278  "Chair scrape.wav" by deleted_user_2104797                https://freesound.org/people/deleted_user_2104797/sounds/325278/
and one on Pixabay, under the Pixabay Content License: allowed in a game, not allowed to be passed on by itself. So it is only ever
heard through a wall, mixed with the user's own vent, and the original is not in Git:
  kunal_acharjee  "People talking from Distant"                     https://pixabay.com/sound-effects/people-people-talking-from-distant-271396/
python -I tools/found_sounds.py FOLDER_WITH_ALL RAW_FOLDER [GAME_AUDIO_FOLDER]      The originals are too big for Git (144 MB)."""
import os,sys,glob
SRC=sys.argv.pop(1)
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'real_takes.py'),encoding='utf8').read().split('# ------------------------------------------------ his v')[0])
def other(number):
    c=av.open(glob.glob(f'{SRC}/{number}*')[0]); rs=av.AudioResampler('flt','mono',R)
    return np.concatenate([r.to_ndarray().ravel() for f in c.decode(audio=0) for r in rs.resample(f)]).astype(np.float64)
even=lambda x:x/(np.sqrt((x**2).mean())+1e-9)
# The air of a real park, under the birds of the street. 34 to 64 s: no aeroplane in it. The town's own rumble goes.
save('scopo/park',level(ring(band(other(703427)[34*R:64*R],210,9000),2.),-28.,-9.))
# The man who runs: the user's own scream in front, this one behind it and later, so that it is one throat and not a sample.
m=band(other(844763),120,9500); own=band(take('Pull the line + scream'),90,7500); mine=cut(own,5.36,8.5,.006,.4)
def both(name,a,secs,rate,late,much,own_rate):
    n=int(secs*R); y=np.zeros(n)
    u=speed(mine,own_rate)[:n]; y[:len(u)]+=even(u)*np.linspace(1,.7,len(u))
    v=even(speed(cut(m,a,a+secs*rate+.1,.05,.3),rate))[:n-int(late*R)]; y[int(late*R):int(late*R)+len(v)]+=v*much
    t=np.arange(n)/R; save(name,level(hall(y*np.clip((secs-t)/.45,0,1)**1.2,.5,.12,4200)[:n],-6.4,-1.))
both('scopo/scream2',.0,2.3,.86,.10,.75,1.06)
both('scopo/scream3',2.05,2.6,.74,.16,.95,.88)
both('scopo/screech3',4.9,1.9,1.12,.04,1.05,1.32)
# A wooden bed under somebody's weight, eight more next to the six that were there (foley/bed0-5, roisin.gleeson).
bed=band(other(570599),45,14000)
for i,(a,e) in enumerate([(1.65,2.95),(6.85,8.5),(9.25,10.5),(24.55,26.3),(51.55,53.6),(59.25,60.9),(61.65,64.0),(69.15,71.3)]):save(f'foley/bed{6+i}',level(cut(bed,a,e,.012,.14),-31.,-3.),44100)
# A chair pushed back on a hard floor.
chair=band(other(325278),60,13000)
for i,(a,e) in enumerate([(9.85,11.6),(13.55,14.7),(18.35,19.5),(20.75,21.8),(26.25,27.6)]):save(f'place/chair{i}',peak(hall(cut(chair,a,e,.01,.2),.7,.16,3200),-3.),32000)
save('ambience/real_scrape',peak(cut(chair,23.2,24.9,.01,.2),-4.),22050)
# People in the next room. Only the voices' lower half comes through a wall, and nobody can be understood.
talk=band(other('kunal'),130,620,.5)[int(.6*R):int(22.4*R)]; vent=band(take('Vents again'),45,500)[int(.5*R):]
vent=np.concatenate([vent,vent])[:len(talk)]
save('place/nextdoor',level(ring(hall(even(talk)+.30*even(vent),.6,.3,700)[:len(talk)],2.),-24.,-6.))
