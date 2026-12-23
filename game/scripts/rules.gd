extends RefCounted
const Pantry=preload("res://scripts/core/pantry.gd")
const Lucky=preload("res://scripts/core/lucky.gd")
## The dice rules: hand types, scoring, charms and sticker faces.
## No graphics here, just the maths.

const HANDS := {
	"five": ["Five of a kind", 100, 8],
	"four": ["Four of a kind", 60, 5],
	"large": ["Large straight", 50, 4],
	"full": ["Full house", 40, 4],
	"small": ["Small straight", 30, 3],
	"three": ["Three of a kind", 30, 3],
	"two": ["Two pair", 20, 2],
	"pair": ["Pair", 10, 2],
	"high": ["High die", 5, 1],
}
const BIG := ["three", "small", "full", "large", "four", "five"]

const CHARMS := [
	{"id":"rent","n":"Overtime","d":"+1 mult per round won.","c":8},
	{"id":"film","n":"Film Reel","d":"+8 points per round won.","c":6},
	{"id":"echo","n":"Loop Tape","d":"x1.15 per win, up to x4.","c":10},
	{"id": "weight6", "n": "Lead Six", "d": "Six odds +5% per die.", "c": 10},
	{"id": "weight1", "n": "Thumbtack", "d": "One odds +5% per die.", "c": 6},
	{"id": "weight3", "n": "Triplet", "d": "Three odds +5% per die.", "c": 7},
	{"id": "sixes", "n": "Sixes Twice", "d": "Scored 6s count double.", "c": 5},
	{"id": "odd", "n": "Odd Party", "d": "All odd? +2 mult.", "c": 4},
	{"id": "patience", "n": "Patience", "d": "+3 mult per unused roll.", "c": 6},
	{"id": "pairs", "n": "Best Friends", "d": "Pairs score +15 points.", "c": 4},
	{"id": "streak", "n": "Lucky Streak", "d": "Straights get x2 mult.", "c": 7},
	{"id": "tiny", "n": "Tiny Gang", "d": "Sum 12 or less: +4 mult.", "c": 5},
	{"id": "collector", "n": "Collector", "d": "+5 points per charm owned.", "c": 5},
	{"id": "momentum", "n": "Momentum", "d": "Grows +1 mult per big combo.", "c": 6},
	{"id": "hug", "n": "Group Hug", "d": "All 5 dice score? x1.5 mult.", "c": 6},
	{"id": "dreams", "n": "Big Dreams", "d": "Four or Five of a kind: x2 mult.", "c": 6},
	{"id": "grow", "n": "Growing Up", "d": "x0.1 more mult per round won.", "c": 8},
	{"id": "evens", "n": "Even Steven", "d": "All even? +2 mult.", "c": 4},
	{"id": "cozy", "n": "Cozy Home", "d": "Full house: x2 mult.", "c": 6},
	{"id": "steps", "n": "Little Steps", "d": "Scored 1s and 2s: +8 points each.", "c": 4},
	{"id": "piggy", "n": "Piggy Bank", "d": "+1 coin every hand you score.", "c": 5},
	{"id": "allin", "n": "All In", "d": "No rolls left? +4 mult.", "c": 5},
	{"id": "third", "n": "Third Wheel", "d": "Three of a kind: +2 mult, +20 points.", "c": 4},
	{"id": "jackpot", "n": "Jackpot", "d": "Five of a kind: x3 mult.", "c": 7},
	{"id": "middle", "n": "Middle Child", "d": "Middle die scores? +10 points, +2 mult.", "c": 5},
	{"id": "bookends", "n": "Bookends", "d": "First and last dice match? +4 mult.", "c": 5},
	{"id": "ladder", "n": "Staircase", "d": "Dice never drop, left to right? x2 mult.", "c": 6},
	{"id": "lonely", "n": "Lonely One", "d": "High die: +25 points, +5 mult.", "c": 4},
	{"id": "heavy", "n": "Full Pockets", "d": "Sum 23 or more: +4 mult.", "c": 5},
	{"id": "lastlight", "n": "Last Light", "d": "Last hand of the round: x2 mult.", "c": 6},
	{"id": "thirteen", "n": "Thirteen", "d": "Dice add up to 13: x3 mult.", "c": 5},
	{"id": "parrot", "n": "Say It Again", "d": "Same combo as last hand: +3 mult.", "c": 5},
	{"id": "nightlight", "n": "Night Light", "d": "Less Glow, more mult. Up to +6.", "c": 6},
	{"id": "glass", "n": "Hand Mirror", "d": "Dice read the same backwards? x3 mult.", "c": 6},
	{"id": "stub", "n": "Candle Stub", "d": "First hand of the round: x2 mult.", "c": 6},
	{"id": "frame", "n": "Empty Frame", "d": "+1 mult per empty charm slot.", "c": 5},
	{"id": "button", "n": "Loose Button", "d": "Exactly four dice score? +40 points.", "c": 4},
	{"id": "tag", "n": "Name Tag", "d": "A die that shows its own place: +2 mult.", "c": 5},
	{"id": "still", "n": "Still Here", "d": "Does nothing. Keep it close.", "c": 1},
]

