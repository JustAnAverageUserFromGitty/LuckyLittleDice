extends RefCounted
const DB := preload("res://phobias/questions.gd")
const Catalog := preload("res://phobias/catalogue.gd")
const GAP := 2
var answers := {}
var limits := {}
var finished := false
var chats := true
var last_round := 0
var previous := ""
var path := ""
var pending := ""
var invalid := false
var rng := RandomNumberGenerator.new()

func _init(file := "") -> void:
	path = file
	rng.randomize()
	if file.is_empty() or not FileAccess.file_exists(file):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not d is Dictionary or d.get("version") != 1 or not d.get("limits") is Dictionary or not d.get("answers") is Dictionary:
		invalid = true
		return
	for tag in d.limits:
		if not DB.TOPICS.has(tag) or d.limits[tag] not in ["gentle","avoid"]:
			invalid = true
			return
	limits = d.limits
	answers = d.answers
	finished = d.get("finished",false)==true
	chats = d.get("chats",true)==true
	if d.get("round") is float or d.get("round") is int:
		last_round = maxi(0,int(d.round))
	previous = str(d.get("previous",""))

func save() -> bool:
	if path.is_empty():
		return true
	if invalid:
		return false
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version":1,"limits":limits,"answers":answers,"finished":finished,
		"chats":chats,"round":last_round,"previous":previous}))
	file.flush()
	return file.get_error()==OK

func set_limit(tag: String, value: String) -> bool:
	if not DB.TOPICS.has(tag) or value not in ["standard","gentle","avoid"]:
		return false
	if value=="standard":
		limits.erase(tag)
	else:
		limits[tag] = value
	return save()

func reset() -> bool:
	invalid = false
	finished = false
	chats = true
	answers.clear()
	limits.clear()
	last_round = 0
	previous = ""
	pending = ""
	return save()

func answer(q: Dictionary, index: int) -> bool:
	if invalid or answers.has(q.id) or index < -1 or index >= q.keys.size():
		return false
	var value: String = "skip" if index < 0 else q.keys[index]
	answers[q.id] = value
	if q.kind=="limit" and value in ["avoid","gentle"] and limits.get(q.tag)!="avoid":
		limits[q.tag] = value
	pending = ""
	return save()

func finish_intro(skip_rest := false) -> bool:
	finished = true
	if skip_rest:
		chats = false
	return save()

# The host must assert an idle window and pass a monotonic count of completed rounds.
func offer(window: String, rounds: int, idle: bool, story_busy := false) -> Dictionary:
	if invalid or not finished or not chats or not idle or story_busy or not pending.is_empty() or rounds-last_round<GAP:
		return {}
	for q in DB.later():
		if q.window!=window or answers.has(q.id):
			continue
		if q.kind=="limit" and limits.has(q.tag):
			continue
		pending = q.id
		last_round = rounds
		save()
		return q
	return {}

func eligibility(row: Dictionary) -> String:
	if invalid or not row.get("tags") is Array or row.tags.is_empty() or row.get("category") not in row.tags:
		return "avoid"
	var mode := "standard"
	for tag in row.tags:
		if not DB.TOPICS.has(tag) or limits.get(tag)=="avoid":
			return "avoid"
		if limits.get(tag)=="gentle":
			mode = "gentle"
	return mode

# Host supplies only approved, built variants. Missing variants never fall back to stronger ones.
# The isolated lab supplies synthetic availability for catalogue review only.
func pick(available: Dictionary, seen: Array = [], chapter := 0) -> Dictionary:
	var groups := {}
	var fresh := {}
	for row in Catalog.ROWS:
		if chapter!=0 and row.chapter!=chapter:
			continue
		var mode := eligibility(row)
		if mode=="avoid" or mode not in available.get(row.id,[]):
			continue
		var pool := groups if row.id in seen else fresh
		if not pool.has(row.category):
			pool[row.category] = []
		pool[row.category].append({"id":row.id,"title":row.title,"category":row.category,"mode":mode})
	var choices := groups if fresh.is_empty() else fresh
	if choices.is_empty():
		return {"mode":"summary"}
	var categories := choices.keys()
	if categories.size()>1:
		categories.erase(previous)
	var weights := categories.duplicate()
	for q in DB.intro():
		var interest = answers.get(q.id,"neutral")
		if interest in q.keys and interest in categories:
			weights.append(interest)
	var tag: String = weights[rng.randi_range(0,weights.size()-1)]
	var options: Array = choices[tag]
	return options[rng.randi_range(0,options.size()-1)]

func record_visit(row: Dictionary) -> void:
	previous = row.get("category","")
	save()
