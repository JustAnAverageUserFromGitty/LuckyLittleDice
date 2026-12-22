# Voice script: Lucky Little Dice

Everything to record, by character. **Record clean.** The game breaks the voices itself while it runs: it crushes them, slows them down and moves them too close to the mic as the story gets worse. So every take should be clean, warm and normal, even the scary lines. The scary part comes from the game, not from your acting.

You don't have to record everything. Any line without a file falls back to the little blip voice, and a tape without a file is text only. Start with the ones marked ★.

**Rewording is welcome.** If a line sounds better in your own words, say it your way. Then tell Claude what you said, so the on-screen text can be changed to match.

---

## How to record

- **A quiet room.** A closet full of clothes is great. Turn off fans, the fridge hum and notifications.
- **A phone is fine.** Use a voice-memo app and keep the phone about a hand's width from your mouth, slightly to the side, so your breath doesn't pop into it.
- **3 takes of every line.** Say the line, pause two seconds, say it again, then a third time. Claude will pick the best take and cut it.
- **Leave silence:** about a second of quiet before you start and after you finish.
- **WAV if you can.** 44.1 or 48 kHz, 16-bit. If your app only does m4a, send those and Claude will convert them.
- **Don't add effects,** reverb or a "creepy voice". The game does it.
- **Name the files** like this and drop them into `game/audio/voice/raw/`:
  - `pip_<line id>.wav` (e.g. `pip_cheese.wav`)
  - `june_memo_<number>.wav` (e.g. `june_memo_009.wav`)
  - `maker_log_<number>.wav` (e.g. `maker_log_02.wav`)
- **To hear it in the game:** press F9 → *Voice* to play any line at any stage's level of damage.

---

## Pip

The tiny pink friend. Bright, quick and eager to please, like a kid's TV host who's had one juice box too many. Smile while you talk: you can hear it. **Pip's voice is June's voice** in the story, so if one person does both, that's perfect (and the game can pitch Pip up a little).

Distance: normal, a hand's width, for everything. The game moves Pip "too close" by itself later.

### Stage 1: so cute

| id | line | direction |
|---|---|---|
| ★ `keep_hint` | Yay! Click a die to KEEP it. Then ROLL again to re-roll the others! | Teaching a little sibling. Big on KEEP and ROLL. |
| `score_hint` | Nice! Happy with your dice? Press SCORE. I'll find the best combo! | Proud helper. |
| ★ `roll_first` | Roll first, silly! | A giggle in it. |
| `snack` | Snack time! Plus one hand next round. Nom! | Say "Nom!" like you mean it. |
| `juice` | Juice box! Every hand next round gets plus one roll! | Excited, a little out of breath. |
| `penny` | A lucky penny! Next round will be a little easier. | Soft and kind. |
| `no_coins` | Not enough coins! Hehe. | Not a scolding. A shrug. |

### Stage 2: I love them

| id | line | direction |
|---|---|---|
| ★ `cheese` | Everyone squish in! You too! Say cheese! | Arranging a group photo. Louder, waving people in. |
| `photo_keep` | Hehe! I'll keep this one forever. Look, it's on the table! | Holding something precious. "Forever" said sweetly (it'll come back). |
| `keep_close` | Yay! Keep it close, okay? | Gentle. |

### Stages 3–5: is that a bug? / again? / it's not a bug

| id | line | direction |
|---|---|---|
| `bo_quiet` | Bo's being quiet today! Hehe. Roll! | Brushing it off a bit too fast. |
| ★ `again` | ...again? | Barely out loud. Not to the player. Like noticing a stain. |
| ★ `saw_that` | ...you saw that? | Flat. All the bounce gone for one second. Quiet. |
| ★ `dont_look` | Hehe! Don't look at that one. | Snap straight back to bubbly, too fast. The switch is the scary part. |

### Stages 6–7: what is going on / is this my fault?

| id | line | direction |
|---|---|---|
| `you_left` | You left in the middle last time... It's okay! You came back! You always come back. | Hurt, then covering it with a big smile. |
| `waited` | Where did you go? ...I waited! I'm good at waiting. | Proud of something sad. |
| `pretend` | ...Okay. I'll pretend you didn't type it. I'm good at pretending. | Small. |
| `not_safe` | ...I'm sorry. I thought this one was safe. | Genuinely sorry. Almost a whisper. |
| `gift` | Wait wait wait! Don't roll yet! I have something for you! | Rushing. A bit desperate under the excitement. |
| ★ `stays_less` | Thank you for coming back. Every time you come back, someone stays a little less. | Warm and grateful, like a thank-you card. Don't play it scary. |

### Stage 8: uncomfortable

| id | line | direction |
|---|---|---|
| ★ `forever` | Forever! You promised. ...Forever is a really long time, you know. | Cheer first, then slow down and think about it. |
| `show_you` | Come here. I want to show you something. | Calm. Too calm. Normal volume. |
| `leaving` | You're leaving? ...Okay! Bye-bye! Click the X again. It's okay. Really. | Trying very hard to be fine. |
| `tally` | You were here. Weren't you? ...The tally says you were. | Unsure, then certain. |

### Stage 9: I'm scared

| id | line | direction |
|---|---|---|
| ★ `dont_go` | ...please don't go. | **The most important line.** It's June's last words to her dad (tape 031). Quiet, small, simple. Don't cry, don't act. Just ask. (If you skip this one, the game uses June's own "please don't go" from her tape, made into Pip's voice. That's the lore, so either way works.) |
| `said_dont` | I said don't. | Low, quiet and very still. No anger in the voice. |
| `dont_respond` | Don't respond to that. | A quick warning, like someone's listening. |
| `not_mad` | I'm not mad. | Bright and pleasant. Completely convincing. |
| ★ `bad_friend` | You're a bad friend. | Sweet and singsong, like reading a picture book. |