const FACES := {
	"plus": {"n": "+10 Sticker", "d": "A 4 that adds +10 points.", "v": 4, "c": 3, "l": "+10"},
	"gold": {"n": "Gold Sticker", "d": "A 6 that pays 3 coins.", "v": 6, "c": 4, "l": ""},
	"x2": {"n": "Double Sticker", "d": "A 3 that doubles mult.", "v": 3, "c": 5, "l": "x2"},
	"wild": {"n": "Wild Sticker", "d": "Counts as any number.", "v": 0, "c": 6, "l": "W"},
	"mult": {"n": "Mult Sticker", "d": "A 5 that adds +3 mult.", "v": 5, "c": 5, "l": ""},
	"pal": {"n": "Pal Sticker", "d": "A 2: +1 mult per charm you own.", "v": 2, "c": 4, "l": ""},
	"moon": {"n": "Moon Sticker", "d": "A 1: +2 mult per hand already played.", "v": 1, "c": 4, "l": ""},
	"heart": {"n": "Heart Sticker", "d": "A 2 that gives back 8 Glow.", "v": 2, "c": 4, "l": ""},
	"shy": {"n": "Shy Sticker", "d": "A 3: +25 points if no other sticker shows.", "v": 3, "c": 4, "l": ""},
}
## Sticker colors (the die turns this color when a sticker side is up).
const TINT := {"plus": Color("8fe3a8"), "x2": Color("ff9cc0"), "wild": Color("c9b6ff"), "gold": Color("ffd36e"),
	"mult": Color("ffb07a"), "pal": Color("9fe0e8"),
	"moon": Color("b9c4f0"), "heart": Color("f79aa8"), "shy": Color("e3d3f5")}

## Treats: one-use items. They work on the NEXT round.
const ITEMS := {
	"snack": {"n": "Snack", "d": "+1 hand next round.", "c": 3},
	"juice": {"n": "Juice Box", "d": "+1 roll on every hand next round.", "c": 4},
	"book": {"n": "Practice Book", "d": "Your most-played combo levels up twice.", "c": 3},
	"penny": {"n": "Lucky Penny", "d": "Next round's goal is 15% smaller.", "c": 4},
	"tea": {"n": "Warm Tea", "d": "Pip gets 40 Glow back.", "c": 3},
	"marble": {"n": "Marble", "d": "Your first hand next round scores x1.5.", "c": 4},
	"sugar": {"n": "Sugar Cube", "d": "Pip's next dare pays double.", "c": 2},
}

const PIPS := {1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8], 6: [0, 2, 3, 5, 6, 8]}


## Goals start gentle and grow slowly in your first runs. That help fades away over runs 1-15,
## then it is the full climb. (The Maker's notes: "keep the mascot cheerful early".)
static func help(runs: int) -> float:
	return clampf(1.0 - (runs - 1) / 14.0, 0.0, 1.0)


static func target(round_n: int, runs := 999) -> int:
	var h := help(runs)
	var base := lerpf(120.0, 100.0, h)
	var growth := lerpf(1.5, 1.36, h)
	# After round five, leave room for a scaling charm to keep up.
	var steep := pow(lerpf(1.105, 1.07, h), maxi(0, round_n - 5))
	return int(round(base * pow(growth, round_n - 1) * steep / 10.0)) * 10


