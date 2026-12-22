extends RefCounted

# Stable IDs survive reordering. Story answers are never ranking inputs.
const INTRO := [
	["lantern","I packed a little lantern. Where should we wander?", "Dim corners","Open spaces","dark","space"],
	["trail","Bo found two paths. Which one sounds fun?", "By the water","Through the trees","water","nature"],
	["box","I found a box of puzzles. Pick a kind?", "Things that copy me","Nature patterns","imitation","organic"],
	["listen","I like guessing what comes next. How about you?", "Follow sounds","Play with time","sound","time"],
	["story","One last thing. What kind of mystery do you like?", "Strange places","Who people are","rooms","identity"]
]

const TOPICS := {
	"dark":"Darkness and uncertainty","space":"Space and scale","water":"Water and depth",
	"imitation":"Artificial life and imitation","organic":"Patterns and creatures",
	"time":"Time and infinity","sound":"Sensory uncertainty","rooms":"Confinement and places",
	"nature":"Nature and weather","identity":"Identity and existence",
	"surprise":"Sudden scares","motion":"Camera motion","loss":"Grief and separation",
	"pursuit":"Being pursued","depth":"Heights and deep drops","flicker":"Flickering light"
}

const CHECKS := {
	"dark":"Bo says we can leave a lamp on. How about dark places?",
	"space":"I drew the world too big again. How about changes of scale?",
	"water":"I can hear the shore in this shell. How about water and depth?",
	"imitation":"My reflection keeps practicing. How about things that imitate people?",
	"organic":"Somebody drew tiny patterns everywhere. How about clusters and creatures?",
	"time":"My clock forgot a number. How about stories that play with time?",
	"sound":"Biscuit hears everything first. How about puzzles with strange sounds?",
	"rooms":"Some doors fit in my pocket. How about tight or confusing spaces?",
	"nature":"Tilly can smell a storm coming. How about wild weather and nature?",
	"identity":"We all have a second name in my notebook. How about identity stories?",
	"surprise":"I can put the party poppers away. How about sudden scares?",
	"motion":"I’ll hold the camera. How much moving around should it do?",
	"loss":"Some of my stories are about missing people. Are those okay?",
	"pursuit":"Biscuit loves tag. How about stories where something follows you?",
	"depth":"How do you feel about heights and deep drops?",
	"flicker":"I have a light that blinks. How about flickering light?"
}
const CHATS := [
	["seat","I saved an extra chair. Who’s it for?","A friend","Someone new","I’ll leave a pencil there, too."],
	["song","I know half a tune. How should it end?","Very softly","With a hum","Somebody used to hum the other half."],
	["coin","Tilly put a coin under my cup. What should I do?","Give it back","Buy a ribbon","I’ll write that down on the wrapper."],
	["photo","Bo blinked in the photo. Keep it?","Keep it","Take another","He always blinks on three."],
	["name_tag","My name tag fell off. What should I draw?","A star","A little circle","It’s always a circle first."],
	["coat","Biscuit brought me a mitten. Where does it go?","On the hook","By the door","He keeps looking at the other hook."],
	["pencil","My pencil’s nearly gone. One last picture?","The five of us","An empty chair","I’ll use both sides of the paper."],
	["goodnight","What should I say when the lights go out?","Good night","See you soon","I’ll practice saying it just once."]
]
const WINDOWS := ["round","shop","run","chapter","quiet","chat"]

static func intro(count := 5, study := false) -> Array:
	var list := []
	for row in INTRO.slice(0,3 if count==3 else 5):
		list.append({"id":"intro_"+row[0],"line":row[1],"labels":[row[2],row[3],"Either"],"keys":[row[4],row[5],"neutral"],"kind":"interest"})
	if study and count==8:
		list.append_array(later().slice(0,3))
	return list

static func later() -> Array:
	var list := []
	var i := 0
	for tag in CHECKS:
		list.append({"id":"limit_"+tag,"line":CHECKS[tag],"window":WINDOWS[i%6],"kind":"limit","tag":tag,
			"labels":["Keep as is","Make gentler","Leave out"],"keys":["keep","gentle","avoid"]})
		if i%2==1:
			var chat: Array = CHATS[int(i/2)]
			list.append({"id":"chat_"+chat[0],"window":WINDOWS[(i+2)%6],"kind":"chat","line":chat[1],
				"labels":[chat[2],chat[3]],"keys":["a","b"],"reply":chat[4]})
		i += 1
	return list