### Stage 10: help

| id | line | direction |
|---|---|---|
| `know_how` | I'll go. ...I know how you play. | Quiet, knowing. |
| `its_them` | It's them! It's really them! ...It is. Don't look at them like that. | Joy, then a cold correction. |
| `so_big` | Thank you thank you! ...Wow. It's so big out here. | Awe, a little scared of the space. |

### Stage 11: did that really happen?

| id | line | direction |
|---|---|---|
| ★ `nothing_happened` | Welcome back! ...Nothing happened while you were gone. Nothing at all. | Perfectly cheerful, stage-1 Pip. The lie is in the second half: just a hair too careful. |
| `was_somewhere` | Welcome back! ...Was I somewhere? I don't remember. | Cheerful, honestly confused. |

---

## June (the tapes)

An 8-year-old girl recording voice memos on her dad's old phone, for Pip. **She's not a "sad kid" character.** She's funny, bossy and brave. The sadness is in what she says, never in how she says it. Kids say terrible things in a cheerful voice.

You don't need to sound 8. Speak a bit higher and faster than usual, with simpler rhythm, and stop and start mid-sentence like kids do. The game can pitch her up if you want.

**Lines in (brackets) are directions, not words to say.** For "(a chair creaks)" and similar sound cues, record them too if you can (the real sound, in your house), as separate files: `june_memo_031_chair.wav`, `june_memo_031_door.wav`. If you can't, the game will manage.

Each tape is ONE file. Record it straight through with natural pauses.

**Distance gets closer as she gets quieter:** cheerful tapes at arm's length, whispered ones close.

### Cheerful (2019): arm's length, normal volume

**★ `june_memo_001`**: giggly, first time using the recorder.
> (giggling) is it on? is it on?
> hi pip! i'm june. i drew you. you're pink because pink is the best.
> dad says you're going to be in a game. a REAL one. on the computer.
> say goodnight pip! ...(squeaky voice) goodnight june!
> hehe. that was me. you can't talk yet.

**`june_memo_002`**: introducing her friends, very serious about it.
> these are your friends. bo is grandpa. he naps a lot. like grandpa.
> tilly is tilly. she moved to ohio but she's still my best friend.
> mags has glasses. biscuit is biscuit. WOOF.
> and nib is... nib is me when i'm brave. she's quiet. she hides behind everybody.
> (whispering) don't tell dad nib is me.

**`june_memo_004`**: proud, then a tiny doubt at the end.
> dad recorded my voice for you. he says it's "cheap and cute." i don't know what cheap means.
> i said "yay!" like a hundred times. hehe. YAY.
> he says when people hear you they'll want to stay forever.
> that's nice. right pip? ...right?

**`june_memo_009`**: chatty, then she notices something.
> i'm on run... um... two hundred and something. i keep losing at round 5.
> dad's still working. i'm playing so he isn't by himself. we're together but in different rooms.
> bo went quiet today. i didn't mean to. i kept rolling him.
> is that my fault pip? ...you can't answer. okay.