static func _by_count(cnt: Dictionary, c: int) -> Array:
	var out := []
	for k in cnt.keys():
		if cnt[k] == c:
			out.append(k)
	return out


static func _idx_of(v: Array, vals: Array) -> Array:
	var out := []
	for i in v.size():
		if vals.has(v[i]):
			out.append(i)
	return out


static func _run(u: Array, length: int) -> int:
	for s in range(1, 8 - length):
		var ok := true
		for k in length:
			if not u.has(s + k):
				ok = false
		if ok:
			return s
	return 0


## Finds the best hand type in five values and which dice score.
static func detect(v: Array) -> Dictionary:
	var cnt := {}
	for x in v:
		cnt[x] = cnt.get(x, 0) + 1
	var u: Array = cnt.keys()
	if _by_count(cnt, 5).size() > 0:
		return {"t": "five", "idx": [0, 1, 2, 3, 4]}
	if _by_count(cnt, 4).size() > 0:
		return {"t": "four", "idx": _idx_of(v, _by_count(cnt, 4))}
	if _run(u, 5) > 0:
		return {"t": "large", "idx": [0, 1, 2, 3, 4]}
	if _by_count(cnt, 3).size() > 0 and _by_count(cnt, 2).size() > 0:
		return {"t": "full", "idx": [0, 1, 2, 3, 4]}
	var ss := _run(u, 4)
	if ss > 0:
		var idx := []
		for k in 4:
			idx.append(v.find(ss + k))
		return {"t": "small", "idx": idx}
	if _by_count(cnt, 3).size() > 0:
		return {"t": "three", "idx": _idx_of(v, _by_count(cnt, 3))}
	if _by_count(cnt, 2).size() == 2:
		return {"t": "two", "idx": _idx_of(v, _by_count(cnt, 2))}
	if _by_count(cnt, 2).size() > 0:
		return {"t": "pair", "idx": _idx_of(v, _by_count(cnt, 2))}
	var m: int = v.max()
	return {"t": "high", "idx": [v.find(m)]}


