# What three great horror games do, and where ours was weak

Asked for by the user on 25 December 2026: "make notes of how they cook and implement them where they are weak or just don't hit and learn from these great horror games". Read: Silent Hill 2 (and its remake), Alien: Isolation, Resident Evil 7. Everything here is what makers and reviewers said, in our own words, with the pages below each part. What we do with it stands under "For us".

## The short version

| | How it frightens | How the scare is set up | Where it stops working |
|---|---|---|---|
| **Silent Hill 2** | You see a person first, and then something about them is wrong | The radio crackles before anything is there. Silence on purpose. Fog, dark and grain hide the rest | Too many of the same, easy fights, things seen too clearly, too long |
| **Alien: Isolation** | One creature that is really looking for you | You hear it in the ceiling long before you see it. Nothing jumps on a timetable | It goes on too long, and some found it unfair |
| **Resident Evil 7** | You believe the house, so you believe who lives in it | You sit at their table first. Later you run from them through the same rooms | After the house: waves of the same black monsters, and a gun that ends the fear |

**All three agree on this:** the place and the body have to be believed first. Then it is enough to show very little.

## Alien: Isolation

- An early version had grey boxes and full light. The same creature with the same mind left the team cold. With light, sound and effects they jumped.
- They threw out jumps on a fixed cue: a player learns them, and they feel cheap.
- The creature is never told exactly where the player is. A second, hidden mind sends it closer or away, and takes it away when the fear has been at its top for a while.
- Everything the player does costs something: looking at the tracker, opening a door, making light.
- It is heavy, tall and slow, and low and fast when it runs. Many parts of its body move on their own.
- **Weak:** the length. After a dozen hours the same fear is work.

**For us:** a pursuer is heard before he is seen (F065 knocks, F013 the frames of the panes ring behind him). No scare comes on a clock if the player looks elsewhere (`shock.seen()`). After a hit there is quiet. No fear is longer than about eight minutes.

