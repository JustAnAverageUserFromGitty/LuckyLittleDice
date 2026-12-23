extends RefCounted
## Session-only shop experiment. Preview and scoring share the same side-effect-free calculation.
const Pantry=preload("res://scripts/core/pantry.gd")
const CARDS:=[
	{"id":"pocket","n":"Small Fry","d":"Scored 1s and 2s count as 9. Three pay 1 coin.","c":5},
	{"id":"prism","n":"Prism","d":"Five different? Score all as a straight.","c":7},
	{"id":"tandem","n":"Tandem","d":"Two pairs with the fifth value between them score a full house.","c":6},
	{"id":"recipe","n":"Recipe","d":"1, 1, 2, 3, 5 in any order scores as five.","c":4},
	{"id":"relay","n":"Relay","d":"Big combos in a row bank up to +6 mult.","c":6},
	{"id":"jar","n":"Rainy Day","d":"Every 5 saved adds 1 mult, max 4.","c":5},
	{"id":"receipt","n":"Receipt","d":"Next hand: spend x3, max 36 pts.","c":5},
	{"id":"carry","n":"Backpack","d":"Save an unused roll for your next hand.","c":7},
	{"id":"reverse","n":"Inside Out","d":"Read each die upside down (1 ↔ 6).","c":4},
]+Pantry.CARDS
var food:=[]
var stock:=[]
var last:=""
var quick:=false
var receipt_limit:=12
var income_limit:=6

func begin_round():
	food=stock.duplicate()
	stock.clear()

func context(coins:int,ready:Array)->Dictionary:
	return {"coins":coins,"spent":mini(receipt_limit,spent) if enabled else spent,"streak":streak,"ready":ready,"last":last,"food":food,"trial":enabled,"income_limit":income_limit}
var enabled:=false
var prices:=[2,3,4,6,8]
var price_step:=2
var refreshes:=0
var paid:=0                 # rerolls of this shop that cost something
var free:=false             # the next one does not (Free Sample)
var spent:=0
var streak:=0
var extra:=0

func reset():
	food.clear()
	stock.clear()
	last=""
	refreshes=0
	paid=0
	free=false
	spent=0
	streak=0
	extra=0

## A new shop: the first price again.
func shop_opens(sample:bool):
	refreshes=0
	paid=0
	free=sample

## 2 coins, then 3, then 4. Every reroll costs one more than the last, until the next shop (the user, 2026-12-23).
func cost()->int:
	if free:return 0
	if not enabled:return 2+paid
	return int(prices[mini(refreshes,prices.size()-1)])+maxi(0,refreshes+1-prices.size())*price_step

func commit(kind:String,rolls:int,charms:Array,levels:Dictionary={},effects:Array=[]):
	streak=mini(3,streak+1) if "relay" in charms and kind in ["three","small","full","large","four","five"] else 0
	extra=int("carry" in charms and rolls>0)
	last=kind
	for id in effects:
		if id in food:
			food.erase(id)
			if id=="pie":levels.pair=int(levels.get("pair",0))+3
			if id=="soda":extra+=2
	spent=0

static func classify(d:Dictionary,v:Array,c:Array):
	if "tandem" in c and d.t=="two":
		# A 3 bridges a pair of ones and a pair of fours. A 6 doesn't.
		var order:=v.duplicate()
		order.sort()
		if order[1]>=order[2] or order[2]>=order[3]:return
		d.t="full"
	elif "prism" in c and d.t in ["high","small"]:
		var u:={}
		for x in v:u[x]=true
		if u.size()!=5:return
		d.t="large"
	elif "recipe" in c and d.t=="pair":
		var ordered:=v.duplicate()
		ordered.sort()
		if ordered!=[1,1,2,3,5]:return
		d.t="five"
	else:return
	d.idx=[0,1,2,3,4]