## levels: how many times each combo was scored this run (combos grow with practice).
## cleared: rounds won this run.
static func calc(faces: Array, vals: Array, charms: Array, rolls: int, momentum: int, levels := {}, cleared := 0, context:Dictionary={}) -> Dictionary:
	if "reverse" in charms:
		for i in vals.size():
			if vals[i] in [1,2,3,4,5,6]:vals[i]=7-vals[i]
	var d := detect(vals)
	preload("res://scripts/core/builds.gd").classify(d,vals,charms)
	var food:Array=context.get("food",[])
	var effects:=[]
	var mint:bool="mint" in food and d.t=="pair"
	Pantry.shape(d,vals,charms,faces,food)
	if mint and d.t=="two":effects.append("mint")
	var t: String = d["t"]
	var idx: Array = d["idx"]
	var h: Array = HANDS[t]
	var lv: int = levels.get(t, 0)
	var previous:String=context.get("last","")
	if "switch" in charms and previous!=t:lv=maxi(lv,int(levels.get(previous,0)))
	var points: int = h[1] + 3 * lv
	var mult: int = h[2] + lv / 4
	var mx := 1.0
	var gold := 0
	var ready:Array=context.get("ready",[])
	var charged:=0
	var scored:=[]
	var sum := 0
	for x in vals:
		sum += x
	# Luck: null while he only looks (then every chance counts as missed, and "maybe" says how many there are).
	var luck=context.get("luck",null)
	var grown:Dictionary=context.get("grown",{})
	var eff:=Lucky.effective(charms)
	var better:=Lucky.better(eff,context.get("wishing",false))
	var maybe:=0
	var misses:=0
	var hits:=0
	var cracked:=[]
	for i in idx:
		scored.append(vals[i])
		if i in ready:charged+=1
		points += vals[i]
		var md: String = faces[i]["mod"]
		var sl: int = faces[i].get("lv", 1)  # stacked stickers are stronger
		match md:
			"spare":points+=5*(sl-1)
			"twin":points+=10*sl*(vals.count(vals[i])-1)
			"key":
				if i in ready:mx*=1+sl
			"corner":
				if t in ["small","large"]:mx*=1+sl
			"clock":mult+=2*rolls*sl
			"token":
				if rolls==0:gold+=2*sl
			"plus":points += 10 * sl
			"x2":mx *= 1 + sl
			"gold":gold += 3 * sl
			"mult":mult += 3 * sl
			"pal":mult += charms.size() * sl
			"moon":mult += 2 * sl * int(context.get("played", 0))
			"shy":
				if faces.filter(func(f): return f["mod"] != "").size() == 1:
					points += 25 * sl
			"lucky":
				for kind in 2:
					var got:=Lucky.roll(luck,4.,better)
					if got<0:maybe+=1
					elif got==0:misses+=1
					else:
						hits+=1
						if kind==0:mult+=12*sl
						else:gold+=4*sl
			"crystal":
				mx*=1+2*sl
				if Lucky.roll(luck,4.,better)==1:cracked.append(i)
	# The charms, from the top down, each doing its own thing. A copy does what it copies, once more.
	var fired:=[]                                 # [place in the row, what it did, 1 lucky / 0 missed / -1 no luck in it]
	for k in eff.size():
		var was:=[points,mult,mx,gold]
		var got:=-1
		match eff[k]:
			"pocket":
				var lows:=0
				for i in idx:
					if vals[i] in [1,2]:
						lows+=1
						points+=9-vals[i]
				if lows>=3:gold+=1
			"steps":
				for i in idx:
					if vals[i]<=2:points+=8
			"sixes":
				for i in idx:
					if vals[i]==6:points+=6
			"odd":
				if idx.all(func(i):return vals[i]%2==1):mult+=2
			"evens":
				if idx.all(func(i):return vals[i]%2==0):mult+=2
			"cozy":
				if t=="full":mx*=2.0
			"piggy":gold+=1
			"allin":
				if rolls==0:mult+=4
			"third":
				if t=="three":
					mult+=2
					points+=20
			"jackpot":
				if t=="five":mx*=3.0
			"patience":mult+=3*rolls
			"pairs":
				if t=="pair" or t=="two":points+=15
			"middle":
				if idx.has(2):
					points+=10
					mult+=2
			"bookends":
				if vals.size()>1 and vals[0]==vals[-1]:mult+=4
			"ladder":
				if vals.size()>1 and range(vals.size()-1).all(func(j):return vals[j]<=vals[j+1]):mx*=2.0
			"lonely":
				if t=="high":
					points+=25
					mult+=5
			"heavy":
				if sum>=23:mult+=4
			"thirteen":
				if sum==13:mx*=3.0
			"lastlight":
				if int(context.get("left",0))==1:mx*=2.0
			"glass":
				if vals.size()>2 and range(vals.size()/2).all(func(j):return vals[j]==vals[-1-j]):mx*=3.0
			"stub":
				if int(context.get("played",1))==0:mx*=2.0
			"frame":mult+=maxi(0,5-charms.size())
			"button":
				if idx.size()==4:points+=40
			"tag":
				for j in vals.size():
					if vals[j]==j+1:mult+=2
			"parrot":
				if previous==t:mult+=3
			"nightlight":mult+=int(6.0*(1.0-clampf(float(context.get("glow",1.0)),0.0,1.0)))
			"streak":
				if t=="small" or t=="large":mx*=2
			"tiny":
				if sum<=12:mult+=4
			"collector":points+=5*charms.size()
			"momentum":mult+=momentum
			"hug":
				if idx.size()==5:mx*=1.5
			"dreams":
				if t=="four" or t=="five":mx*=2.0
			"baton":
				if charged>=3:mx*=2.
			"gears":
				if 2 in scored and 4 in scored and 6 in scored:mx*=2.
			"relay":
				if t in BIG:mult+=2*int(context.get("streak",0))
			"jar":mult+=mini(4,int(context.get("coins",0))/5)
			"receipt":points+=3*int(context.get("spent",0))
			"rent":mult+=cleared
			"film":points+=8*cleared
			"echo":mx*=minf(4.0,pow(1.15,cleared))
			"grow":mx*=1.0+0.1*cleared
			# Luck, order and copies: core/lucky.gd
			"flip":
				got=Lucky.roll(luck,2.,better)
				if got==1:mx*=2.
			"eight":
				got=Lucky.roll(luck,8.,better)
				if got==1:mx*=8.
			"scratch":
				got=Lucky.roll(luck,6.,better)
				if got==1:gold+=6
			"wish":
				for i in idx:
					if vals[i]!=6:continue
					var one:=Lucky.roll(luck,3.,better)
					got=maxi(got,one)
					if one<0:maybe+=1
					elif one==0:misses+=1
					else:
						hits+=1
						mx*=1.5
			"raffle":mult+=3*scored.count(int(grown.get("raffle",0)))
			"sock":mult+=int(grown.get("sock",0))
			"hungry":mult+=int(grown.get("hungry",0))
			"window":mult+=int(grown.get("window",0))
			"domino":mx*=1.+.1*(eff.size()-1-k)
			"fuzzy":mx*=pow(1.5,charms.filter(func(id):return id in Lucky.WEIGHTS).size())
			"crown":mx*=pow(1.2,charms.filter(func(id):return price(id)<=4).size())
		if eff[k] in ["flip","eight","scratch"]:
			if got<0:maybe+=1
			elif got==0:misses+=1
			else:hits+=1
		var did:=""
		if mx>was[2]:did="x"+str(snappedf(mx/was[2],.01)).trim_suffix(".0")
		elif mult>was[1]:did="+%d mult"%(mult-was[1])
		elif points>was[0]:did="+%d"%(points-was[0])
		elif gold>was[3]:did="+%d coin%s"%[gold-was[3],"s" if gold-was[3]>1 else ""]
		elif got==0:did="miss"
		if did!="":fired.append([k,did,got])
	if context.get("marble", false):
		mx *= 1.5
	if "toast" in food:effects.append("toast")
	if "jam" in food and 1 in vals and 2 in vals:
		mx*=2.
		effects.append("jam")
	if "soda" in food and t in ["small","large"]:effects.append("soda")
	if "pie" in food and t=="full":effects.append("pie")
	if context.get("trial",false):gold=mini(gold,context.get("income_limit",6))
	return {"t": t, "lv": lv, "idx": idx, "points": points, "mult": mult, "mx": mx, "gold": gold, "total": int(points * mult * mx + .00001),"effects":effects,
		"fired":fired,"maybe":maybe,"misses":misses,"hits":hits,"cracked":cracked,"vals":vals}


