extends RefCounted
## The father's old phone: the people in it, what they had already written to him, and what they say now. Asked for by the user on 2026-12-22 ("a messaging app ...
## you can send messages to certain people if you have their contacts ... option one or two"). Every person, line and number here is PROPOSED. The numbers are made up (555-01xx).
## Nothing is ever sent anywhere. His name is never used, and nobody here explains the story: they only know their own small piece of it.
##
## who: id -> number, name (as he saved it), "from" (where the number is written: tapes.gd LABEL, horror.gd NOTES), old (day, "me"/"they", text), talk (steps).
## A step: [what they say, option one, their answer, option two, their answer]. What the player picked is kept as "0110" in the save, nothing else.

const ORDER := ["sal", "ray", "maya", "boss", "oye", "mom"]
const WHO := {
	"sal": {"n": "555-0110", "name": "sals", "tint": "b5563d", "speed": 1.4,
		"old": [["Fri, 27 Dec 2019", "me", "the usual"], ["", "they", "30 min boss"], ["Fri, 10 Jan 2020", "me", "the usual"], ["", "me", "leave it on the step"], ["Fri, 17 Jan 2020", "me", "the usual. step"]],
		"talk": [
			[["SAL'S PIZZA!! Reply 1 for the usual, 2 for something else"], "1", ["ok 1 large, half plain half pineapple", "same address?"], "2", ["sorry boss this number only gets the usual", "half plain half pineapple. its on the wall"]],
			[[], "Who was the pineapple for?", ["lol the kid", "sometimes she did the order. in this squeaky voice. HELLO ONE PIZZA PLEASE"], "How often did he order?", ["every friday. 4 years", "tipped good. always said buy your kid a comic", "i dont have a kid. i bought the comics"]],
			[[], "Did you ever meet him?", ["once. it was snowing so i drove it up myself", "he came out with headphones on. paid me. went back in", "forgot the pizza"], "What happened after January?", ["nothing. thats the thing", "every friday, same order, leave it on the step"]],
			[["i went up there once for the house next door"], "Was he home?", ["light was on", "there was 11 boxes on that step. nobody opened one"], "Did you see anybody?", ["somebody waved at me from upstairs", "small. i waved back"]],
			[["so you want me to send it or what"], "Take it off the wall.", ["...", "ok", "nobody ever called to cancel. i just kept it up there"], "Send it.", ["ok boss", "on the step?"]]],
		"end": "Sal's is now closed."},
	"ray": {"n": "555-0142", "name": "ray (work)", "tint": "4b7f9c", "speed": 1.15,
		"old": [["Fri, 14 Jun 2019", "they", "beach sat? bring june, my two are coming"], ["", "me", "after this build"], ["Tue, 31 Dec 2019", "they", "come out for ONE drink. its new years"], ["", "me", "after this build"], ["Sat, 11 Jan 2020", "they", "man i just heard. call me"], ["", "they", "please call me"]],
		"talk": [
			[["who is this", "this numbers been off for years"], "I found it on a tape.", ["in his handwriting?", "yeah. he labelled everything. cables. his lunch"], "It's me.", ["no its not", "he never answered that fast in his life"]],
			[[], "What was he like?", ["funny. people forget that", "he did the little pink guys voice in meetings and the whole room would go", "then he'd write down how long we laughed"], "What did you make together?", ["the dice thing. i did the shop", "he did the faces himself. you werent allowed near the faces"]],
			[[], "Did he talk about June?", ["all the time. she drew on his badge and he wore it like that for a year", "then one day he goes shes my best tester", "and i thought that was sweet"], "Why did you leave?", ["he put up a chart. one player. never missed a night", "somebody said wow where did you find them", "he said down the hall"]],
			[[], "You should have said something.", ["i did. i said take her to the beach man", "you can scroll up and see what he said"], "It wasn't your fault.", ["you dont know what i did", "i made coming back cost more every time. i got a bonus for it"]],
			[["is it still running", "the game"], "Yes.", ["then turn it off", "please. just once somebody turn it off"], "No.", ["ok", "youd say that either way"]]],
		"end": "ray (work) can no longer be reached."},
	"maya": {"n": "555-0126", "name": "mayas mom", "tint": "8a6bb0", "speed": 1.,
		"old": [["Fri, 2 Aug 2019", "they", "Hi, it's Maya's mom. June sounded very tired on the phone today. Is everything okay over there?"], ["Fri, 9 Aug 2019", "they", "Just checking you saw this!"], ["Mon, 2 Sep 2019", "they", "We'd love to have June for a week. We'd pay for the ticket."]],
		"talk": [
			[["Hello? Is this June's father?"], "No. I found your number.", ["Oh.", "For a second I thought you were finally answering."], "Yes.", ["No, it isn't.", "Who is this, please?"]],
			[[], "How did you know them?", ["My daughter Maya sat next to June. Then we moved.", "June called her Tilly. We never found out why."], "When did you last call?", ["That August. June picked up. She said he was busy.", "I asked if he was always busy. She said no, sometimes he's asleep."]],
			[[], "What was he like with her?", ["Gentle. He cut her sandwiches into dice. With raisins for the dots.", "That's the part I can't put together."], "Did you worry?", ["I told my husband a little girl shouldn't sound that tired.", "He said they all play those games."]],
			[[], "Does Maya know?", ["She knows there was a car.", "They'd both written a 4 on their hands once. She wouldn't wash hers. In the end I did it while she slept."], "You did what you could.", ["The number was on my fridge. The one you call about children.", "I was waiting until I was sure."]],
			[["If you find anything with Maya's name on it, would you keep it?"], "I will.", ["Thank you.", "It might say Tilly."], "She has a seat here.", ["I don't know what that means.", "I don't think I want to."]]],
		"end": "Maya's mom has muted this conversation."},
	"boss": {"n": "555-0177", "name": "Whitlock", "tint": "5d6675", "speed": .8,
		"old": [["Fri, 29 Nov 2019", "they", "Extraordinary numbers. Who is the tester?"], ["", "me", "in house"], ["", "they", "Wonderful. Get me ten more like that."], ["Mon, 13 Jan 2020", "they", "Take all the time you need."], ["Sat, 15 Feb 2020", "me", "servers stay up"]],
		"talk": [
			[["Who is this?"], "It's about a man who worked for you.", ["If this is a reference, I can confirm dates."], "You know whose number this is.", ["I do.", "That isn't what I asked."]],
			[[], "Was he good at his job?", ["He could look at a toy and tell you the minute a child would put it down.", "Then he would fix that minute."], "Why did you let him go?", ["I didn't. He stopped coming in.", "I went on approving his invoices for a year."]],
			[[], "What did you ask him for?", ["Something people would come back to.", "One line. I have had a long time to look at that line."], "Did you know who the tester was?", ["He wrote 'in house'. I took it to mean the building."]],
			[["We sent flowers."], "Did he write back?", ["No.", "The delivery slip came back signed. In crayon."], "What did the card say?", ["'Take all the time you need.'", "I'm told he did."]],
			[["The slip was dated the tenth."], "She died on the ninth.", ["Yes.", "I kept the slip."], "Maybe the date is wrong.", ["That is what I decided, too."]]],
		"end": "Whitlock has ended the conversation."},
	"oye": {"n": "555-0163", "name": "mrs o across the road", "tint": "5f8a5a", "speed": .7,
		"old": [["Sun, 8 Dec 2019", "they", "You have shovelled my path again. I saw you. Come for soup"], ["", "me", "after this build"], ["Thu, 9 Jan 2020", "they", "Your daughter is outside with the dog"], ["", "they", "Please look at your phone"], ["", "they", "I am at your door"]],
		"talk": [
			[["Who gave you this number"], "It's on the dog's collar.", ["Biscuit", "He came to me that night with the lead still on. He was wet and he would not come inside"], "The man across the road.", ["Nobody lives there. The bank came", "The light upstairs goes on. I tell them. They say it is the wiring"]],
			[[], "What was he like?", ["He did my path every winter before I was up. He did not want to be thanked", "His window was blue all night from the screen"], "What did you see that night?", ["A small girl with one mitten", "I thought her father is behind her. There is always somebody behind them"]],
			[[], "Did you tell him?", ["I knocked until my hand was sore", "I could see him through the glass. He had those things on his ears. He was laughing at something"], "Where is Biscuit?", ["He sat at that door until spring. Then he crossed the road and lay down in my kitchen", "If a telephone plays music he leaves the room"]],
			[[], "It wasn't your fault.", ["I did not say it was", "I said I saw her"], "Is the light on now?", ["One moment", "Yes"]],
			[["There is somebody at the window"], "Is it him?", ["No", "Too small. And very round"], "Don't wave.", ["It is not waving", "It is holding up a telephone"]]],
		"end": "mrs o across the road has turned off her phone."},
	"mom": {"n": "555-0198", "name": "do not answer", "tint": "a8596e", "speed": .35,
		"old": [["Tue, 24 Dec 2019", "they", "did she get the mittens"], ["", "me", "yes"], ["", "they", "can i talk to her"], ["", "me", "shes asleep"], ["Thu, 9 Jan 2020", "they", "tell her the porch light is on"]],
		"talk": [
			[[], "Is this June's mom?", ["..."], "I found your number on a tape.", ["..."]],
			[[], "I'm sorry.", ["..."], "She was coming to see you.", ["i know"]],
			[[], "Can I tell you what she said?", ["please"], "Are you still there?", ["yes"]],
			[[], "\"I'm brave. Nib is me.\"", ["...", "that was my nickname for her", "she told you that?"], "\"It's past the big road.\"", ["...", "she remembered the way"]]],
		"end": "The porch light is on."},
}

