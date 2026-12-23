extends Node
## TAPES (horror-notes Part 2n): June's voice memos and the Maker's voice notes, found out of order,
## like FNAF's phone calls. The memos get worse over the timeline: cheerful, then tired, then whispered
## (so as not to bother someone who's working), then the last one, then one that is only music.
## Harm to June is never shown. The player pieces it together.
## Numbers missing from the set (007, 026) are never found. 019 is inside "June's version".

const L := preload("res://scripts/lore.gd")

const TAPES := {
	"001": {"d": "2019-03-04 19:02", "who": "june", "t": [
		"(giggling) is it on? is it on?",
		"hi pip! i'm june. i drew you. you're pink because pink is the best.",
		"dad says you're going to be in a game. a REAL one. on the computer.",
		"say goodnight pip! ...(in a squeaky voice) goodnight june!",
		"hehe. that was me. you can't talk yet."]},
	"002": {"d": "2019-03-11 18:40", "who": "june", "t": [
		"these are your friends. bo is grandpa. he naps a lot. like grandpa.",
		"tilly is tilly. she moved to ohio but she's still my best friend.",
		"mags has glasses. biscuit is biscuit. WOOF.",
		"and nib is... nib is me when i'm brave. she's quiet. she hides behind everybody.",
		"(whispering) don't tell dad nib is me."]},
	"006": {"d": "2019-05-06 16:12", "who": "june", "t": [
		"we had to get in groups of five. i was the one left.",
		"tilly said we could both be number four. she wrote it on our hands.",
		"i drew another chair on the back of dad's paper.",
		"if you're playing this, that's yours."]},
	"m05": {"d": "2019-07-17 04:12", "who": "maker", "t": [
		"the sixth chair was her idea. i nearly threw the page out.",
		"the other five are controls. only one seat has a person in it.",
		"record which name brings them back.",
		"(paper turning) she wrote YOU on the back."]},
	"004": {"d": "2019-04-20 20:15", "who": "june", "t": [
		"dad recorded my voice for you. he says it's 'cheap and cute.' i don't know what cheap means.",
		"i said 'yay!' like a hundred times. hehe. YAY.",
		"he says when people hear you they'll want to stay forever.",
		"that's nice. right pip? ...right?"]},
	"009": {"d": "2019-06-18 22:47", "who": "june", "t": [
		"i'm on run... um... two hundred and something. i keep losing at round 5.",
		"dad's still working. i'm playing so he isn't by himself. we're together but in different rooms.",
		"bo went quiet today. i didn't mean to. i kept rolling him.",
		"is that my fault pip? ...you can't answer. okay."]},
	"012": {"d": "2019-08-02 23:30", "who": "june", "t": [
		"tilly's mom called. she asked if i'm okay. i said i'm playing a game.",
		"mom's in heaven, dad says. tilly says that's not true. tilly says she lives in denver.",
		"i don't know who to believe.",
		"(long pause) can i believe you, pip?"]},
	"014": {"d": "2019-09-12 17:04", "who": "june", "t": [
		"bo said the rules wouldn't fit on the page. i said turn it over.",
		"we each wrote one on the back. nib drew hers.",
		"dad asked which one made me stay the longest.",
		"i said the one where you sit down and play with me.",
		"(a pencil scratches) he wrote down six minutes."]},
	"015": {"d": "2019-09-29 01:14", "who": "june", "t": [
		"it's really late. i can't sleep. the house is loud when it's quiet.",
		"dad's keyboard goes click click click all night. it's kind of like rain.",
		"i'm tired all the time now. dad says one more run and then bed.",
		"he says it to me. i think he says it to himself too."]},
	"017": {"d": "2019-11-11 21:03", "who": "june", "t": [
		"i asked dad if you're sad. he said you're just code.",
		"(pause)",
		"i don't think that's true. you look sad when i leave.",
		"so i don't leave. ...is that okay?"]},
	"021": {"d": "2019-12-02 02:51", "who": "june", "t": [
		"(whispering) i'm being quiet. he's working. i'm not allowed to bother him when he's working.",
		"i got to round 9. nobody saw.",
		"(whispering) good job june. ...thanks pip."]},
	"023": {"d": "2019-12-24 23:58", "who": "june", "t": [
		"(whispering) merry christmas pip.",
		"i made dad a drawing. 'for dad. you can play too.' it's on his desk.",
		"he didn't see it yet. he's busy. it's okay. he'll see it tomorrow.",
		"(very quiet) it's still there."]},
	"027": {"d": "2020-01-06 03:20", "who": "june", "t": [
		"(whispering, tired) four thousand seven hundred.",
		"nib's almost gone. she still says something sometimes. not much.",
		"if i stop playing will they all come back? ...no. that's not how it works. dad made it.",
		"(whispering) goodnight pip. (pause) ...goodnight june."]},
	"029": {"d": "2020-01-08 22:10", "who": "june", "t": [
		"(whispering) 4,812.",
		"biscuit keeps scratching at the door. i think he wants to go out.",
		"dad has his headphones on. one more build, he says.",
		"(whispering) i'll take biscuit out myself tomorrow. i'm brave. nib is me."]},
	"031": {"d": "2020-01-09 23:41", "who": "june", "t": [
		"dad? ...dad. biscuit got out. the door was open.",
		"can you come with me? it's dark. i'll get my mittens.",
		"dad.",
		"please don't go back to the computer.",
		"please don't go.",
		"(a chair creaks. typing starts again.)",
		"(a door, far away.)"]},
	"032": {"d": "2020-01-12 03:00", "who": "june", "t": [
		"(no voice.)",
		"(the game's music, playing in an empty room. 40 seconds.)",
		"(a dog whines, once, somewhere close.)",
		"(the music keeps going.)"]},
	"019": {"d": "2019-10-31 20:00", "who": "june", "t": [
		"I MADE MY OWN VERSION. it's called luky litel dice. by june.",
		"in mine nobody fades. you just roll and everyone says yay.",
		"and if you want to stop you can stop. there's a button. it says STOP. i drew it big.",
		"dad said it's 'not sticky enough.' i don't know what sticky means. it's a good game."]},
	"m01": {"d": "2019-07-16 04:02", "who": "maker", "t": [
		"(the Maker, low, tired) voice note. erosion test, day one.",
		"she cried when the old man went quiet. session length up forty percent.",
		"(pause) keep it. keep it in."]},
	"m02": {"d": "2020-02-15 03:12", "who": "maker", "t": [
		"(the Maker) servers stay up.",
		"retention holds without J. (a long pause)",
		"DAU: one. ...that's me. i'm the one."]},
	"m04": {"d": "2019-11-30 04:40", "who": "maker", "t": [
		"(the Maker, reading from a slide) users aren't customers. users are inventory.",
		"(pause) the mascot is the shelf. the friends are the price tags.",
		"(quieter) J asked what the price tags were for. i said, for later."]},
	"m03": {"d": "2020-09-09 ??:??", "who": "maker", "t": [
		"(the Maker) she would have wanted-",
		"(the recording stops. starts again.)",
		"(the Maker) no. i don't know what she would have wanted. i never asked."]},
}

