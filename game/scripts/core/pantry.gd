extends RefCounted
## Session-only shop study. Deal uses the same shuffled offers in tests and gameplay.
const CARDS:=[
	{"id":"skip","n":"Hopscotch","d":"1,3,5 turn pairs into a straight.","c":5},
	{"id":"gears","n":"Gears","d":"Score 2,4,6 together to double mult.","c":5},
	{"id":"guest","n":"Plus One","d":"Two pairs also score the fifth die.","c":4},
	{"id":"baton","n":"Baton","d":"Score 3 ready friends for x2 mult.","c":6},
	{"id":"switch","n":"New Trick","d":"Change combos to borrow the last level.","c":5},
	{"id":"bridge","n":"Footbridge","d":"A 1 and 6 in a full house count as five.","c":6}]
const STAMPS:={
	"spare":{"n":"Lifeline","d":"1 scores even outside the combo.","v":1,"c":3,"l":""},
	"twin":{"n":"Twin","d":"2 adds 10 points per other 2.","v":2,"c":3,"l":""},
	"key":{"n":"Key","d":"3 on a ready friend doubles mult.","v":3,"c":4,"l":""},
	"corner":{"n":"Corner","d":"4 doubles mult on a straight.","v":4,"c":4,"l":""},
	"clock":{"n":"Clock","d":"5 adds 2 mult per unused roll.","v":5,"c":4,"l":""},
	"token":{"n":"Token","d":"6 pays 2 coins on your last roll.","v":6,"c":3,"l":""}}
const COLORS:={"spare":Color("ffe29a"),"twin":Color("81dacb"),"key":Color("dab3f2"),"corner":Color("a5caee"),"clock":Color("fbafbf"),"token":Color("e4bd84")}
const FOOD:={
	"toast":{"n":"Toast","d":"First hand scores all five dice.","c":3},
	"mint":{"n":"Mint","d":"Next pair scores as two pair.","c":3},
	"soda":{"n":"Soda","d":"First straight refunds two rolls next hand.","c":3},
	"pie":{"n":"Pie","d":"Next full house also levels up pairs by 3.","c":3},
	"jam":{"n":"Jam","d":"Next hand with 1 and 2 doubles mult.","c":3},
	"cocoa":{"n":"Cocoa","d":"Give each active friend a charge.","c":4}}
const SHORT:={
	"prism":"5 different = large straight.",
	"tandem":"Pair, middle, pair = full house.",
	"pocket":"1s and 2s score 9. Three pay 1 coin.",
	"recipe":"1 1 2 3 5 scores as five alike.",
	"relay":"Big combo chain: up to +6 mult.",
	"switch":"Combo change? Keep higher level.",
	"bridge":"11166 or 11666 = five alike.",
	"skip":"Pairs with 1 3 5 = small straight.",
	"book":"+2 levels to top combo.",
	"pie":"Full house gives +3 pair levels.",
	"soda":"Straight saves 2 rolls for later.",
	"reverse":"Flip values (1 to 6, 2 to 5...)."}
const TIPS:={
	"skip":"Keep 1, 3 and 5. Odd Party rewards the trio.",
	"gears":"Try a straight from 2 to 6 or an even hand with Plus One.",
	"guest":"The spare die can trigger its sticker and charge its friend.",
	"baton":"Save three powers until after the hand. Empty seats do not count.",
	"switch":"Build up a pair, then change hands. Only the higher level applies.",
	"bridge":"Keep both ends. Aim for 11166 or 11666.",
	"spare":"An extra scorer also charges a friend. Each extra layer adds 5 points.",
	"twin":"Each other 2 adds 10 points per layer, including unscored dice.",
	"key":"Wait for full dots before using this friend's power.",
	"corner":"Try Lucky Streak or Prism to make straights pay.",
	"clock":"Score early with Patience. Backpack carries a spare roll forward.",
	"token":"Works with All In. Both want zero rolls left.",
	"cocoa":"Charges each awake friend by one, up to their usual limit.",
	"receipt":"Reroll costs also count toward the first hand.",
	"recipe":"Keep two ones and one each of 2, 3 and 5."}

static func shape(d:Dictionary,v:Array,c:Array,faces:Array,food:Array):
	if "bridge" in c and d.t=="full" and 1 in v and 6 in v:d.t="five"
	if "skip" in c and d.t in ["pair","two","high"] and 1 in v and 3 in v and 5 in v:
		d.t="small"
		d.idx=[v.find(1),v.find(3),v.find(5)]
	if d.t=="pair" and "mint" in food:d.t="two"
	if "toast" in food or ("guest" in c and d.t=="two"):d.idx=[0,1,2,3,4]
	for i in faces.size():
		if faces[i].mod=="spare" and i not in d.idx:d.idx.append(i)

const LINKS:=[["skip","odd","streak","prism"],["steps","pocket","tiny","recipe"],["tandem","pairs","cozy","bridge"],["guest","gears","evens","hug"],["patience","carry","jar"],["allin","momentum","relay"],["sixes","weight6","dreams"],["baton","hug","prism"]]

const PARTNERS:={"skip":"odd","gears":"evens","guest":"pairs","steps":"pocket","prism":"streak","tandem":"cozy"}
const INTRO_DISCOUNT:=1

static func deal(pool:Array,owned:Array,round_n:int,refresh:int,trial:bool,pair_offer:=false)->Array:
	var avail:=[]
	for card in pool:
		if card.id not in owned:avail.append(card)
	avail.shuffle()
	if trial and round_n==1 and refresh==0:
		# Offer a target and an alternative investment, both affordable after a first win.
		for group in [["carry","jar","patience","receipt","switch"],["skip","gears","guest","steps","prism","tandem"]]:
			for card in avail:
				if card.id in group:
					avail.erase(card)
					avail.push_front(card)
					break
		if pair_offer and not avail.is_empty():
			var partner:String=PARTNERS.get(avail[0].id,"")
			for card in avail:
				if card.id==partner:
					var offer:Dictionary=card.duplicate()
					offer.c=maxi(1,card.c-INTRO_DISCOUNT)
					offer.partner=avail[0].n
					return [avail[0],offer]
	elif trial and refresh==0:
		var targets:=[]
		for group in LINKS:
			for id in owned:
				if id in group:
					targets.append_array(group)
					break
		var chosen:=[]
		for choices in [["rent","echo","film","grow"] if round_n>=3 else [],targets]:
			for card in avail:
				if card.id in choices and card not in chosen:
					chosen.append(card)
					break
		for card in chosen:avail.erase(card)
		return (chosen+avail).slice(0,2)
	else:
		var priorities:=[]
		if round_n>=4:priorities.append(["rent","echo","film"])
		if round_n%2==1:priorities.append(["weight6","weight1","weight3"])
		if trial and (round_n+refresh)%2==0:
			priorities.append(["pocket","prism","tandem","recipe","relay","jar","receipt","carry","reverse","skip","guest","gears","baton","bridge","switch"])
		for group in priorities:
			for card in avail:
				if card.id in group:
					avail.erase(card)
					avail.push_front(card)
					break
	return avail.slice(0,2)