[Creative Assembly on the creature](https://blog.playstation.com/archive/2014/10/07/creative-assembly-brought-iconic-monster-life-alien-isolation) · [A tiger in the office](https://mcvuk.com/business-news/a-tiger-in-the-office-how-alien-isolations-xenomorph-took-shape/) · [The perfect organism](https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation) · [Interview on the alien's mind](https://www.pcgamesn.com/interview-creative-assembly-alien-isolations-terrifying-alien-ai) · [Bringing fear](https://www.gamedeveloper.com/design/how-creative-assembly-brought-fear-to-i-alien-isolation-i-) · [Sound and picture](https://www.pcgamer.com/alien-isolation-is-still-a-terrifying-audiovisual-masterpiece) · [Way too long](https://www.pcgamer.com/games/horror/alien-isolation-is-way-too-long-because-its-xenomorph-got-way-too-smart-at-the-time-it-didnt-seem-that-long)

## Resident Evil 7

- More than half of what one sees was photographed from real things: clothes, rooms, food, faces. Real people were made up and scanned, teeth included.
- The dirt tells who lives there before anybody comes in. The fear is ready before the man is.
- The first real meeting is a dinner: everybody sits, nobody may leave. He is close for a long time before he does anything.
- Seen through one's own eyes, everything that comes near comes near *me*.
- The rhythm is: something frightening, a way out, a moment of air, and then something worse.
- **Weak:** the last third leaves the house. The same black monsters come in groups, and the player has the weapons for them.

**For us:** scanned cloth and photographed skin instead of drawn ones (this round). Let him come close and do nothing first: the full theatre leans over before one of them moves. Never the same figure in a group that only attacks.

[Photogrammetry at Capcom](https://killscreen.com/capcom-using-photogrammetry-creat) · [Photogrammetry for VR](https://80.lv/articles/resident-evil-7-the-use-of-photogrammetry-for-vr/) · [The dirty house](https://www.pcgamer.com/uk/how-a-dirty-house-turns-resident-evil-7s-jack-baker-in-a-true-monster/) · [Teeth](https://kotaku.com/heres-why-resident-evil-7-characters-have-such-great-te-1792304524) · [The producer](https://kotaku.com/resident-evil-7-producer-explains-how-they-made-the-gam-1792352309) · [Looking back](https://horrorobsessive.com/2022/03/12/resident-evil-7-revisited-an-almost-perfect-survival-horror/) · [A review that names the weak part](https://www.thecrimson.com/article/2017/2/25/residentevil_7/)

## Silent Hill 2

- The outline is a person. Then the angle of a limb or a way of walking is wrong, and the eye can't put it right.
- Faces are hidden, covered or missing. What is hidden is filled in by whoever looks.
- Light like in an old painting: one lamp, everything else black. The torch makes shadows that grow.
- The radio crackles when something is near. The warning is worse than the thing.
- Pyramid Head is slow and does his work. He is frightening because of what he seems to mean.
- **Weak:** the remake takes about twenty hours, and fear does not last that long. Many enemies at once, plenty to shoot with. In better light one sees too much.

**For us:** the bed cover (F065) is a person first; the eye finds the missing eyes afterwards. The full house (F094) is dark until the light comes back from one side.

[Why the monsters work](https://www.pcgamer.com/uk/why-i-love-the-monsters-of-silent-hill-2) · [Masahiro Ito](https://spilled.gg/how-masahiro-ito-created-silent-hill-2s-most-iconic-monsters) · [Pyramid Head](https://en.wikipedia.org/wiki/Pyramid_Head) · [Silent Hill 2](https://en.wikipedia.org/wiki/Silent_Hill_2) · Reviews of the remake: [PCGamesN](https://www.pcgamesn.com/silent-hill-2/remake-review), [CGMagazine](https://www.cgmagonline.com/review/silent-hill-2-remake-ps5-review/), [Fangoria](https://www.fangoria.com/silent-hill-2-remake-review/)

## Where ours was weak

The user: "good concept but they don't look real". Looked at next to these three, the reasons were easy to name.

| What was wrong | What it is now |
|---|---|
| Bodies and clothes were drawn from formulas. A jumper sat on a chest like paint, without one fold | The clothes of twelve people were hung on their bodies as real cloth, a little too large, and fell the way they wanted (`tools/build_folds.py`) |
| Cloth was noise in one colour | Scanned cotton, linen, denim and wool |
| Skin was one tone with stains drawn on it, so a head looked like plaster | Photographed skin with pores, veins and red places |
| **Mirrors (F095):** a doll with a drawn face and shoulders like cushions | A sculpted head with a photographed face, a roll-neck that hangs, the same skeleton and hands (`tools/build_father.py`). It is the father in every mirror and in June's room |
| **Sounds (F065):** a sheet that stood away from the body like cardboard | The cover was simulated on a walking, bending and rushing body, frame by frame. It is sucked in where a mouth is |
| **Being afraid (F094):** the last face was lit flat from the front | The lamp is behind them, and what the floor gives back finds only the bones |
| **Heights (F013):** a man in a vest who climbs. Someone in a room about falling is somebody else's fear | Nobody. A bridge of glass that does what glass does |

**Rules from this, for every new figure:**
1. A person first. What is wrong comes second and is one thing.
2. Real cloth, real skin, or in the dark.
3. One lamp, and never from where the player stands.
4. Heard before seen, close before fast.
5. Once. The second time it is known.

## The glass bridge: what is real

- **East Taihang:** sensors and screens make the glass seem to crack under the visitors. A guide went down on his hands and knees.
- **Zhangjiajie**, 430 m long, opened in 2016: people were invited to hit it with sledgehammers. Only the top layer broke.
- **Longjing**, May 2021: a storm of about 150 km/h blew panes out of the floor. One visitor held on to the rail, a hundred metres up.
- **Fear of heights in the body:** one sways more, the muscles go stiff, one freezes. Something near that stands still helps.

**What we made of it.** The crack that is only a show comes first and is nearly funny. So nobody believes the next one. His work is to look down, and there the ground goes away from him while nothing near him moves; the rail, or looking up, brings it back. That is another trick than the zoom of the depths (F014), as the user wanted. The steps behind him in the mist are no steps. And a man who signs that a bridge is safe should not find his own name on the sheet eleven times.

[Cracks that are a show](https://www.sbs.com.au/news/article/glass-walkway-cracks-under-tourists-feet-in-china/dl70mijcm) · [The sledgehammer](https://www.foxnews.com/travel/chinas-glass-bridge-can-withstand-a-sledgehammer-blow.print) · [Longjing, 2021](https://www.nbcnews.com/news/asia/man-left-clinging-shattered-glass-bridge-northern-china-n1266907) · [Longjing, second source](https://globalnews.ca/news/7848048/glass-bridge-shatters-china-tourist) · Heights and the body: [1](https://pubmed.ncbi.nlm.nih.gov/32444982/), [2](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3966255/)