## Pip's own thread. It has nothing to hide, so it says so.
const PIP_OLD := [["Mon, 6 May 2019", "they", "hi its june this is pips phone now"]]
const PIP_ASKS := [["save me a seat", "Whose phone is this?"], ["What does 006 mean?", "December?"], ["Bo?", "Tilly?"], ["Mags?", "Biscuit?"], ["Nib?", "Who else is in here?"]]

static func by_number(raw: String) -> String:
	var d := ""
	for c in raw:
		if c >= "0" and c <= "9": d += c
	for id in WHO:
		if d.ends_with(WHO[id].n.replace("-", "")) and d.length() <= 11: return id
	return ""

static func pip_says(m, ask: String, look: Callable) -> Array:
	match ask:
		"save me a seat": return ["I did.", "It's the sixth one. I put a number over it."]
		"Whose phone is this?": return ["his. i kept it charged.", "you can type in any number you find. somebody always picks up.", "i don't read them. i don't."]
		"What does 006 mean?": return [look.call("006")]
		"December?": return [look.call("december")]
		"Who else is in here?":
			var n: int = m.hz.answers.get("texts", {}).size()
			return ["nobody.", "you."] if n == 0 else ["everybody he didn't answer.", "you answered %d. that's more than him." % n]
	return [look.call(ask.trim_suffix("?"))]
