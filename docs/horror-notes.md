# Horror design notes: cute dice roguelike → psychological horror

> **THE RULE (from you, 2026-12-14):** every ending, and the gameplay itself, should leave the player **scared of leaving, or paranoid**. Check every new feature against this: does it make closing the game feel worse, or make them doubt what they saw?

> **THE ARC (from you, 2026-12-14):** the stages every player walks through, in order, speeding up:
> **1 omg so cute → 2 I love them → 3 is that a bug? → 4 huh... again? → 5 ok, it's not a bug → 6 what is going on? → 7 wait... is this my fault? → 8 I feel uncomfortable → 9 I can't stop / I'm scared to leave → 10 I am scared, help → 11 (after closing) did that really happen?**
> The *intensity* and the *speed of change between stages* ramp up exponentially. Scare frequency doesn't: every stage keeps its calm valleys, and a calm moment in stage 9 should feel worse than one in stage 2. Nothing from a later stage may show up in an earlier one. Plan: Part 2m.

Working notes for the game. Written 2026-12-13.

## The brief (from you)
- Endless, run-based, Balatro-*like* structure (not a copy): no story mode to finish.
- Cute on the surface, psychological horror underneath.
- No cheap or expected horror. Jumpscares are allowed only rarely, never as the engine.
- It should explore a fear players haven't really experienced in a game before.
- Engine: Godot (recommended) or Unity, still to decide.

---

## Part 1: What makes horror work (theory, condensed)

| Idea | Source | What it means for us |
|---|---|---|
| **Uncertainty** about whether something is alive or aware | Jentsch, 1906 | Never confirm whether the host is "real", aware, or a script. |
| **The familiar made strange** | Freud, "The Uncanny", 1919 | Our cute UI *is* the familiar thing. Corrupt it a little; don't replace it. |
| **Fear of the unknown** | Lovecraft, 1927 | Never fully explain. Leave the last piece missing. |
| **Almost-human is worse than inhuman** | Mori, Uncanny Valley, 1970 | The host should be 95% charming. The 5% is the horror. |
| **Weird** = something present that shouldn't be. **Eerie** = something absent that should be there, or a presence where there should be none | Fisher, *The Weird and the Eerie* | Most games do "weird" (a monster appears). We lean on **eerie**: things quietly missing. |
| **Abjection**: the boundary between self and other breaking down | Kristeva | The line between the player and the game blurs (it knows you, it copies you). |
| **Dread beats shock.** Startles fade in seconds; doubt lingers | Clasen, *Why Horror Seduces*; Recreational Fear Lab | Build anticipation and doubt. Showing the thing kills the fear. |
| **Repetition kills fear** | Clasen; reviews of *World of Horror* (fear fades over many runs) | Our biggest risk as a roguelike. Fix: the horror must **escalate permanently** across runs, never reset or reshuffle. |

### Rules we follow
1. **Never show the monster.** If there is one, it's implied.
2. **Corrupt, don't replace.** Every scary thing is a normal cute thing gone slightly wrong.
3. **Change slowly, keep it permanent.** Things that change across runs stay changed.
4. **The player must doubt themselves.** "Was that always there? Did I misread that?"
5. **The mechanics are the horror.** Rules, scoring and upgrades carry the dread, not just text and visuals.
6. **No more than one big moment per hour of play.** Silence and normality make the strange stand out.
7. **Never explain everything.** Players should finish with theories, not answers.
8. **Only use what the game can honestly see.** Its own play data and saves. Never snoop on the real PC (no reading files or names outside the game).

---

## Part 2: Games with unusual horror mechanics (what's already been done)

Use these to learn and to *avoid copying*.

### Meta / the game itself is the threat
- **Doki Doki Literature Club**: cute dating sim that edits its own files and characters. *Lesson:* cute-to-horror works, but "the game deletes files" is now an expected trick. **Avoid.**
- **Pony Island**: a fake arcade machine run by something evil; you hack the game. *Lesson:* the UI is the battlefield.
- **Inscryption**: a card roguelike with escape-room layers and meta horror. **Our closest neighbour** (card or dice roguelike + horror). Must feel clearly different: no captor at a table, no "the game is a cursed file" reveal.
- **OneShot**: the game knows you're the player and talks to you by name. *Lesson:* being addressed directly is powerful. Use it sparingly.
- **Undertale**: remembers what you did even after you reset. *Lesson:* consequences that survive resets give a roguelike real weight.
- **Calendula**: a game that doesn't want to be played; you break its menus to start. *Lesson:* friction itself can be the story.

### Horror of compulsion and gambling (directly relevant)
- **CloverPit**: a roguelite slot-machine game; horror built on risk, compulsion and false hope, with gambling as survival. **The closest competitor to our idea.** We must not be "creepy gambling roguelike #2." Differences we keep: (a) our horror is about what the *loop does to someone else*, not the player's own debt or survival; (b) our tone is cute and warm, not grimy.
- **Buckshot Roulette**: tiny and replayable; dread from probability and a staring dealer. *Lesson:* a tiny scope can be a huge hit.
- **Luck be a Landlord**: a slot-machine roguelike with a rent-demanding villain. *Lesson:* simple pressure from a character works.

### Eerie, absence, inevitability
- **Anatomy** (Kitty Horrorshow): a house that is a body. The game degrades and crashes, and comes back changed. No jumpscares. *Lesson:* corruption across sessions is very effective. **The closest thing to our eerie direction.**
- **The Exit 8**: a looping corridor where you spot what's different. *Lesson:* the player's attention is the mechanic. Small differences terrify.
- **Roots Devour**: dread from inevitability; once it starts, stopping isn't an option. *Lesson:* irreversibility.
- **P.T.**: one hallway, looped, changing each time. *Lesson:* a loop plus mutation equals dread.

### Inside the mind
- **Hellblade**: voices in your head comment on your actions. *Lesson:* a narrator who comments on *you*.
- **Eternal Darkness**: sanity effects fake the volume going down, fake controller disconnects and fake save deletion. *Lesson:* fake "real" errors. Overused now; **avoid**.
- **Slay the Princess**: no chases or scares; dread from dialogue and choices looping back changed. *Lesson:* a loop where your *expectations* shape what comes back.
- **SOMA**: horror from an idea (identity and copies), not from attacks.
- **Mouthwashing**: complicity and unreliable narration. *Lesson:* the player slowly learns they're part of the problem.

### Takeaway from the survey
- **Saturated, so avoid as the main trick:** file deletion, fake crashes, fake errors, "the captor makes you play a game," jumpscares, creepy gambling as survival.
- **Underused:** horror from **the player's compulsion to keep playing as harm done to someone else**, and **eerie loss** (things disappearing) inside a mechanically satisfying loop.

---

## Part 2b: Study of the five famous cute horror games