static var _prices:={}
static func price(id:String)->int:
	if _prices.is_empty():
		for c in CHARMS+Lucky.CARDS+preload("res://scripts/core/builds.gd").CARDS:_prices[c.id]=int(c.c)
	return _prices.get(id,99)


## Scores the current dice, trying every number for wild stickers.
static func evaluate(faces: Array, charms: Array, rolls: int, momentum: int, levels := {}, cleared := 0, context:Dictionary={}) -> Dictionary:
	var wild := []
	for i in faces.size():
		if faces[i]["mod"] == "wild":
			wild.append(i)
	var best := {}
	# A wild sticker looks for its best number before anybody rolls for luck, or it would pick the luckiest try of six.
	var luck=context.get("luck",null)
	if luck!=null:
		context=context.duplicate()
		context.luck=null
	var n := int(pow(6, wild.size()))
	for k in n:
		var vals := []
		for f in faces:
			vals.append(int(f["v"]))
		var x := k
		for i in wild:
			vals[i] = x % 6 + 1
			x = floori(x / 6.0)
		var r := calc(faces, vals, charms, rolls, momentum, levels, cleared,context)
		if best.is_empty() or r["total"] > best["total"]:
			best = r
			best.tried=vals.duplicate() if not "reverse" in charms else vals.map(func(v):return 7-v if v in [1,2,3,4,5,6] else v)
	if luck!=null:
		context.luck=luck
		return calc(faces,best.tried,charms,rolls,momentum,levels,cleared,context)
	return best
