extends RefCounted
## Charms that set Pip off. Ordinary things with an ordinary rule (rules.gd), which Pip would rather not have on the table.
## Every line is Proposed (2026-12-22). None of them says why: no story fact may stand here without the user's yes.
## id: [when it is bought, picked up once, picked up again, sold]
const LINES := {
	"glass": ["Ooh! ...Could you keep it face down?", "Is it looking at me?", "There were two of me. ...There's one. Hehe.", "Good. It kept blinking when I didn't."],
	"stub": ["Careful. Don't blow on it!", "It's still going. Good.", "It hasn't got any shorter. ...Have you been counting?", "You left it lit. ...Where did it go?"],
	"frame": ["Who goes in there?", "It's empty. ...It was empty before too, right?", "Stop holding it up to me.", "There was room for one more."],
	"button": ["Hey, I was looking for that!", "It isn't mine. I don't have a shirt. ...Hehe.", "It's warm. Did you have it in your hand?", "Somebody is going to be cold."],
	"tracing": ["Ooh! It does whatever's under it! I can do that too.", "Hold it up to the light. See? Same.", "If you trace something enough times, you don't need the first one. ...Hehe.", "Good. There's one of everybody again."],
	"hungry": ["It has teeth! Don't put anything you like under it.", "It isn't hungry right now. I asked.", "Closed is closed. Don't put your finger in.", "...It's lighter than it should be."],
	"tag": ["It's blank! That's okay. They all start out blank.", "Don't write on it.", "I said don't write on it. ...Sorry. That was loud.", "They'll just put it on somebody else."],
}
