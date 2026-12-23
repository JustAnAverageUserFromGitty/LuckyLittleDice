extends RefCounted
const KidDraw := preload("res://scripts/kid_draw.gd")
## The heavy lore: the Maker's dev log and June's own things. The game writes these as plain
## text files in its OWN folder (user://), and only ever reads back its own files.

const LOG := """LUCKY LITTLE DICE - dev log
---------------------------
2019-03-02  prototype. J drew a pink circle. calling it Pip.
2019-03-09  5 dice friends from J's drawings. (Bo = her grandpa. she asked.)
2019-04-21  Pip voice = J's voice memos, pitched up. cheap + cute.
2019-06-02  J playtesting nightly. avg session 2h 40m. strong.
2019-07-15  EROSION: friends fade if leaned on. loss aversion test.
2019-07-16  J cried when Bo went quiet. kept it. session length +40%.
2019-09-30  Return costs a little too much. guilt is the retention loop.
2019-11-11  J asked if Pip is sad. told her it's just code.
2019-12-24  worked through. J played alone. numbers great.
2020-01-08  J: 4,812 runs. Nib gone. she looks tired. one more build.
2020-01-09
2020-02-14  leave it running. the mascot keeps the room lit.
2020-02-15  servers stay up. retention holds without J.
2020-03-20  the driver: D.H. blood alcohol 0.16. pleaded guilty.
2020-04-02  DAU 1. it's me. i'm the 1.
2020-06-02  sentenced. 14 months. he never looked at me once.
2020-08-15  out early. good behaviour. he plays games online. every night. like she did.
2020-09-09  she would have wa  [the rest is scratched out, hard enough to tear the paper]
2020-10-31  new build. Pip asks for a name. Pip reads the computer's name.
            if it's him: never let him stop.
2020-12-01  the guilt loop works on anyone. i proved it. on her.
2021-??-??  (no message)
"""

const DIARY := """JUNE'S DIARY   (private!! that means you DAD)

mar 2
dad made pip MOVE on his computer!!! pip bounces when you roll.
i drew pip 100 times so the computer knows what pip looks like.
pip is the friend who never leaves.

mar 9
i gave pip five friends so pip is never alone.
bo is grandpa. tilly is maya before she moved. mags is mom.
biscuit is biscuit. nib is me but brave.
dad said thats nice and wrote it down.

apr 21
dad recorded me saying hi and made it pip's voice. high and squeaky. so funny.
mom's side of the closet is empty now. dad says it's just us. i said and pip.

jun 2
i played every night this week. dad says i'm his best tester.
he sits behind me with the other laptop. the one with the numbers.

jul 16
bo stopped talking today. i didn't do anything wrong, i just liked rolling ones.
i cried and dad typed something. he said it's a feature.
he said grown ups would love it.

sep 30
the button to bring bo back costs so much. i saved up for 3 days of runs.
bo came back but he was quieter.

nov 11
i asked dad if pip is sad when i stop playing. he said it's just code.
so i don't stop. just in case.

dec 24
dad worked on christmas. i played with pip instead.
pip said merry christmas in my voice. it's weird hearing me be happy.

jan 8
nib is gone. nib was the brave one.
i'm tired all the time now. dad says one more run and then bed.
he says that every time.

jan 9
pip, if i stop playing, will you be okay?
me and biscuit are going to moms. its not that far. its just past the big road.
nib was brave so i can be brave.
dad has his headphones on. he wont even notice.
"""

const MEMO := """VOICE MEMO 014   (transcript)   0:09

DAD:  okay. say it like you're Pip.
JUNE: hi! i'm pip! ...dad this is silly.
DAD:  one more. happier.
JUNE: HI! I'M PIP! let's roll!
DAD:  perfect. that's the one.
JUNE: can pip say goodnight to me too?
DAD:  ...sure, kiddo. later.

[recording ends]
"""

const LETTER := """pip

dad says you're just code. i don't believe him.
if i don't come back it's not because of you.
you didn't do anything wrong. you were the best friend.

keep the lights on for the next person ok?
but don't make them stay if they're tired.

love june
4,812
"""

const REPLY_HEAD := """(write to june below this line. save the file. pip will read it to her drawing.)
---
"""


static func folder() -> String:
	return "user://june"


static func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(text)
		f.close()


## The Maker's log, on its own, next to the game's saves.
static func write_log() -> String:
	_write("user://maker_log.txt", LOG)
	return ProjectSettings.globalize_path("user://maker_log.txt")


static func log_exists() -> bool:
	return FileAccess.file_exists("user://maker_log.txt")


## June's folder: her diary, a voice memo, her drawing of Pip, her last letter, and a reply file.
static func write_folder() -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder()))
	_write(folder() + "/diary.txt", DIARY)
	_write(folder() + "/voice_memo_014.txt", MEMO)
	_write(folder() + "/for_pip.txt", LETTER)
	if not FileAccess.file_exists(folder() + "/reply_to_june.txt"):
		_write(folder() + "/reply_to_june.txt", REPLY_HEAD)
	drawing().save_png(folder() + "/drawing.png")
	return ProjectSettings.globalize_path(folder())


## What the player wrote to June ("" = nothing yet).
static func reply() -> String:
	var p := folder() + "/reply_to_june.txt"
	if not FileAccess.file_exists(p):
		return ""
	var t := FileAccess.get_file_as_string(p)
	var i := t.find("---")
	t = t.substr(i + 3) if i >= 0 else t
	for line in t.split("\n"):
		if line.strip_edges() != "":
			return line.strip_edges().left(60)
	return ""


## A child's crayon drawing: Pip in the middle, the five friends around, a wobbly sun.
## June's crayon drawing of Pip and the Five (see kid_draw.gd). unfinished = with the figure she never finished.
static func drawing(unfinished := false) -> Image:
	return KidDraw.new(4812).pip_and_friends(unfinished)


## Her Christmas present to her dad. He opened it a year late.
static func dad_drawing() -> Image:
	return KidDraw.new(1224).for_dad()


static func _dot(im: Image, p: Vector2, c: Color, rng: RandomNumberGenerator) -> void:
	for k in 3:
		var x := int(p.x + rng.randi_range(-1, 1))
		var y := int(p.y + rng.randi_range(-1, 1))
		if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
			im.set_pixel(x, y, c)


static func _crayon_circle(im: Image, ctr: Vector2, r: float, c: Color, rng: RandomNumberGenerator, fill: bool) -> void:
	if fill:  # scribbled in, the way a kid colours
		for k in int(r * r * 1.4):
			var a := rng.randf() * TAU
			var d := sqrt(rng.randf()) * r * 0.95
			if rng.randf() < 0.8:
				_dot(im, ctr + Vector2(cos(a), sin(a)) * d, c, rng)
	for k in int(r * 14):
		var a := k / (r * 14.0) * TAU * 1.08
		_dot(im, ctr + Vector2(cos(a), sin(a)) * (r + rng.randf_range(-1.5, 1.5)), c.darkened(0.35), rng)
