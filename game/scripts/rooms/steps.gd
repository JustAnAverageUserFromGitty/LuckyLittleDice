extends RefCounted
## What his feet and his clothes sound like, for every 3D room. Real recordings (tools/foley.py, docs/audio-sources.md):
## audio/steps/<surface>/N.wav is the sole on that surface. Under it lies his weight and what the floor does with it.
## A room sets `ground`, or overrides ground_at(point) when the floor changes. Add a surface: a folder, and a row here.
##   sole, weight, body: how loud each layer is (dB), and which low body. creak: how often a board answers.
const SURFACES := {
	"steel": {"sole": -9., "weight": -26., "body": "grate", "creak": 0.},
	"concrete": {"sole": -9., "weight": -27., "body": "concrete", "creak": 0.},
	"tile": {"from": "concrete", "sole": -10., "weight": -34., "body": "concrete", "creak": 0.},
	"wood": {"sole": -9., "weight": -27., "body": "wood", "creak": .22},
	"carpet": {"sole": -12., "weight": -35., "body": "wood", "creak": .10},
	"gravel": {"sole": -9., "weight": -33., "body": "concrete", "creak": 0.},
	"grass": {"sole": -10., "weight": -36., "body": "concrete", "creak": 0.},
	"glass": {"sole": -9., "weight": -30., "body": "concrete", "creak": 0.},      # three layers of it, and nothing under them
	"snow": {"sole": -7., "weight": -34., "body": "wood", "creak": 0.},
}
var sets := {}
var bags := {}
var last := -1
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

## All recordings called <path>0, <path>1 ...
func family(path: String) -> Array:
	if not sets.has(path):
		var found := []
		while ResourceLoader.exists("%s%d.wav" % [path,found.size()]):
			found.append(load("%s%d.wav" % [path,found.size()]))
		sets[path] = found
	return sets[path]

## A different one every time: the whole bag is used before any comes back, and never the same twice running.
func pick(path: String) -> AudioStream:
	var all := family(path)
	if all.is_empty():
		return null
	var bag: Array = bags.get(path,[])
	if bag.is_empty():
		bag = range(all.size())
		for i in range(bag.size()-1,0,-1):
			var j := rng.randi_range(0,i)
			var keep: int = bag[i]
			bag[i] = bag[j]
			bag[j] = keep
		if all.size()>1 and bag[-1]==int(bags.get(path+"last",-1)):
			bag.push_front(bag.pop_back())
	last = bag.pop_back()
	bags[path] = bag
	bags[path+"last"] = last
	return all[last]

## One foot comes down. pace: metres a second. Returns which recording it was.
func land(room, surface: String, foot: Vector3, pace: float, bare := false) -> int:
	var s: Dictionary = SURFACES.get(surface,SURFACES.concrete)
	var soft := lerpf(-9.,0.,clampf(pace/1.9,0.,1.))
	if bare:                                       # skin on the floor: the user's own feet. Carpet takes most of it
		room._at(pick("res://audio/steps/bare/"),foot,s.sole+soft-(11. if surface=="carpet" else 5.),rng.randf_range(.97,1.02))
	else:
		room._at(pick("res://audio/steps/%s/" % s.get("from",surface)),foot,s.sole+soft,rng.randf_range(.985,1.015))
	var which := last
	if not bare:
		room._at(pick("res://audio/boots/"+s.body),foot,s.weight+soft*1.4,rng.randf_range(.98,1.02))
	if rng.randf()<s.creak and not room.hushed():
		room._at(pick("res://audio/foley/creak"),foot+Vector3(rng.randf_range(-.3,.3),0,rng.randf_range(-.3,.3)),-11.+soft*.5,rng.randf_range(.97,1.02))
	return which

## Sleeve against side, between one step and the next.
func cloth(room, pace: float) -> void:
	room._at(pick("res://audio/foley/cloth"),room.cam.position-Vector3.UP*.45,lerpf(-17.,-8.,clampf(pace/1.9,0.,1.)),rng.randf_range(.97,1.03))