### Doki Doki Literature Club (2017)
- **Cute surface:** an anime dating sim and a school poetry club. It uses the genre's clichés deliberately, so players arrive with *expectations*.
- **How the horror enters:** small foreshadowing in Act 1 (word choices in poems, a character's sadness). Then the game turns on its own genre: characters break, text corrupts, and one character knows she's in a game and talks to the player directly.
- **The mechanic is the horror:** the poem-writing minigame decides who you "favour", and your choices then feel guilty. It also tampers with its own files and save. That was fresh in 2017 and is expected now.
- **Why it works:** it **weaponises genre expectations**. Players think they know what a dating sim is, so every deviation hits hard.
- **Lesson for us:** use the expectations of the *cozy roguelike* genre (a cheerful host, satisfying number pops) as the thing we betray. Avoid its specific tricks (file deletion, the self-aware character talking to you as the twist).

### OMORI (2020)
- **Cute surface:** a pastel dream world (Headspace) with friends, picnics and a turn-based RPG with an emotions system (happy, sad, angry).
- **How the horror enters:** cuts to a black, empty space; sprites that are briefly wrong; the realisation that the dream world is a **coping mechanism**. The cuteness is the main character's denial of a traumatic truth.
- **Why it works:** **the cute is a lie the character tells themselves**. The horror isn't a monster but what the cuteness is hiding. Moving between the "real" world and the dream world makes each one recontextualise the other.
- **What the user loved:** the horror and the hidden backstory, "too traumatic to pass with the innocent face." The **contrast** between innocent presentation and heavy truth is the core.
- **Lesson for us:** the host's cheerfulness should *mean something*. It isn't random creepiness; it's covering something. Find out what the cute is protecting.

### Cooking Companions (2021)
- **Cute surface:** a dating-sim-style visual novel with sentient food mascots, set in a remote cabin in a forest (the Tatras), drawing on Eastern European folklore.
- **How the horror enters:** a slowly widening gap between the cheerful companions and the isolated, cold, wrong situation, plus folklore. It has 11 endings and a non-canon "Nightmare Mode" that escalates the horror.
- **Critics:** praised for atmosphere, music, witty dialogue and twists; criticised for basic gameplay, "illusion of choice", and inevitable comparisons to DDLC.
- **Lesson for us:** (1) **Grounding the horror in something specific** (folklore, a place) beats generic creepiness. (2) If the gameplay is weak, the horror alone can't carry it. Our dice loop must be genuinely fun. (3) **Don't get called "the DDLC clone."** Being compared to the famous one is the default risk for this genre.

### Pony Island (2016)
- **Cute surface:** a cheerful arcade pony-jumping game.
- **How the horror enters:** the arcade machine is in Limbo and made by Lucifer. The game "glitches", and you hack its code to escape. Messages from other trapped souls (former players) appear, asking for help.
- **Why it works:** **the UI and menus are the battlefield.** The cute game is a *trap built to capture players*. The other trapped players make the horror social and sad, not just scary.
- **Lesson for us:** (1) Messages from *previous players* or *previous hosts* are a powerful idea; trapped others are sadder than monsters. (2) Hacking and fake code are its signature, so **don't** copy it.

### Spooky's Jump Scare Mansion (2014)
- **Cute surface:** Spooky, a cute, playful ghost girl who hosts you, and cardboard cut-out "scares" that are deliberately silly at first.
- **Structure:** 1000 rooms, randomly connected, so each run varies (close to a roguelike). Specimens (monsters) appear as you go deeper.
- **How the horror enters:** it lulls you into a false sense of security. The silly cut-outs teach you the game is a joke, then real creatures start stalking you. **Sound design and music act as danger signals**, and a bestiary builds lore.
- **Criticisms:** repetitive gameplay and pacing; some monsters are dull, with no gimmick.
- **Lesson for us:** (1) **A cute host who wants something from you** is proven to work. Spooky is a close cousin to our host, so our host must feel different: kind and devoted, not mischievous or predatory. (2) **Teach the player "this is safe", then break that.** (3) Endless structure plus a counter (rooms, or our run count) creates momentum and dread. (4) Repetition is the known weakness. Our horror must escalate permanently, not reset.

### Shared techniques: how cute horror works
1. **Set up a contract, then break it.** Every one of these games first convinces you it's safe (a dating sim, a picnic, an arcade, a silly haunted house). The horror is the *broken promise*, not the monster.
2. **Contrast is the weapon.** The cuter the surface, the harder the dark part hits. Keep cuteness *on screen* even during the horror (a smiling face over something terrible). Don't switch fully to "dark mode."
3. **The cute is hiding something.** OMORI (denial), DDLC (a broken character), Pony Island (a trap), Spooky (a predator). Cuteness *has a reason*. Ours: **the host is cheerful because that's the only thing they have left, and every run takes more.**
4. **Seed it early, pay it off late.** Small, deniable wrong details in the first hour, so on replay or reflection players see it was always there.
5. **A character who addresses or depends on the player.** Monika, Spooky, Lucifer, OMORI's friends. The relationship with one character carries the horror.
6. **Use the game itself** (menus, UI, saves, the genre). All five do some form of this. It's expected now, so we use it **lightly** and through *our* mechanic (the dice and runs), never the old tricks.
7. **The gameplay must stand on its own.** Weak gameplay is the most common criticism (Cooking Companions, Spooky). A fun dice loop is not optional.

### Things to avoid, because these games own them
- File deletion, a self-aware character speaking to the player as the big twist → DDLC
- Fake code, hacking, the devil's arcade → Pony Island
- A mischievous ghost host plus a monster bestiary → Spooky's
- Dream world vs real world, trauma-denial RPG → OMORI
- A dating-sim premise, food mascots → Cooking Companions

### Where we're different
None of the five make **the player's own urge to keep playing** the thing that hurts someone. Spooky *wants* you to keep going so you die; Pony Island traps you. **We flip it:** the host wants you to keep playing, and it's killing *them*, slowly and visibly, and they're grateful anyway.

---

## Part 2c: Undertale study (detail, plot, characters)

You love it for the **detail, the plot, the character development, and how distinct each character is.** Notes from Claude's own knowledge of the game.

### 1. Detail: the world reacts to everything
- **Almost every object has flavour text,** often a joke, and it often changes later or on other routes.
- **Every enemy has a unique CHECK and ACT options** (pet it, flirt with it, tell it a joke). Even throwaway monsters have a personality.
- **The game reacts to small, odd player behaviour.** Running from Toriel, calling her many times, standing still, failing on purpose: there's a line for almost anything you try. *Players feel seen.*
- **It remembers across saves and resets.** Flowey remembers what you did after you reload. Sans hints that you've "been here before." Toriel reacts differently if you reload after killing someone. After the Genocide route, the save is **permanently marked**, so even a "true reset" doesn't fully clean it.
- **Hidden layers:** a "fun" value that unlocks rare events, secret rooms, a mysterious grey man behind doors. Fans dig for years.
- **Lesson:** detail = **the game noticing the player.** It doesn't take a huge budget; it takes many small, specific reactions.

### 2. Plot: mercy is the mechanic
- **Three routes:** Neutral, Pacifist, Genocide. The plot *is* your choices in combat: sparing vs killing.
- **The theme is built into the systems.** LOVE (Level Of ViolencE) and EXP (EXecution Points): the RPG stats themselves are the moral story. Grinding, the most normal RPG habit, becomes the evil act.
- **Flowey is the player's dark mirror:** a being who loads and resets to see what happens, without caring. He is what the player is when they "just want to see everything."
- **Twist on who "you" are:** the protagonist, the fallen child and the player are different beings, revealed late.
- **Humour and sadness side by side:** you laugh with Papyrus, which is why hurting him (or seeing him hurt) devastates you.
- **Lesson for us:** this is the closest relative to our core idea. **Undertale made a normal RPG habit (grinding, killing for EXP) into the horror. We make a normal roguelike habit ("one more run") into the horror.** Same family, different habit. Study it, don't copy it.

### 3. Character development: want, wound, contradiction
Each main character has a clear **want**, a hidden **wound**, and a **contradiction** that makes them human:

| Character | Want | Wound | Contradiction |
|---|---|---|---|
| Toriel | To protect the child | Lost her own children | Her love becomes a cage; she will fight you to stop you leaving |
| Papyrus | To be a Royal Guard and have friends | (Hidden) loneliness | Wants to "capture" you but believes in you completely, even on Genocide |
| Sans | To not care | Knows about resets; nothing matters | Lazy jokester who is secretly the most aware being in the game |
| Undyne | To be the hero who frees monsters | Humans caused the monsters' suffering | Hates humans, then becomes your fiercest friend |
| Alphys | To be liked and useful | Her failed experiments (the amalgamates) | Lies constantly to be seen as better |
| Asgore | Peace for his people | Lost his children; declared war in grief | The kindest monster, and the final "villain" |
| Flowey | To feel something | Has no soul, can't love | The cutest flower is the cruelest character |

- **Development happens *through* gameplay.** You get to know Undyne by being chased, then by cooking with her. The battle *is* the conversation.
- **Characters change depending on you,** so their arc is a reaction to the player.

### 4. Separation: why every character is instantly recognisable
Toby Fox gives each main character a set of **signatures** across all the senses:
- **Their own font.** Sans speaks in Comic Sans and Papyrus in Papyrus, so you know who's talking without a name.
- **Their own text voice:** a unique blip or beep sound for each character's dialogue.
- **Their own writing style.** Papyrus uses ALL CAPS and "NYEH HEH HEH!", Sans uses lowercase and puns, Undyne shouts, Alphys stammers and uses fandom slang.
- **A leitmotif:** each character has a musical theme that **recurs and gets remixed** in other songs. Toriel's theme reappears sad later, and the main themes weave through the soundtrack. You hear a character before you see them.
- **Their own battle mechanic:** Papyrus' blue "don't move" attacks, Undyne's green shield mode, Mettaton's TV show, Muffet's purple strings, Sans dodging and cheating (karma damage), Asgore destroying the MERCY button. The character's personality *is* the mechanic.
- **A strong silhouette and colour,** readable even as a tiny sprite.
- **Their own space:** rooms that say who they are (Papyrus' race-car bed, Sans' locked room).

### What we take for our game
1. **The host gets full signatures:** their own font, text blip, writing style, colour and **leitmotif**.
2. **The erosion attacks the signatures.** The host's leitmotif loses a note per few runs. Their font slowly degrades. Their text blip goes off-pitch. Their catchphrase loses a word. *Players will feel the character dying through the things that made them recognisable.* Undertale built signatures; **we break them.**
3. **Want / wound / contradiction for the host:**
   - *Want:* for you to have fun (or so they say).
   - *Wound:* to be decided (what happened to them, or to the last player).
   - *Contradiction:* they beg you to keep playing, *knowing* what it costs them.
4. **React to the player constantly.** Lines for odd behaviour (re-rolling 20 times, never buying anything, quitting mid-run, playing at 3am, coming back after a week away). Detail = being noticed.
5. **Persistence that can't be fully undone.** Like Genocide's marked save: some losses stay even if the player deletes their save inside the game.
6. **Humour first.** Make the host genuinely funny and lovable early on, because the sadness only hits if we laugh first.
7. **A small cast, each with a signature mechanic.** Maybe charms or special dice are "characters" (other things trapped in the game) with their own voice and a mechanic that is their personality.
8. **Don't copy:** no fight/spare system, no LOVE/EXP, no Flowey-style "I remember your resets" as a gimmick, no skeleton puns. Take the *principles*, not the content.

---

## Part 2d: r/HorrorGaming thread, "Most unique/original horror gameplay mechanics?"
(The user pasted it, 2026-12-13. About a year old.)

### What players named
| Game | Mechanic | The principle underneath |
|---|---|---|
| Eternal Darkness (top comment) | Insanity system: fake glitches, characters falling through floors, "the game is broken", insects filling the screen | 4th wall plus **personal fear** (a commenter hates flies because of a real infestation, and that moment got them). Memorable for 20 years. |
| Siren / Forbidden Siren 2 | See through enemies' eyes; a blind character with a dog | **Switching perspective.** Turning janky cameras into a feature. |
| Fatal Frame | You fight ghosts only by photographing them | **The defensive verb is fragile and intimate.** You must look at what scares you. |
| Perception | A blind woman uses echolocation; making sound to see also attracts danger | **The tool that helps you also endangers you.** |
| Outlast | The camcorder for night vision, its batteries a resource | **Seeing costs something.** Tension through resource management. |
| Alien Isolation | Stalker AI | Mixed: one player never felt hunted. **A horror system the player can ignore fails,** and hype ≠ felt experience. |
| Dead Space | Shoot limbs, not heads | **Breaks genre muscle memory.** Years of FPS habit (go for the headshot) become wrong. |
| Last Seen Online, Buddy Simulator 1984, Simulacra | Fake devices, fake OS, a "friend" AI | Device-adjacent immersion. |
| Scrylight (unreleased?) | Haunted the player's real smart devices | A commenter thinks **privacy concerns killed it.** Confirms our rule: never reach outside the game. |
| Inscryption | Card game + roguelike + escape room + meta | Named again. **Our closest neighbour; players love it.** |
| Pony Island / The Hex | Same developer as Inscryption | Meta layers. |
| Saturnalia, Illbleed, Condemned, RE Zero, Obscure | Various | Mentioned without detail. |

### Lessons for us
1. **The best horror mechanics take the core verb and make it the horror.** Photograph = fight (Fatal Frame). Make sound = see = be found (Perception). Film = see = drain batteries (Outlast). **Our verb is ROLL.** The roll has to *be* the harm, not sit next to it.
2. **Break genre muscle memory** (Dead Space). Roguelike muscle memory says: always buy power, maximise score, one more run. **In our game, that habit is the harmful act.** Playing "well" in the normal way = Hungry route.
3. **A horror system must be impossible to ignore** (the Alien Isolation complaint). Erosion has to touch things the player *uses every run* (the dice, the sounds, Pip's voice), not just background details they might miss.
4. **Switching perspective** (Siren): rare moments where the view flips to *Pip's side of the table*. You see your own dice and your own hand from across the table, and how many runs you've played, from Pip's point of view.
5. **Personal fear beats generic fear** (the flies). We can't know real phobias, but we *can* use the player's own in-game habits, which feels just as personal.
6. **Help that hurts** (Perception, Outlast): Pip's best charms, the ones that make you strongest, are made from what's being lost. Power has a visible source.
7. **Still avoid:** fake "game is broken" screens (Eternal Darkness owns it, and DDLC and Pony Island too), and anything reaching real devices (privacy).

---

## Part 2e: FNAF (Five Nights at Freddy's) study
The user loves it for the **multitasking, the constant looming power drain, the lore, and the immoral story.** Notes from Claude's own knowledge.

### Why it works
- **It's the original cute horror.** Kids' pizzeria mascots, a friendly bear. The cute is a product built to be trusted, and it hides something monstrous.
- **Made by one person** (Scott Cawthon), with a tiny scope: one room, a few buttons. *Proof that a solo dev with a small idea can make a phenomenon.*
- **Multitasking under pressure:** cameras, doors, lights, all at once. You can't watch everything, so you always know something is happening where you aren't looking. **Attention is the scarce resource.**
- **The power drain:** every action (door closed, light on, camera up) drains one shared power bar. Doing *more* to stay safe makes the end come *faster*. **Every protective action has a cost.** The bar is always visible and always falling, which keeps dread constant even when nothing is happening.
- **Escalating nights:** 5 nights, each harder. A clear ladder of rising pressure (like our phases and rising targets).
- **Lore hidden in the margins:** phone calls you can half-ignore, newspaper clippings on the walls, posters that change, rare hallucination images, hidden minigames, numbers in the files. The story is never told directly, so **fans assembled it**, and the community theorising became half the success.
- **The immoral story:** behind the mascots is a real human crime and its victims. The horror isn't the robots; it's **what a person did**, and that the cute thing was used to hide it. A *moral* weight, not just a scary one.
- **Weakness, so avoid it:** it relies on jumpscares as the punishment. It works, but it's the "same horse" the user wants to stop betting on. FNAF's specific trappings (animatronics, security office, night shifts, phone guy, the power-out music box) are its own; **don't copy them.**

### What we take
1. **A visible, always-draining resource where helping costs.** Our version is in the blueprint (Pip's Glow).
2. **Multitasking:** a calm dice game that slowly asks for more attention than you have (tending the friends while scoring).
3. **Lore in the margins, never told directly:** charm flavour text, the Ledger, old high-score names, dice-face engravings, and Pip's slips of the tongue. Built so fans can theorise.
4. **An immoral human story under the cute:** someone *chose* to build this game, and that choice was wrong. The horror is a human decision, not a monster.
5. **No jumpscares as punishment.** Our punishment is loss: quiet, permanent, and earned.

---

## Part 2f: Flashes, creep and "it feels normal" (2026-12-14)

**The problem (from you):** "the game doesn't make me feel like it's changing, it just feels... normal."
**Why:** Phase 1 had zero effects. Phase 2 had only a 60% chance of ONE effect, and most effects were too small to see (1 pixel shift, music 2% slower). Erosion first lands around real run 4. So the first 30 minutes really were normal.

### How other games make you feel it
- **Single-frame flashes (FNAF's Golden Freddy, DDLC's glitch frames, The Exorcist's Pazuzu face).** The power isn't the picture, it's *not being sure you saw it*. Research: 1 frame at 24-30 fps is mostly not identified; 3-4 frames are noticed. A 2015 lab study flashed fear images for 33 ms in a horror game: players didn't *report* more fear, but their bodies reacted. → Flash for about 45-120 ms, and hide it inside motion (the dice roll), so the brain catches "something" but not "what".
- **A flash must hint at a story** (Epic's horror photo-mode guide: a scary single frame suggests what's about to happen, or just did). → Our pictures are all *about this game*: the empty table, the next friend to fade (circled), tally marks, June's drawing, the player's own face lit by the screen.
- **Spot the difference (The Exit 8, P.T.).** One small, familiar space plus small changes = dread. It works because the player *knows the room by heart*. Too subtle and nobody notices; it has to be something you'd see if you looked.
- **The room remembers (P.T.'s corridor changes over loops).** Permanent changes beat one-off scares, because they prove time is passing and can't be undone.
- **Silence and the payoff that never comes (Dead Space: "something might happen... and then nothing").** Silence before a scare raises tension, and expecting something that never arrives can be scarier than the scare.
- **Restraint.** Overused scares stop working. Keep flashes rare early and never explain them.

### What we built from this
- `scripts/flashes.gd`, with 9 flash pictures: empty table, inverted screen, eye, too-real Pip, crossed-out Five with the NEXT one circled, tally wall, words ("STOP ROLLING", "IT HURTS", "<NAME>, PLEASE"...), June's unfinished drawing, and "you" seen from inside the screen.
  - Pacing: exactly one flash in phase 1 (run 2, the empty table). After that, one every 70-150 s in phase 2, every 35-80 s in phase 3, and every 18-45 s in phase 4. Late flashes sometimes come back a second time, or the music stops for a breath.
  - When a flash is due, it waits for the next dice roll so it hides in the motion.
  - Settings: "Flashing images" can be turned off (photosensitivity).
- **The room changes, for good** (main.gd `_draw`): one tally mark scratched into the table per run (the newest one turns red from phase 3), the colours drain to grey, wallpaper stripes go missing as things are lost, and a dark stain spreads on the table.
- **Spot-the-difference effects** (lore.gd): two friends swap seats, a friend's face is upside down, the lights are lower, the run counter is one ahead. Phase 2 now always has at least one effect.
- **Idle dread:** after 25 s without input the music drains to silence. From phase 3, after 50 s, Pip asks if you're still there. Usually nothing else happens.

Sources: Speek, Broekens et al. 2015 (ACII) on subliminal priming in a horror game; a 2024 *Art & Perception* study on one-frame visibility; Epic Games, "Framing fear in photo mode"; Adrian Hon on The Exit 8; Wireframe and BFI on P.T.; Wayline, "Silence is scary"; Game Developer on Dead Space tension.

## Part 2g: r/gamedesign thread "What makes you uneasy?", plus your two ideas (2026-12-14)

### What the thread said (condensed)
- **The unknown wins. Explaining kills it.** Several people said horror dies once the monster has an identity ("soon as I had an identity for the nightmares, it stopped being scary"). Leave room for theories.
- **Teach a rule, then break it, fairly.** Mr. X entering the safe hub (RE2), Metal Gear's one guard who notices footprints, Silent Hill 4's apartment turning haunted. Players call it unfair when a rule changes with no sign; it works when there's a reason or a hint.
- **Make the safe place unsafe, sparingly.** One commenter said that in Overwhelm, pausing shows enemies that aren't there when you unpause.
- **Conditioning.** A sound that comes before something bad, with a random delay. Later, take the sound away or let it lie.
- **Characters who stop and look at the screen.** "If the villagers in Animal Crossing just sometimes stopped moving and looked directly at the screen for a few seconds, that would be enough."
- **Weird things that everyone else treats as normal.** Familiar places twisted (Control's mirrored office). Things you love turned against you (toys, pets). Faint sounds with no source. Sudden silence.
- **Horror that sticks comes after you stop playing** (P.T., Gone Home). Give the player something to lose.

### Your two ideas
- **Being watched or followed.** It should be heard a bit, or seen out of the corner of the screen. Never standing right behind you, unless it's killing you.
- **Small things that move,** like a book moved or a door left open.

### What we built
- `flashes.gd`:
  - **The cue.** From phase 3, a small music box plays 1.5-5 s before a flash. In phase 4 it lies: about 30% of the time nothing comes, and about 20% of flashes come without it.
  - **Staring.** From phase 2, everyone stops moving (no bobbing, no blinking), opens their eyes wide and looks out at you for a few seconds, and the music dips. Then it goes on as normal.
  - **The pause menu stops being safe.** In phase 3, the first pause always does this (later pauses about 30%): behind the menu everyone is staring, and the lost friends are back with their names. Unpause and it's normal.
- `follower.gd`:
  - A dark head-and-shoulders shape peeks a few pixels past the screen edge, always on the side away from your mouse.
  - Move toward it and it's gone instantly.
  - Sometimes you only hear it: muffled footsteps from one side.
  - It shows a bit more each phase, with one pale eye in phase 4.
  - You see all of it only when Pip's Glow runs out (phase 3+): it's right there for a moment, then dark.
- `props.gd`:
  - A pencil, a teacup and a photo of June and her dad sit on the table.
  - They only move while you aren't looking: between rounds, behind the pause menu, after a stare, and while the game was closed.
  - Moves are saved and never undone.
  - Late on, the photo lies face down, the cup is tipped over, and the pencil points at the friend who will fade next.
  - Pip asks once: "...Did you move my cup?"
- F9 developer panel: Stare, Cue, Peek, Steps and Nudge buttons.

## Part 2h: The art overhaul and a new fear, "The Replaced" (2026-12-14)

### What research says makes a face frightening
- **Mismatched realism beats realism.** Studies of the uncanny valley found that eeriness comes from *inconsistency*: realistic eyes on an unrealistic face, or a mismatch in the size and texture of the eyes and the face (MacDorman et al.; Journal of Vision 2016). A fully realistic face is less frightening than a cute one with real eyes.
- **Eyes draw the most attention** out of every feature.
- **A happy face with fearful eyes** was the eeriest combination in Lay's research.
- **Wrong proportions** are more disturbing on a realistic face than on a cartoon one.
- **So we did NOT make everything realistic.** The base art got more detailed but stays cute. The horror levels put real eyes, real skin and a real nose onto Pip's cartoon ball. Realism only shows up where it clashes.

### What changed in the art (all still drawn in code; real hand-drawn art can replace it later)
- **Pip** went from 20px to 34px: four-band shading, bounce light from the table, a glossy shine, two catchlights per eye, two-tone cheeks, an open-mouth laugh with a tongue.
- **Dice** went from 16px to 24px: rounded corners, a top bevel, shaded sides, sunk-in round pips.
- **The Five each got their own look:** Bo has sleepy eyes and a shell, Tilly a bow and a grin, Mags round glasses, Biscuit floppy ears and a nose, Nib bangs over the eyes. The Undertale lesson: every character is recognisable at a glance.
- **Distortion levels 2-4** (`uncanny_art.gd`):
  - Real eyes: a lid shadow on the eyeball, a pink inner corner, an iris with a dark outer ring and fibres, a wet catchlight, a pink waterline, lashes, veins.
  - **When Pip smiles, the eyes go wide and the pupils shrink.** That's the happy-mouth, fearful-eyes finding.
  - Skin has blood under it (redder at the edges) and pores. Level 3+ adds blue veins at the temples and a nose on a face that never had one.
- **Flash pictures:** the eye is now set in real skin with a brow. "You" is a face lit only by the screen, with eye sockets in shadow and hair falling into the dark.
- **The follower:** its head is tilted, one shoulder sits higher, its hair hangs past the jaw, and the screen's light catches one edge.

### The new fear: The Replaced
**The fear:** someone you love is still there and looks the same, but *isn't them*. There is a real psychiatric condition where people believe exactly this about family members (Capgras delusion), and no amount of proof changes it. Nothing turned up about games built on this feeling.
**Ethics:** we never name or depict the condition, and nobody in the game is "ill". We only use the *feeling*, as a mechanic. (One itch.io developer worried that an earlier game exploited a real condition. Keep it a feeling, not a diagnosis.)

**How it works:**
- **Anyone you bring back with Return is a copy.** Its colour is a shade off, one eye sits a pixel too high, and it says its catchphrase twice, the same way both times ("Leave it to me! Leave it to me!").
- **The copy rolls better than the real one did:** a roll of 1 or 2 gets a second chance. You'll start to prefer the copies. That's the complicity.
- **Pip insists.** From the second return: "It's them! It's really them! ...It is. Don't look at them like that." Everyone acts normal (thread lesson: "you're the only one who notices").
- **Leaving makes it worse** (your rule): from phase 3, coming back after a break means one friend has been quietly swapped, with no message.
- **Paranoia:** in phase 4, a stare can end with someone replaced. Late in the game the Ledger says "(brought back?)". You start checking every face.
- Saved per file (`replaced`). F9 has a "Replace" button.

Sources: MacDorman et al., *Too real for comfort?* (PMC4264966); Journal of Vision 2016 on realism consistency (PMC5024669); BPS, *Eroding the uncanny valley*; Cleveland Clinic and The Conversation on Capgras delusion.

## Part 2i: Release, and the back half (2026-12-14)

From your separate horror research, checked against these notes. We already covered most of it (one core fear, corrupting the familiar, doubting your perception, silence, letting the player scare themselves). Two gaps:

### 1. No release
Horror is tension that **builds and then releases**. All build-up and no payoff becomes a haunted house: a critic said A Machine for Pigs never let up, so players calmed down and stopped feeling tense. By phase 4 we had a flash every 18-45 s plus stares, the follower, footsteps, moving props and swaps. That also broke our own rule 6 ("no more than one big moment per hour").

### 2. The back half
Even great horror games run out of steam late, because the monster becomes familiar. We're endless, so by run 40 every trick is known. "Escalate permanently" should mean **deeper, not denser**.

### What changed
- **Calm runs** (`lore.calm`): some runs nothing strange happens at all. No effects, no flashes, stares, follower, footsteps, moving props or idle dread, and **no erosion** that run (it's owed, and the next run collects it). The music plays whole, without its bend, and Pip is simply sweet ("Let's just play today. Just us. Hehe!"). Never two calm runs in a row. Roughly 20-40% of runs from phase 2 on (the test measured 40% / 30% / 26% for phases 2 / 3 / 4). Relief, so the next wrong thing lands harder.
- **Quiet gaps** (`flashes.can_beat` / `beat`): after any strange moment, everything else waits. 40 s after a flash, 45 s after a stare, 40 s after the follower peeks, 25 s after footsteps, 60 s after a scare, 90 s after a big moment. Every run starts with 20 s of breath. The effect timeline now has real valleys.
- **Big moments are rationed** (`big_ok` / `big_mark`): at most one per 45 minutes. These are the repeat pause-menu stares, the tipped cup, and the new autoplay. (Rule 6 says one per hour; 45 minutes is close.)
- **The late game is thinner:**
  - Effects per run in phase 4: 2-3 → 1-2.
  - Flashes in phases 3 / 4: every 35-80 / 18-45 s → every 60-120 / 80-160 s.
  - Stares in phases 3 / 4: every 40-90 / 25-55 s → every 100-170 / 130-220 s.
  - Follower in phases 3 / 4: every 50-100 / 30-60 s → every 70-130 / 90-170 s.
  - Props move after 40% (phase 3) / 35% (phase 4) of rounds, down from 55% / 70%.
- **Worn-out effects retire** (`seen` counts per file): an effect shown 8+ times is passed over 85% of the time in favour of one you haven't had much. Flash pictures favour the kinds you've seen least.
- **Held back for the late game, once per file: AUTOPLAY.** In phase 4, if you stop for about 9 seconds mid-hand, Pip says "I'll go. ...I know how you play." It rolls, then keeps the dice *you* would keep (your favourite number; sixes if you always keep sixes): "...See? Just like you. You can watch, if you want." This is the fear of being predicted: it doesn't need you any more. It has you memorised.
- **F9:** "Calm run" toggle, "Autoplay", "Pacing reset". The info box shows CALM RUN / normal, the current quiet gap, and how long until the next big moment is allowed.

### Pacing directors: how other games do build-and-release
- **Left 4 Dead's AI Director** (Valve, GDC 2009, "AI Systems of L4D"): a per-player intensity value drives a cycle of **Build Up → Sustain Peak → Peak Fade → Relax**. At a peak it stops adding threats until things calm down.
- **Alien: Isolation's menace gauge** (Creative Assembly): it rises faster the closer and more visible the alien is. At a peak, the director pulls the alien away (into the vents, or the next area). The stated goal was steady *medium* tension, because constant high dread gets tiresome.
- **Resident Evil save rooms** (RE2 remake): constant tension wears players out, so safe rooms are breathers, and they should never be attacked. Breaking that trust is tempting, but it costs the relief.
- **The back half** (Game Developer, "The Back Half Problems of Horror Design"): horror doesn't escalate the way action games do, and avoiding repetition takes *completely new* elements. Darkest Dungeon's endgame became tiresome rather than frightening (Kotaku). Repeating after failure desensitises players ("Roguelike lessons horror games need to learn"). World of Horror keeps runs short and varied.

### What we took from them
- **The dread meter** (`flashes.dread`): every strange thing adds to it, weighted by size: a footstep 8, a moving object 6, the follower peeking 15, a flash 18, a stare 25, a scare 30, a big moment 45. It drains about 0.35 per second.
  - At the phase's **ceiling** (40 / 60 / 80 in phases 2 / 3 / 4) it **relaxes**: nothing strange for 100 / 130 / 160 s, then it waits until dread has nearly drained, and the **follower backs off** for at least another minute after that.
  - So the phase now sets the *height of the peaks and the length of the cycle*, not just how often things happen.
- **The shop is the one real safe room.** No flashes, stares, follower, footsteps, idle dread or moving objects while you shop. It is never broken, even as a big moment, because the pause menu already gives us one broken safe place, and a second would teach players that nowhere is safe.
- **Worn tricks fade:** every effect's chance of being picked drops each time it fires (weight = 1 / (1 + times seen / 3)). Flash pictures favour the kinds you've seen least.
- **Held back:** "Pip almost calls you June" is now phase 4 only, as are the "you" flash and autoplay.
- F9 shows `Dread N / ceiling` and `RELAXING`. "Pacing reset" clears the meter.

Sources:
- [Mike Booth, AI Systems of Left 4 Dead](https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf)
- [TechRaptor, 10 years of Left 4 Dead](https://techraptor.net/content/10-years-of-left-4-dead)
- [Game Developer, The perfect organism: the AI of Alien: Isolation](https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation)
- [PC Gamer, the art of crafting the perfect safe room](https://www.pcgamer.com/the-art-of-crafting-the-perfect-videogame-safe-room)
- [Game Developer, The balancing act of tension in horror game design](https://www.gamedeveloper.com/design/the-balancing-act-of-tension-in-horror-game-design)
- [Game Developer, The back half problems of horror design](https://www.gamedeveloper.com/design/the-back-half-problems-of-horror-design)
- [Game Developer, Roguelike lessons horror games need to learn](https://www.gamedeveloper.com/design/roguelike-lessons-horror-games-need-to-learn)
- [Kotaku, Darkest Dungeon ruins its endgame](https://kotaku.com/darkest-dungeon-ruins-its-endgame-1787578526)

### How to tune it
Frictional relies on long playtests, because players can't explain subconscious fear. **Don't ask "why aren't you scared?" Watch *where* the tension drops.** Play 1-2 hours and note the moments you stop feeling tense, or start feeling bored. Those are the knobs to turn: calm-run chance, gap lengths, the big-moment interval.

## Part 2j: Release that hurts, and new late-game things (2026-12-14)

Your five ideas. I checked each against story.md, lore-walkthrough.md and these notes first.

### What already existed, and what I merged
- **"Pip remembers a run you never played"** is already a line in lore-walkthrough (Act 2). Idea 4 is the late, *real* version of it: the run is in the Ledger and on the tally. The early line stays as the seed (rule: seed early, pay off late).
- **"Stopping is allowed"** is already the true ending (Put the Dice Down, counted by real breaks) and Pip's console note "you can stop. that's allowed." Idea 2 is the in-play version of that same lesson, so it was added, not merged away.
- **The safe tune vs the host's leitmotif:** different songs on purpose. The leitmotif erodes; the safe tune never erodes. Being the one thing that stays whole is what makes it trustworthy.
- **"Safe place, broken once"** overlaps the pause-menu stare (already a broken safe place). Kept both: the pause menu breaks *often* from phase 3 (it was never really safe). The safe tune breaks **once, ever**, at phase 4. The shop is still never broken.
- Nothing was skipped.

### What was built
1. **The Good Day.** A calm run, at most one per phase, only once something has been lost. The friend who faded furthest is back (voice, face, name), the wallpaper's missing stripes are back, the music is whole, and Pip is overjoyed: *"Look! Tilly is here! Everyone's here! ...Isn't today nice?"* Next run it's all gone again, with no comment. The lent friend is saved to the file, so quitting on the Good Day can't keep them.
2. **Rest (R key).** Put the dice down for a moment: it costs one roll, once per hand. Pip closes their eyes, the Glow comes back a little (+8), dread drops by 25 and drains 3× faster for a minute, and nothing strange starts for 30 s. The safe tune plays. Pip says something only 15% of the time ("...thank you." / "Mm."). Never explained. Rests are counted in `answers.rests`, for a future link to the true ending.
3. **The safe tune.** Four warm notes rising over a soft chord. It plays only on calm runs (as they start), in the shop, when a relax window begins, and when you rest. Players learn: this sound = safe. **Once per file, ever**, on a phase-4 calm run and only if a big moment is allowed: the tune plays, then the "you" flash, a stare, and *"...I'm sorry. I thought this one was safe."* It's saved (`motif_broken`), so it never happens again, and players can't be sure of that.
4. **Runs you didn't play** (phase 4). When you come back after the game was closed for 10+ minutes, there's a 40% chance (if a big moment is allowed) that a run happened without you. The run counter and tally go up by one. The Ledger has a line that isn't crossed out: *"Round 6. Kept every six. Leaned on Biscuit."*, built only from this save's own data (your best round, the friend you use most, your sixes). Pip: *"You were here. Weren't you? ...The tally says you were."*
5. **The copy remembers wrong.** A Replaced friend in phase 4 sometimes (10% of their lines, once per run, inside the pacing rules) shares a memory that the Ledger contradicts: the wrong friend lost, the wrong run, or a round two higher than your real last loss. *"Remember run 31? When we lost Biscuit's voice? I was right there."*

### How they sit on the dread meter
- Rest *drains* it.
- The safe-tune break and runs you didn't play are big moments (one per 45 min). The break adds 45 dread and a 2-minute quiet gap.
- The copy's memory adds 10.
- The Good Day is a calm run, so it is a relax window itself.

### THE RULE check
- The Good Day makes you lose them twice, so staying felt kind and leaving feels like letting them go again.
- Resting teaches that stopping is kind, while the tune's one betrayal makes "safe" itself doubtful.
- Runs you didn't play make leaving *unsafe*: the game goes on without you.
- The copy makes you doubt your own record.
- All of it uses only the game's own save (rule 8).

F9: Good day · Rest (R) · Safe tune · Safe break · Ghost run · Copy memory. Test: `tests/release_test.gd`.

## Part 2k: The hidden seven (2026-12-14)

A hidden layer, never the headline. Never named in normal play: players should discover it and argue about it.

### The mapping, fitted to the lore
The Five already have meanings (lore-walkthrough, "Brought Back"): Bo = grandpa, Tilly = best friend who moved away, Mags = mom who left, Biscuit = the dog, **Nib = June herself** ("the brave part of her").

| Who | Sin | Why it fits |
|---|---|---|
| Bo (grandpa, sleepy, shell) | **acedia** (sloth) | the sleepy one; fading = he stops waking up |
| Tilly (best friend, loud, loves 6s) | **superbia** (pride) | the show-off; fading = the grin won't stop |
| Mags (mom who left, glasses) | **invidia** (envy) | always watching others, wanting another life |
| Biscuit (the dog) | **gula** (gluttony) | eats anything; fading = a die face in the mouth |
| Pip | **luxuria**, softened: *needing to be wanted* | Pip's whole devotion to you |
| **The Maker** (changed) | **ira** (wrath) | the whole game is his revenge on D.H. |
| **You** | **avaritia** (greed) | one more run; the numbers going up |

**Changed from your suggestion:** Nib was going to be Wrath. But Nib is June, an 8-year-old who died, and her courage. Calling her wrath clashes with the lore and with the true ending's tenderness. So **wrath goes to the Maker** (who fits it exactly), and **Nib has no sin.** She's the one innocent thing at the table. Her "twisted" form isn't twisted at all: the bangs part once and you see a child's eyes. That's a theory hook ("why does Nib have nothing?").

### Where it shows (all subtle)
- **The tally on the table counts in sevens**, not fives (six strokes and a slash). Nobody counts like that. From run 2, never mentioned.
- **One Latin word scratched faintly into the table's corner** in phase 4, a different one each run (acedia, superbia, invidia, gula, luxuria, ira, avaritia). Late on it's more often *avaritia*.
- **What fading leaves:** during a stare (phase 3+), a faded friend's face sometimes (30%) shows its twisted form for a moment instead of the stare. Bo: eyes shut flat, mouth hanging, drool. Tilly: a grin too wide for the face. Mags: both pupils pressed sideways, watching the others. Biscuit: a die face in the mouth. Nib: bangs parted, plain eyes.
- **The seventh line.** In phase 4, with 40+ runs, the Ledger gets one more line under the Five, with no name: `......   avaritia   run 61`. Only the run count, from the save itself (rule 8). That's the reveal that the seventh one was you.
- **A held-back flash (phase 4 only), "seven":** seven seats around the table in the dark, seen from above. Pip and the Five (the gone ones grey), and an empty seat at the bottom, nearest the screen. Waiting for you.
- **Not done, on purpose:** wallpaper in sevens (the stripes already carry erosion), and any line where Pip says a sin out loud. Both would make it a headline.

### THE RULE check
You're the one at the table who keeps it going. The seat is pulled out for you, and the Ledger counts you with the rest.

F9: **Sins** (toggles every face showing its form during a stare, the word under the table, and the Ledger line; it also starts a stare). Test: `tests/sins_test.gd` (faces sheet: tests/shot_sin_faces.png).

## Part 2l: Animation gone wrong (2026-12-14)

Rules kept:
- Corrupt the cute animation, don't replace it.
- Most of the time everything moves normally.
- Nothing wrong moves on calm runs, in relax windows, or in the shop.
- The bigger ones go through the dread meter.
- Smear frames obey the "Flashing images" setting.
- The only data used is the mouse inside the game window and the save.

Code: `scripts/anim.gd`. It runs after main each frame and bends what main just set: a bob, a blink, a rotation. Small events come every 35-70 s in phase 2, every 22-45 s in phase 3 and every 18-38 s in phase 4. They favour whatever you've seen least.

### General
- **Out of sync** (phase 2+): for 6 s every friend bobs in time, except one, half a beat late, which then snaps back.
- **Wrong blinks** (2+): Pip's lids close **from the bottom up**, or a blink is held a few frames too long.
- **Overshoot** (2+): a friend's head turns, overshoots, and snaps back. Too heavy, too fast.
- **Smear frames** (3+): one frame in the middle of Pip's bob where Pip is upside down and stretched (the mouth where the eyes should be). Hidden in motion, like the flashes. Off if flashing images are off.
- **Dice:**
  - Phase 3+, after a roll (6% of rolls in phase 3, 10% in phase 4, quiet moments only): a die settles, then slowly tips over onto a **different face**. Its value really changes (rule 5: the mechanics are the horror).
  - Phase 4: while you sit still, a die twitches by itself.
- **Too perfect:** Replaced copies bob in straight lines, exactly repeating. Robotic next to the real ones.
- **Eyes follow the cursor** (3+): the friends' and Pip's eyes trail the mouse half a second late. In phase 4, sometimes one friend keeps looking at where the cursor **was** for 9 s.

### Sin signatures (Part 2k), worse as that friend fades
- **Bo / sloth:** breathing (a slow swell) slows over a long session, and slower still once he fades. Late on, it stops for 3-4 s, then a gasp.
- **Tilly / pride:** the grin widens a pixel at a time, out past the edge of her face, and she swells toward the screen. Posing.
- **Mags / envy:** her eyes and head turn toward the friend you last kept (or the one you lean on most), and stay. Constant in phase 4 once she's faded.
- **Biscuit / gluttony:** chewing, with crumbs that look like dice pips. **Once per file**, right after, a die on the table is missing a pip for that hand.
- **Nib:** a faint tremble, and on rare frames the bangs part to show a child's eyes. *Your message called this Nib / Wrath. I kept the animation but not the label: in Part 2k Nib (June) has no sin, and wrath is the Maker's. The trembling reads as fear, the quiet one holding on.*
- **Pip / needing to be wanted:** every time you hover a Quit button (or move toward the window's close button), Pip leans toward the screen and is **permanently** a little bigger afterwards (saved, up to 12 times). Never mentioned. (THE RULE: leaving feels worse.)
- **You / greed:** in phase 3+, while you hover Quit, the coin counter ticks up by itself, with a soft coin sound. It goes back the moment you move away. When the Ledger first shows the *avaritia* line each session, the cursor leaves a faint trail of little grasping hands for 4 s.

### Dread meter weights
A tipping die adds 15, Bo's gasp 10, Biscuit eating a pip 12, chewing 8, Tilly posing 8. The rest are small enough not to count.

F9 (A: = general): A: sync · A: turn · A: blink · A: smear · A: stuck eyes · A: tip die (on your next roll) · Bo gasp · Tilly pose · Mags watch · Biscuit chew · Pip lean +3 · Greed trail.
Test: `tests/anim_test.gd` (screenshots `tests/shot_anim_*.png`).

## Part 2m: Audit against THE ARC (2026-12-14). BUILT (see "What was built" under v2)

### Where we are now
The story clock moves 2 per real run, so:
- **Cozy lasts about 2 real runs.**
- By **real run 2**, the first picture flash (the table at night) has fired.
- From **real run 3 (phase 2)**, the follower, stares, moving objects and friends fading all start **at once**.
- So the game goes **cute → spooky** in one step. **Beats 2 and 3 don't exist as stages,** and a few beat-6 things (the follower fully seen in `caught()`) arrive in phase 3.

| Beat | Has it now? | Problem |
|---|---|---|
| 1 Omg so cute | thin | ~2 runs. Hiccups start on run 2 and the first flash fires on run 2. Not long enough to get attached. |
| 2 Is that a bug? | mixed in | Hiccups (a die shows 7, the music skips), order/flip/count/cursor, a voice cutting out: all bug-like, but they arrive alongside spooky things. |
| 3 Ok it's not a bug | **missing** | No moment where the game admits it knows. |
| 4 What is going on | good | Ledger, The Replaced, moving objects, Good Day, copy memories, missing stripes. |
| 5 I feel uncomfortable | good, crowded | Sins, autoplay, Pip leaning, greed, stares, Rest. All five discussion ideas land here too. |
| 6 I am scared, help | present, but leaks early | The safe-tune break, the avaritia reveal and runs you didn't play are fine. The follower's `caught()`, pause-menu stares and picture flashes appear too early. |

### Proposed restructure
1. **Beat 1, longer:** real runs 1-4 (about 25-40 min) with **zero** wrongness. No hiccups, no flash, no tally in red. Just the fun loop and the Five.
2. **Beat 2, "Is that a bug?" (about real runs 5-9):** only things that look like *software* bugs:
   - Existing hiccups (a die showing 7, the music skipping a beat).
   - order/flip/count/cursor anomalies.
   - The first voice fading (a sound cutting out reads as a bug).
   - New, cheap bug-looks: one die drawn for a frame as the **magenta-and-black "missing texture" checkerboard**; a sprite a pixel off; Pip drawn *behind* the panel for a moment; one sound clipping off mid-note.
   - No stares, flashes, follower, stain or Latin. The player should half-want to report it.
3. **Beat 3, the admission (once per file, end of beat 2):**
   - The same "bug" happens again (the 7, or the checkerboard die).
   - This time Pip's eyes **slide to it**, then back to you: *"...you saw that?"* Then cheerfully: *"Hehe! Don't look at that one."*
   - Saved flag. It's the hinge: everything spooky unlocks only after it.
4. **Beat 4 (after the admission, until about run 18):**
   - The first picture flash moves here.
   - The follower is **sound only** (footsteps) at first.
   - Stares, the stain, Ledger notes, The Replaced, moving objects, Good Day.
5. **Beat 5 (phase 3-4):**
   - Sins, the animation layer's bigger pieces, autoplay, Pip leaning, greed.
   - The follower's sliver at the edge of the screen.
   - The discussion ideas.
6. **Beat 6 (phase 4, rationed by the big-moment limit):** the safe-tune break, the avaritia reveal, runs you didn't play, and the follower **fully seen once, ever** (instead of on every Glow-out).

**Cost:** mostly moving gates (phase checks become beat checks), plus a new `beat()` helper. New pieces: the admission moment, the checkerboard die, the Pip-behind-panel frame. Medium overall, low risk. Tests need their run numbers shifted.

### Discussion top 5, ranked by the beat it serves
1. **The admission + bug-looks** (new, beats 2-3). The arc can't work without these, so they go first.
2. **Wrong reactions** (beat 2 *and* 5). Early, a cheerful jingle at the wrong moment reads as a sound bug. Later, it's clearly on purpose.
3. **Pip rehearses** (beat 4→5). A line typed and deleted is "what is going on" the first time, and uncomfortable after.
4. **Gratitude for the harm** (beat 5). Complicity.
5. **Too close / the answer already chosen** (beat 5). Intimacy and resisted choices.

### Part 2m (v2): the 11 stages. BUILT 2026-12-14

**The timing curve.** Strict halving across 11 stages collapses: stage 10 would last seconds. Instead the curve comes in **two waves**, each halving: first the slide into "it's not a bug", then the slide into fear. A stage's length is *the gap until the next one unlocks*. Earlier stages' content stays on, so things pile up. Assuming about 6 minutes a run:

| # | Stage | Starts at real run | Time in it |
|---|---|---|---|
| 1 | Omg so cute | 1 | runs 1-4, ~25 min |
| 2 | I love them | 5 | runs 5-7, ~18 min |
| 3 | Is that a bug? | 8 | runs 8-9, ~12 min |
| 4 | Huh... again? | 10 | run 10, ~6 min |
| 5 | Ok, it's not a bug | end of run 10 | one moment |
| 6 | What is going on? | 11 | runs 11-13, ~18 min (second wave) |
| 7 | Is this my fault? | 14 | runs 14-15, ~12 min |
| 8 | I feel uncomfortable | 16 | run 16, ~6 min |
| 9 | I can't stop | 17 | from here on, always |
| 10 | I am scared, help | ~18 | the first big moment, then one per 45 min forever |
| 11 | Did that really happen? | every launch after stage 6 | first ~30 s of a session |

About 1 h 50 m to reach stage 10. Each stage also raises the **intensity cap**: the dread ceiling, and which effect sizes are allowed. The stage is a saved number (`hz.stage`). It advances by runs **and** by events: stage 5 needs the admission to have actually happened.

**Mapping (what exists → where it goes; ⚠ = thin, needs new content):**
1. **Cute:** the dice loop, shop, charms, the Five's chatter, Pip. ⚠ Must be *clean*. Today Bo goes quiet after run 3 and hiccups start on run 2: both move to stage 3.
2. **⚠ I love them:** almost empty (only the favourite question, run 7, which already makes your favourite fade first; keep that as a hidden seed). New: **one small moment per friend** (Tilly cheers your sixes; Bo naps on your die; Biscuit brings you a coin; Nib speaks once, "...thanks for keeping me"), and **a group photo** of you and the Five that goes onto the photo prop. The photo flips face-down later.
3. **Is that a bug?:** hiccups (a 7 on a die, the music skipping), order/flip/count/cursor, the first voice cutting out. New: the missing-texture checkerboard die, a sprite a pixel off, Pip behind the panel, a sound clipped mid-note, **wrong reactions** (a jingle at the wrong moment) as an *audio bug*.
4. **⚠ Huh... again?:** missing. New: the same bug returns with a **pattern**: always on *your favourite's* die (from stage 2), or the 7 shows up twice in one hand.
5. **⚠ Not a bug:** missing. The admission: Pip's eyes slide to the bug, *"...you saw that?"*, then *"Hehe! Don't look at that one."* Once per file.
6. **What is going on?:** the Ledger, fading friends, stain, tally, stripes, the first picture flash, moving objects, follower *footsteps only*, Good Day, The Replaced begins, **Pip rehearses** (typed then deleted).
7. **⚠ Is this my fault?:** pieces only (neglect speeds fading, re-rolls cost Glow, "You picked Tilly... I didn't know it worked like that"). New: the **Ledger starts naming causes** ("Bo's voice, re-rolled 41 times"), plus **gratitude for the harm** in its first, gentle form.
8. **Uncomfortable:** sins, the animation layer, stares, Pip leaning in, **gratitude** (twisted), **too close**, **the answer already chosen**, autoplay, the copy remembering wrong, the follower's edge sliver.
9. **I can't stop:** the quit speech, Pip growing, greed coins, things moved while you were away, **runs you didn't play**, Rest (stopping is allowed, but it costs something).
10. **Scared:** the safe-tune break, the avaritia reveal, the follower **fully seen once, ever**, the sixth-die / wrong-frame / silence scares, pause-menu stare repeats. All rationed.
11. **⚠ Did that really happen?:** a few pieces (moved objects, swaps on return). New: **the false normal.** After stage 6, each launch shows the game as it was in stage 1 (everyone back, clean wallpaper, no stain) for about 30 s, then the real state fades back in with no comment. Pip: *"Welcome back! ...Nothing happened while you were gone. Nothing at all."*

**What was built (2026-12-14):**
- **The story clock is a curve** (`lore.story_of`). Real runs 1-7 = cozy, 8-10 = the bug stages, 11-16 = mystery to uncomfortable, 17+ = the honest end. `main.arc_stage()` gives the stage (1-10). The admission must happen before stage 6.
- **Re-gated content:**
  - Hiccups, and Bo going quiet, now start at stage 3.
  - The first picture flash, stares, moving objects and the stain start at phase 3 (stage 6).
  - Erosion takes only one step (a voice cutting out) before stage 6.
  - The follower is footsteps only until stage 8, then the sliver. It is fully seen **once ever**, at stage 10, as a big moment.
  - Phase 2 effects are bug-like only, and there are no scares in phase 2.
- **`arc.gd`:**
  - Stage 2: the friends' moments (Tilly, Mags, Bo, Biscuit, Nib, once each) and the group photo, which puts the photo on the table.
  - Stage 3: bugs: the missing-texture die, a name a pixel off, Pip behind the panel, the music clipping.
  - Stage 4: the bug again, on your favourite's die.
  - Stage 5: the admission.
  - Stage 6+: Pip rehearses (typed, then deleted).
  - Stage 7: the Ledger's causes, and gentle thanks. Stage 8: twisted thanks.
  - Stage 8+: breath or a mouth click instead of the blip; the answer already chosen ("No" shrinks; "Yes" has focus).
  - Wrong reactions: a jingle when someone fades, a cheer on a loss. Once, as a "bug", in stages 3-7; every time from stage 8.
  - Stage 11: the false normal for ~28 s on every launch from stage 6.
- **Lore:** `tapes.gd` (16 tapes) with the pause-menu Tapes panel and the console's `tapes` / `play`; new photo kinds `desk3am`, `leash`, `thumb`, `printout` (film grain, date stamp, paper texture); `june_version.gd`; JUN climbing; the secret title; new Maker log lines; tape 031 → "...please don't go." in the quit speech at stage 9.
- **F9:**
  - Stage jumps: Stage 2 / 3 / 6 / 8 / 10.
  - Arc pieces: Bug · Bug again · Admit · Group photo · Love · Rehearse · Thank · False normal.
  - Lore: All tapes · June's version · Secret title · JUN +1 month · Follower seen.
- **Not built:** the STAY code in the Ledger, and the tally Morse pattern. The Ledger's entry names don't spell anything without renaming them.
- Test: `tests/arc_show.gd` (saves the `tests/show_*.png` screenshots).

**Voices (2026-12-14):** human recordings (the user records them; the script with directions is `docs/voice-script.md`), degraded at RUNTIME by `scripts/voice.gd`, never baked into the files.
- **Files:** drop them in `game/audio/voice/raw/` as `pip_<id>.wav`, `june_memo_<nnn>.wav`, `june_memo_031_dontgo.wav` and `maker_log_<nn>.wav`. Missing files fall back to the blip voice; a tape without a file is text only.
- **Matching:** Pip's line is matched by its text (35 voiced lines). Every other line keeps the blip.
- **Pip by stage:**
  - Stages 1-2 (and 11): clean and warm.
  - Stage 3: one crackle. Stages 4-5: a skipped syllable.
  - Stage 6+: a real bitcrush (sample-and-hold plus fewer bits) on a copy of the sound, then the "VoiceRec" bus: lo-fi distortion, low-pass, a bass shelf for "too close to the mic", pitch wobble, slowed, dropouts.
- **June's tapes** follow their own curve: cheerful, tired, whispered, the last one. Tape 032 is the game's music in an empty room.
- **Lore:** without `pip_dont_go.wav`, Pip's "...please don't go." is June's own line from tape 031, pitched up into Pip.
- **Pitch knobs:** `PIP_PITCH` and `JUNE_PITCH`.
- **F9:** Voice line > / Voice stage > / Voice play.
- **Test:** `tests/voice_test.gd`, with placeholder WAVs made in user://.

**Staying fresh in the endless part (stages 8-10):** fewer, bigger, new. Each big moment fires once (the held-back deck). Worn tricks fade by `seen`. After the deck runs out, **calm runs slowly become more common.** Relief that keeps growing turns uncanny ("why is it so quiet now?").

**Pip lines, sweet → unsettling (in-game data only):**
1. "Hi! I'm Pip, and these are my friends! Let's roll!" · "Ooh, a pair! You're good at this!"
2. "Tilly says you're her favourite. Don't tell the others! Hehe." · "You always keep Bo for last. He likes that." · "Round %d again! We're a good team, huh?"
3. *(Pip doesn't notice the bug.)* "Hehe, sorry! I'm still learning!" · "Was that the music? It's old. Like me! Hehe."
4. "That one's always a bit funny. Don't worry about it." · "...Did it do it again? Nope! Me neither!"
5. "...you saw that?" · "Hehe! Don't look at that one."
6. "Who were we talking about? ...Never mind! Roll!" · "Bo's just tired. He's tired a lot now."
7. "You re-rolled Bo %d times today. ...That's okay! He's used to it." · "It's funny. The ones you lean on get tired first."
8. "Thank you for keeping Tilly so much. She doesn't smile any other way now." · "I like it when you're this close." · "You'll stay, right? ...Right."
9. "If you go, who rolls for them?" · "Last time you left, I counted. %d hours." · "One more. Then you can go. I promise."
10. *(Few words.)* "...I thought this one was safe." · "Don't look at the door."
11. "Welcome back! ...Was I somewhere? I don't remember." · "Nothing happened while you were gone. Nothing at all."

## Part 2o: You are the product · the Five, loved then killed · Pip takes your hand (2026-12-14). BUILT (test: tests/friends_show.gd; F9: Puppet inside/real, Kill <friend>, Friend talk, Dashboard, Help button, Product line)

**The idea.** The game was never for you. You were what it was for. The friends were bait, your hours are the number on his dashboard, and nothing you press matters. Then Pip uses your own hand to prove it.

**1. The Five, made lovable (stages 1-5): `friends.gd`.** Each one has a small story that moves one step per run, so you look forward to them.
- **Bo** tells one long story about "when dice only had four sides" and never gets to the end.
- **Tilly** keeps a sixes scrapbook: "at 100 I'm making you a crown!"
- **Mags** gives you pop quizzes, and keeps doing the math.
- **Biscuit** finds you coins (+1 now and then), and you can pet him: hold the cursor on him for a second and he wags.
- **Nib** says one more word each run: "h-hi." → "hi." → "hi, friend." → "i like it when you stay."

**2. How they die (when a friend reaches "gone").** Pip does each one, once per file. Nothing graphic; the horror is in how gentle Pip is about it.
- **Bo:** mid-story ("...and then your grandma said-"). Pip: "Shh. Bo's tired." His pips close one by one, like eyes. The "z z" keeps going over his empty face for the rest of the run. Pip: "He's just napping. Let him nap."
- **Tilly:** "Last one for the scrapbook! Pose!" The flash goes off, and she's frozen in the pose, grin too wide. She never moves again. Pip: "Hold still! ...Perfect. Now you'll look like that forever."
- **Mags:** she worked it out ("every two runs, one of us goes, and it's always the one you-"). Pip: "Mags. Stop counting." Her line keeps counting, faster, the numbers go wrong (8 8 8 8), then stop. Her name becomes "#3". Pip: "Numbers are all she ever was."
- **Biscuit:** he whines at a little door that wasn't on the table before. His die walks to it and out. The door shuts. Scratching later. Pip: "He got out. That happens. ...Don't go after him." (June, Jan 9.)
- **Nib:** she whispers "it's not your fault. it's h-". Pip slides out of its corner and sits on her die. When Pip moves back, the die is blank and Pip is a little bit lavender for the rest of the game. Pip: "She's with me now. She was always a little bit me."

**3. Pip takes your hand (stage 8, once ever): `puppet.gd`.** "Can I borrow your hand? Just for a second."
- **Your real cursor** is dragged across your real screen (moved, never clicked). It pulls against your hand: you can fight it a little, and it pulls back.
- **The fake alt-tab:** the game window minimizes and a plain desktop window opens: `receipt.txt`, the game's OWN window.
- **The form:** "I, <name>, give <your favourite friend> to Pip in exchange for 3 coins." Your cursor scribbles your signature, then goes to SIGN.
- **Let go (Esc) and it's signed anyway:** "It doesn't matter if you let go. It never mattered." (Useless.)
- **After:** back to the game. That friend's death scene plays. The Ledger reads "Tilly - sold by you for 3 coins (signed)", and +3 coins. Pip: "You signed it. Your handwriting is so cute."
- **Hard rules:**
  - Nothing outside the game is clicked, typed in, read or changed. The grab lasts 9 s at most.
  - "Pip can leave the window" off → the same scene plays inside the game window with a drawn cursor.
  - Tests never move the real cursor.

**4. You are the product / you're useless: `product.gd`.**
- **Play time** is counted (per file and overall). It's also how we check the 6-10 hour goal.
- **The dashboard** (stage 6+, now and then): the side panel flips for 2.5 s to the Maker's view: USER #0001 · <name> · session 2h 14m · retention 94% · friends spent: 2 · est. value $0.04 · STATUS: STILL HERE. Pip: "Did you see something? Don't worry about it."
- **Pip's lines** (stage 7+): "Dad said if something's free, you're what's for sale." · "You're my favourite number." · "The friends were never for you. They were bait. You're the fish! Hehe. Fish."
- **The Help button** (stage 7, once): a friend begs "help me!" and a Help button appears. It fills to 99% and stops. Pip: "That button isn't connected to anything. Most of them aren't."
- **New Maker tape m04:** "users aren't customers. users are inventory."

**Alive and too real (2026-12-14):**
- **The table moves on its own** (`props.gd`): steam from the cup leans toward you, then toward Pip; the pencil rolls; the photo glints, and shivers when it's face down; a tipped cup drips into a puddle that never dries; everything jumps when you roll.
- **The door:** after Biscuit, a half-there door stays at the edge of the table, sometimes creaks open onto black, scratches, and slams.
- **The side panel** (`sidebar.gd`): hearts beat (a cute wave early; one lub-dub later, faster with dread); a lost hand pops; used rolls tumble; the coin flips.
- **Stage 9:** the hearts, dice, coin and cursor are real (`real_art.gd`; photos from `game/art/real/`, see `docs/photo-list.md`) and you can hear the heartbeat.
- **Stage 10:** Pip is a photograph (real eyes and mouth if photographed).
- **The fake ending:** Pip climbs up, grabs the credits and tears them in half. Then: "I can't stop. There's no button for stopping. June drew one. He took it out. So you don't get to stop either."
- **The signature** on the receipt is real cursive, generated from your name and always the same, so it's yours.
- **Test:** `tests/alive_show.gd`.
- **Real photos in:** `game/art/real/` has the user's pip_eye, pip_mouth and hand_point. At stage 10, Pip is a featureless face wearing the real eye twice (once mirrored) and the real mouth, and the mouth bends with the expression. From stage 9, the cursor is the real hand, and it clicks at the fingertip.
- **Pip tears its old face off** (`pip_morph.gd`):
  - When: every time Pip's look gets worse (once per new form, saved in answers["pip_form"]), and whenever Pip gets angrier during the quit speech.
  - The scene: a paw grabs, the face rips off in 3 chunks with raw, wet flesh underneath, blood sprays and stains the table, Pip screams (red "AAAA"), the stage shakes, and the rest sloughs off. Then, calmly: "There. That's better."
  - Test: `tests/morph_show.gd`.
- **Knocking in YOUR room** (`knock.gd`):
  - From stage 4, once after about 4 min, then every 7–18 min, only at a quiet moment.
  - It plays one of three takes of the user's own knuckles, `audio/knock/own0-2.wav` (until 23 December a recording nobody could trace), on its own bus, so it reaches both ears with none of the game's effects.
  - Nothing reacts. Later, Pip sometimes asks: "...Did you get that?"
  - Without the file, it falls back to a knock built in code.
  - The recording's licence is UNKNOWN (soundboard clip): replace it or record your own before selling.
- **The receipt is now a contract:** MASTER COMPANION TRANSFER, LICENSING AND PERPETUAL RETENTION AGREEMENT, form 4812-B, about 3,500 px and six pages.
  - Contents: recitals, 13 sections and a Schedule A.
  - Pip drags your hand down through it as it scrolls, about 14 s: initials in 3 boxes, ticks in 3 checkboxes ("I understand that I am the product." / "...that this is fine." / "Pip may hold my hand."), then your signature, then SIGN. Pip's pink witness signature is already there.
  - Red asides at the bottom: "skip skip skip. nobody reads this part."
  - Real mode keeps the 9 s limit on your real cursor: after that, Pip lets go and the pen keeps signing by itself. Esc lets go at once, and closing the window ends it.
- **Biscuit's door fix:** he walks up beside the door, then goes INTO the doorway, which clips him at the frame. No part of the die shows outside it.
- **Pip's face rips** now use their own sound ("flesh": stretch, tear, wet slap, drips; pitched differently each time).
- **Pip's scream gets worse each time** (`scream.gd`): a voice built from a throat, resonances, breath and strain, driven by "agony" (Pip's form, plus 0.12 per earlier rip).
  - First rip: a hurt puppy: three sharp yips, then a long nasal whimper (~1.1 kHz). The bubble says "Ow! Owie! Ow ow ow!".
  - Then: a wavering cry and a gasp.
  - True form: a deep, rough man's scream (~265 Hz) that cracks, a ragged gasp, a second scream, then choking sobs and vocal fry.
  - Listen: `game/tests/hear_scream_1..4_*.wav`. F9: Rip: innocent / crying / true form.
  - Real recordings win if present: `audio/scream/scream_1..4` (.ogg/.wav/.mp3, mild to worst).
- **The music's whole life** (audio.gd `set_dark`, set each run from the stage):
  - Stage 1–2: a little high and fast (1.08×).
  - Each stage after: slower, lower, more muffled, more reverb (down to 0.76×). From stage 7 there's an echo off far walls.
  - Stage 8+: the songs are gone. What's left is Pip's own title song: same notes, same key, slowed about 9× and TWO octaves down (music_gen `_slowed`; overtones so it still reaches small speakers). Long tones swell out of nothing and fade about every 5 s, it's near-silent a fifth of the time, and a low hum comes and goes. No performance and no drama: the song is still going after everyone has left. It sinks from 0.9× to 0.62× by stage 10 (the tune ends up around 80–160 Hz). (The cello version was cut as too "dramatic movie".)
  - The game's own sounds get a growing room too (the "Fx" bus).
  - The false normal snaps it all back to bright.
  - Test: `tests/music_dark_test.gd`. F9: Music darker >.
- **Sounds out of nowhere** (`ambience.gd`):
  - From stage 6, every 25–200 s (more often when darker): a floorboard creak, footsteps (closer…), a drip, a chair scrape, a breath right at one ear, a glass clink, a door shut somewhere, a phone buzzing on a table.
  - Stage 8+: far voices through the walls: someone shouting "help!"; a woman shrieking (~1.1 kHz, about 7 s, two long screams); a man far underneath (very deep and gravelly, with a second voice an octave below, about 9 s).
  - Each sound gets distance, a room and a side.
  - Real recordings join the pool from `audio/ambience/` and get the same treatment. In use now: 8 CC0 files from the user's Game Jam Audio Kit (glass break, wood breaks, footsteps, a fall, a scrape, a water impact; licence copied next to them). The kit's paper_open plays when Pip's contract opens.
  - Listen: `tests/hear_nowhere_*.wav`, `tests/hear_music_slowed.wav` (raw) and `hear_music_slowed_ingame.wav` (as at stage 10). F9: Sound from nowhere.
- **The CC0 Game Jam Audio Kit, everywhere it fits** (licence in `audio/kit/` and `audio/ambience/`; commercial use OK, no credit needed):
  - Layered onto the game's own cute sounds via `audio.kit()`: round won → victory, next round → player_win, run lost → player_loss, shop buy → unlock, coins → pickup_02. These follow the music's pitch, so the victory jingle slows and sinks as the game rots.
  - Menu buttons → click sounds.
  - A friend dies → player_leave ("someone has left").
  - Pip asks for your hand → reveal_riser; Esc in the contract → escape_key; the contract opens → paper_open.
  - The help button → ticks, then error.
  - The fake ending → achievement plus fireworks under the credits, before Pip rips them.
  - Pip's paw → air_whoosh.
  - Out of nowhere → glass break, wood breaks, footsteps, running, a fall, a scrape, water.
  - Left out: guns, explosions and lobby music (wrong world).
  - Test: `tests/kit_test.gd`.

## Part 2n: Lore, darker and found like FNAF (2026-12-14). BUILT (pass 1 + most of pass 2)

**The FNAF rule:** harm to June is never shown. The trauma is what the player pieces together. June's face is never shown clearly (out of frame, turned away, a thumb over the lens).

### A clash to settle first
- The suggestion included **illness clues** (a hospital wristband, a drawing of the Five around a bed).
- But the lore is already settled in lore-walkthrough: **2020-01-09, June went out alone at night after Biscuit got out, and was killed by a drunk driver.** *"Her father told police he did not hear her leave the house."*
- story.md still says "illness or abandonment, ambiguous". That's out of date and should be updated to match.
- **Proposal:** drop the illness clues. Point the clues at *that night* instead:
  - 3 AM timestamps (he was awake, working).
  - Biscuit's leash missing from its hook in a photo.
  - The pink mitten.
  - A crayon drawing of the Five **waiting by a door**.
- The ambiguity that stays is *why he didn't hear her*. The answer is the game.

### Darker (what's new)
1. **Pip's begging line is June's last memo.** Pip's "please don't go" (quit speech, stage 9) is made from `voice_memo_031`, the last one, found late:
   > *"dad? biscuit got out. ...can you come with me? it's dark. ...dad. please don't go back to the computer. please don't go."* (a chair creaks; typing resumes; a door, far away)
   
   The game begs *you* with the exact words she begged *him* with, and he didn't listen.
2. **The memos degrade** (numbered, found out of order):
   - 001-009 cheerful ("pip says goodnight!").
   - 010-020 tired.
   - 021-030 whispered, so as not to bother someone who's working ("i'm being quiet. you can keep going").
   - 031 the last.
   - **032 is dated after Jan 9: only the game's music, in an empty room, for 40 seconds.** This matches the 2020-02-14 memory ("He left it running").
3. **JUN still climbs.** 4,813 already exists; now it *keeps* climbing. Every ~30 real days since this save was created, the title screen's JUN score goes up by one. Never explained. Three theories, all supported:
   - the Maker kept playing her save;
   - D.H. found her save;
   - Pip plays it, so she's never alone.
4. **The Maker's notes get worse,** with new lines in his log after Jan 9:
   - *"servers stay up. retention holds without J."*
   - *"~~she would have wanted~~"* (crossed out, nothing after it).
   - *"DAU 1. it's me. i'm the 1."*
5. **Purposeful contradictions** for fans to argue about:
   - Mags: the Ledger says "mom who left"; one memo says "mom's in heaven, dad says".
   - The Maker's log says Jan 8: *"one more build"*. Memo 031 has Jan 9's date, but his commit log shows a build at 03:12 on Jan 9.

### Discovery, FNAF-style (fragmented, theory-bait)
- **Recordings:** memos and the Maker's dev-log voice notes become **tapes**, unlocked out of order: one per stage milestone, one per Good Day, one per ending, one hidden in the minigame. Played through the existing console (`play 031`) as text plus a sound bed.
- **Rare secret screens** (stage 6+; 1 in ~150 launches; at most one per day):
  - The wrong title screen: **"LUKY LITEL DICE by june"** in crayon letters, 3 seconds.
  - Or the title with *nobody* at the table.
- **The hidden minigame, "June's version":** a crude crayon version of the game she "made". The Five are drawn by a kid and Pip has no face yet. It's slow, sweet and broken, and its last screen holds a tape. **The code: score exactly 109 points in one hand (1/09, the date).** It's rare by chance, but players can find and aim for it once someone posts it. Backup entry: typing `jun` in the console after the 2020-01-09 memory.
- **Solvable codes:**
  - The first letters of the Ledger's crossed-out entries, read in order, spell **STAY**. (We control the order of erosion, so we can rig it.)
  - The tally groups of seven hide a Morse-like pattern on one rare run.
  - The memo numbers that are *missing* from the set (007, 019, 026) are dates.

### Realism goes into the artifacts, not the characters
Characters stay cute-with-uncanny (Part 2h: mismatch beats realism). The **documents** are realistic, like FNAF's newspaper clippings:
- Photos: June and her dad, from behind; the bedroom; the Maker's desk at 3 AM; the polaroid with a thumb over the lens.
- Scanned crayon drawings with paper grain, tape and a scanner-lid shadow.
- A dot-matrix printout of his metrics (tractor-feed holes, faded ribbon).

All of this can be done in code now: `photos.gd` already has grain, vignette and washed colour. Add paper texture, tape, scan shadows, film dust and a dot-matrix font look. Then **a human artist replaces them later** (brief: `docs/art-brief-lore.md`).

### On the 11 stages
| Stage | Lore that lands |
|---|---|
| 1-2 | Nothing new. The JUN high score is just there. Memo 001 is the cute "pip says goodnight!" (if you find the console early) |
| 3-5 | The JUN score blinks once (a "bug"). Stage 5's admission can quote a memo: *"...you saw that? She used to see it too."* |
| 6 | The first tapes (cheerful memos); crayon drawings on the wall; the metrics printout on the back of the photo prop when it flips |
| 7 | The Maker's retention notes (you're doing what he designed); tired memos; the Ledger's STAY code starts forming |
| 8 | Whispered memos; the desk-at-3-AM photo; the minigame is findable |
| 9 | **Memo 031** recontextualizes Pip's "please don't go" in the quit speech |
| 10 | 2020-01-09 (exists); memo 032 (music in an empty room); The Last Entry |
| 11 | JUN climbing on the title; secret screens; contradictions to argue about |

**Cost:** medium-large. The new pieces are the tapes system, memos 001-032 text, the minigame, the secret title, the photo artifacts, the codes, and story.md updates. Writing is the biggest part. Could be built in two passes: (1) tapes, memos, 031/032, JUN climbing, story.md; (2) the minigame, codes and new artifacts.

## Part 3: Our horror, the unexplored angle

**Core fear: "My enjoyment is the thing causing harm, and I can't stop."**

Most horror asks *what is trapping me?* Ours asks **what am I trapping?**

Pillars:
1. **Complicity through the loop.** Each run the player starts costs the host something. The host cheers you on anyway, because that's what they were made to do. Stopping might be the only kind choice, but the game is fun, and the numbers keep going up.
2. **Eerie erosion.** What the runs cost is *visible loss*: a dice face, a colour, a note of the music, a letter of the host's name, a memory the host mentions once and then never again. No monster. Things just go missing, permanently.
3. **Being known, honestly.** The game notices your real in-game habits ("You always keep the sixes." "That was your 40th run."). Only real data from the game itself, never the PC.
4. **Kindness as threat.** The host is never cruel. Their gratitude and devotion become unbearable.

Open questions (for later, together):
- What *is* the host? (A person? A memory? Something the dice were made from?)
- Does stopping do anything? Is there a way to "win" by not playing, and does the game ever admit it?
- What does the player lose, if anything, or is all the loss the host's?
- How do we make the slow erosion noticeable without explaining it? (Maybe a "collection" screen of things that used to exist?)

## Part 4: First prototype goal
Core loop only (roll, keep, re-roll, score, shop, rising targets, run ends) plus the cute host, plus **one** permanent erosion: after N runs, one dice face is gone forever, and the host never mentions it.

---

Sources (survey of games):
- https://indiesagas.com/fear-friday-psychological-horror-without-jump-scares/
- https://www.itechguides.com/indie-horror-games-for-slow-burn-fear-not-constant-jumpscares/
- https://indiecator.org/2025/10/29/10-indie-horror-games-that-really-got-under-my-skin/
- https://www.gamedeveloper.com/design/how-world-of-horror-showcases-the-quot-horror-roguelike-quot-
- https://www.gamedeveloper.com/design/roguelike-lessons-horror-games-need-to-learn
- https://www.pcgamer.com/world-of-horror-review/

Sources (cute horror study):
- https://twistedvoxel.com/cooking-companions-review/
- https://www.theouterhaven.net/cooking-companions-review-ps5-let-them-cook
- https://opencritic.com/game/18515/cooking-companions
- https://store.steampowered.com/app/1263230
- https://screenrant.com/things-dont-know-spookys-jump-scare-mansion/
- https://kotaku.com/spookys-house-of-jump-scares-is-cute-yet-terrifying-1721138644
- https://tvtropes.org/pmwiki/pmwiki.php/NightmareFuel/SpookysJumpScareMansion
- https://en.wikipedia.org/wiki/Spooky%27s_Jump_Scare_Mansion
- https://backloggd.com/reviews/everyone/eternity/recent/spookys-jump-scare-mansion-hd-renovation/
- DDLC, OMORI, Pony Island: from Claude's own knowledge of the games