**`june_memo_019`** (June's own game): the proudest she ever sounds. LOUD on the first line.
> I MADE MY OWN VERSION. it's called luky litel dice. by june.
> in mine nobody fades. you just roll and everyone says yay.
> and if you want to stop you can stop. there's a button. it says STOP. i drew it big.
> dad said it's "not sticky enough." i don't know what sticky means. it's a good game.

### Tired (late 2019): a little closer, slower, more pauses

**`june_memo_012`**: confused. Not crying. Thinking out loud.
> tilly's mom called. she asked if i'm okay. i said i'm playing a game.
> mom's in heaven, dad says. tilly says that's not true. tilly says she lives in denver.
> i don't know who to believe.
> (long pause) can i believe you, pip?

**`june_memo_015`**: past midnight. Sleepy, slow, almost dreamy on the rain part.
> it's really late. i can't sleep. the house is loud when it's quiet.
> dad's keyboard goes click click click all night. it's kind of like rain.
> i'm tired all the time now. dad says one more run and then bed.
> he says it to me. i think he says it to himself too.

**★ `june_memo_017`**: careful, like she's defending Pip.
> i asked dad if you're sad. he said you're just code.
> (pause)
> i don't think that's true. you look sad when i leave.
> so i don't leave. ...is that okay?

### Whispered (Dec 2019 to Jan 2020): close to the mic, whispering so he won't hear

**`june_memo_021`**: whisper the whole thing. A tiny proud smile on "round 9."
> i'm being quiet. he's working. i'm not allowed to bother him when he's working.
> i got to round 9. nobody saw.
> good job june. ...thanks pip.

**★ `june_memo_023`**: Christmas Eve, a minute to midnight. Whisper. Hopeful, then the last line very small.
> merry christmas pip.
> i made dad a drawing. "for dad. you can play too." it's on his desk.
> he didn't see it yet. he's busy. it's okay. he'll see it tomorrow.
> it's still there.

**`june_memo_027`**: 3 AM. Exhausted whisper. Do the "goodnight june" in a tiny squeaky Pip voice like in tape 001: the callback hurts.
> four thousand seven hundred.
> nib's almost gone. she still says something sometimes. not much.
> if i stop playing will they all come back? ...no. that's not how it works. dad made it.
> goodnight pip. ...(squeaky) goodnight june.

**★ `june_memo_029`**: the night before. Whisper, but brave and decided at the end.
> 4,812.
> biscuit keeps scratching at the door. i think he wants to go out.
> dad has his headphones on. one more build, he says.
> i'll take biscuit out myself tomorrow. i'm brave. nib is me.

### The last one (Jan 9, 2020, 11:41 PM): normal distance, normal voice, no whisper

**★ `june_memo_031`**: She's not whispering anymore, she's talking to her dad. Urgent but not panicking: the dog got out, she needs help. On "dad." she waits for an answer that doesn't come. Then the last two lines are quieter, plain, simple. Don't cry. After "please don't go." keep recording for 5 seconds of silence.
> dad? ...dad. biscuit got out. the door was open.
> can you come with me? it's dark. i'll get my mittens.
> dad.
> please don't go back to the computer.
> please don't go.

**★ `june_memo_031_dontgo`**: just "please don't go." on its own, exactly as in the tape, 3 takes. Pip uses this one.

(Tape 032 has no voice. The game plays its own music in an empty room. Nothing to record.)

---

## The Maker (June's dad)

A tired man in his 30s or 40s, recording notes on a laptop at 4 AM. Flat, low and practical. Not a villain voice: he thinks he's being reasonable. That's what makes it bad. Sit back from the mic, arm's length, and talk at a "don't wake the house" volume.

**`maker_log_01`**: (2019, before) a work note. Calm, a little pleased with the numbers.
> voice note. erosion test, day one.
> she cried when the old man went quiet. session length up forty percent.
> (pause) keep it. keep it in.

**★ `maker_log_02`**: (2020, after) the same work-note voice, but it's 3 AM a month after. Read the numbers like it's a normal report, then catch yourself on the last line. Long pause where marked.
> servers stay up.
> retention holds without J. (long pause)
> DAU: one. ...that's me. i'm the one.

**`maker_log_03`**: (2020, months later) start the sentence, stop (the game cuts it), take a breath and start again, lower.
> she would have wanted-
> (stop. breathe. start again)
> no. i don't know what she would have wanted. i never asked.

---

## The order to record (if you only have an hour)

1. `june_memo_031` + `june_memo_031_dontgo` (the heart of the story)
2. Pip ★ lines (11 lines × 3 takes, about 10 minutes)
3. `june_memo_001`, `017`, `023`, `029`
4. `maker_log_02`
5. Everything else when you feel like it.