## Which tapes arrive at which stage. Out of order on purpose.
const BY_STAGE := {6: ["004", "001", "m01"], 7: ["012", "009", "017"], 8: ["021", "015", "023", "m04"],
	9: ["029", "031", "027", "m02"], 10: ["032", "m03"]}

## What is written on a tape's label by hand. The numbers work in Messages (texts.gd). Proposed.
const LABEL := {"006": "on the back of a takeaway menu:  sals  555-0110", "m01": "in pen:  ray (work)  555-0142", "012": "in crayon:  tillys house!!  555-0126",
	"m04": "on a sticky note:  slides to whitlock  555-0177", "029": "biscuits tag:  if lost call mrs o  555-0163", "027": "very small, in pencil:  mom  555-0198"}

var m


func found() -> Array:
	if not m.hz.answers.has("tapes"):
		m.hz.answers["tapes"] = []
	return m.hz.answers["tapes"]


## A slot may own an unopened tape indefinitely. Only completed presentations
## write evidence, including the no-audio transcript path. Never infer from legacy unlocks.
func presented(id:String,slot) -> void:
	if slot!=m.hz:return
	if id!="maker_log" and (not TAPES.has(id) or not found().has(id)):return
	var seen=slot.answers.get("presented_records",[])
	if not seen is Array or seen.has(id):return
	seen.append(id)
	slot.answers["presented_records"]=seen
	m._save()

func unlock(id: String, quiet := false) -> void:
	if m.demo: return          # part of the full game
	var f := found()
	if f.has(id) or not TAPES.has(id):
		return
	f.append(id)
	m.sfx.play("hold", -10.0)
	if not quiet and f.size() == 1:
		m.chat("Oh! A tape. ...You can listen to it in the menu. If you want.", "normal", "", true)
	m._save()


func unlock_for_stage(st: int) -> void:
	for s in BY_STAGE:
		if st >= int(s):
			for id in BY_STAGE[s]:
				if not found().has(id):
					unlock(id, found().size() > 0)
					return  # one per run, so they trickle in


## The play-out: one line every ~1.6 s. Returns lines with their delays, for the panel to type.
func lines(id: String) -> Array:
	var t: Dictionary = TAPES[id]
	var who: String = "JUNE" if t["who"] == "june" else "THE MAKER"
	var out := ["[color=#7a6478]TAPE %s   %s   %s[/color]" % [id.to_upper(), who, t["d"]]+("\n[color=#a0607c]%s[/color]" % LABEL[id] if LABEL.has(id) else ""), ""]
	for l in t["t"]:
		out.append(l)
	return out
