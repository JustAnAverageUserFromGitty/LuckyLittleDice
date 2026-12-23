extends RefCounted
## Luck, order and copies: charms that roll for it, charms that do what another one does, and charms that care where they lie.
## The user, 2026-12-23: a reroll that costs more every time, more and better items, luck-based ones, some that work on each other.
## The rules of each are in rules.gd (calc), in one place with all the others. What grows during a run is main.grown.
##   chance   "1 in N" is written on the card and is the truth. A preview never knows it: it shows the sum without luck, and "+?"
##   order    the top charm is number 1. "Below it" is the next one down. The arrows beside a picked charm move it
const CARDS:=[
	{"id":"clover","n":"Lucky Clover","d":"Every \"1 in\" chance is twice as likely.","c":6},
	{"id":"flip","n":"Coin Flip","d":"1 in 2: x2 mult.","c":7},
	{"id":"eight","n":"Eight Ball","d":"1 in 8: x8 mult.","c":7},
	{"id":"scratch","n":"Scratch Card","d":"1 in 6 every hand: 6 coins.","c":4},
	{"id":"wish","n":"Wishbone","d":"Each scored 6, 1 in 3: x1.5 mult.","c":6},
	{"id":"raffle","n":"Raffle Ticket","d":"New number each round. Scored: +3 mult each.","c":5},
	{"id":"sock","n":"Unlucky Sock","d":"Grows +1 mult when a chance misses.","c":5},
	{"id":"doover","n":"Do-Over","d":"1 in 3: a roll is free. Up to 3 a hand.","c":6},
	{"id":"tracing","n":"Tracing Paper","d":"Does what the charm below it does.","c":10},
	{"id":"leader","n":"Follow Leader","d":"Does what the top charm does.","c":10},
	{"id":"domino","n":"Dominoes","d":"x0.1 more mult per charm below it.","c":5},
	{"id":"hungry","n":"Hungry Box","d":"Each round eats the charm below. +2 mult per coin.","c":6},
	{"id":"window","n":"Window Shopper","d":"Grows +1 mult per shop reroll.","c":5},
	{"id":"sample","n":"Free Sample","d":"First reroll in every shop is free.","c":4},
	{"id":"fuzzy","n":"Fuzzy Dice","d":"x1.5 mult per Lead Six, Thumbtack, Triplet.","c":6},
	{"id":"crown","n":"Paper Crown","d":"x1.2 mult per charm that costs 4 or less.","c":6},
]
const STAMPS:={
	"lucky":{"n":"Lucky Sticker","d":"A 5. 1 in 4: +12 mult. 1 in 4: 4 coins.","v":5,"c":4,"l":""},
	"crystal":{"n":"Crystal Sticker","d":"A 4 for x3 mult. 1 in 4: it cracks.","v":4,"c":5,"l":""}}
const COLORS:={"lucky":Color("a9e07c"),"crystal":Color("cfeef7")}
const FOOD:={
	"fortune":{"n":"Fortune Cookie","d":"1 in 2: 8 coins. Or nothing.","c":3},
	"dandelion":{"n":"Dandelion","d":"All chances twice as likely next round.","c":3},
	"grab":{"n":"Grab Bag","d":"A surprise charm. Any charm at all.","c":4}}
const LUCK:=["clover","flip","eight","scratch","wish","sock","doover","raffle"]
const ORDER:=["tracing","leader","domino","hungry"]
const COPIES:=["tracing","leader"]
const GROWS:=["sock","hungry","window"]
const WEIGHTS:=["weight6","weight1","weight3"]

## What every charm in the row really does. A copy of a copy looks further along; one that finds nothing does nothing.
static func effective(charms:Array)->Array:
	var out:=charms.duplicate()
	for i in charms.size():
		var at:=i
		var seen_:=[]
		while at>=0 and at<charms.size() and charms[at] in COPIES and not at in seen_:
			seen_.append(at)
			at=at+1 if charms[at]=="tracing" else 0
		if charms[i] in COPIES:out[i]=charms[at] if at>=0 and at<charms.size() and not charms[at] in COPIES else ""
	return out

## 1 it happened, 0 it did not, -1 nobody has rolled for it yet (a preview).
static func roll(luck,one_in:float,better:float)->int:
	if luck==null:return -1
	return int(luck.randf()<better/one_in)

static func better(eff:Array,wishing:bool)->float:return pow(2.,eff.count("clover")+int(wishing))

## How much more often every weighted number comes, on a plain die: 5 points for each weight, also for a copied one.
static func weights(charms:Array)->Dictionary:
	var count:={}
	for id in effective(charms):
		if id in WEIGHTS:count[id.trim_prefix("weight").to_int()]=count.get(id.trim_prefix("weight").to_int(),0)+1
	if count.is_empty():return {}
	var all_:=0.
	for v in count:all_+=.05*count[v]
	all_/=1.-count.size()/6.
	var out:={}
	for v in count:out[v]=.05*count[v]+all_/6.
	return out

## What else this shop could show: something that goes with what he already has. Never both cards, and never one he owns.
static func deal(offers:Array,charms:Array,round_n:int,dice:=Callable())->Array:
	var r:float=dice.call() if dice.is_valid() else randf()
	var from:=[]
	var lucky_:=charms.any(func(id):return id in LUCK)
	if charms.size()>=2 and round_n>=3 and r<.26:from=ORDER
	elif lucky_ and r<.52:from=LUCK
	elif r>.78:from=LUCK+ORDER+["window","sample","fuzzy","crown"]
	if from.is_empty() or offers.size()<2:return offers
	var may:=CARDS.filter(func(c):return c.id in from and not c.id in charms and not offers.any(func(o):return o.id==c.id))
	if not may.is_empty():offers[1]=may.pick_random()
	return offers
