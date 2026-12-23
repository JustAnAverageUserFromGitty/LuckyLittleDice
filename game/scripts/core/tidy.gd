extends RefCounted
## Frees what an object made for itself and never hung in anywhere. Many rooms make their labels and lights as soon as they exist and hang them in
## later. If the game is closed in between, or a room that was made ahead is thrown away, nobody owns those. In the exported game a light left
## behind like that damages the memory while the game closes (0xC0000374, found 2026-12-23 in the demo, closed within seconds of its start).
## Call it from _notification(NOTIFICATION_PREDELETE). It only takes nodes that hang nowhere, and never one that this object hangs in.
## It also looks into the room's own helpers (scripts without a place in the tree), if nobody else holds them. Test: half_made.

# ---- Jobs on other processor cores that nobody waits for. The game may not close under them: main.gd calls settle() on its way out.
static var _lock := Mutex.new()
static var _running := 0
static var names := {}              # which are at work: for the test
static var closing := false          # long jobs look at this and stop at the next good place

static func job(work: Callable, called: String) -> int:
	_lock.lock()
	_running += 1
	names[called] = names.get(called, 0)+1
	_lock.unlock()
	return WorkerThreadPool.add_task(func():
		work.call()
		_lock.lock()
		_running -= 1
		names[called] -= 1
		_lock.unlock(), false, called)

## The same for a job in many parts: work(k) for each k.
static func group(work: Callable, count: int, called: String, high := false) -> int:
	_lock.lock()
	_running += count
	names[called] = names.get(called, 0)+count
	_lock.unlock()
	return WorkerThreadPool.add_group_task(func(k: int):
		work.call(k)
		_lock.lock()
		_running -= 1
		names[called] -= 1
		_lock.unlock(), count, -1, high, called)

## Usually nothing or a few hundredths of a second. Never more than two seconds: closing always works.
static func settle() -> void:
	closing = true
	var from := Time.get_ticks_msec()
	while _running > 0 and Time.get_ticks_msec()-from < 2000:
		RenderingServer.force_sync()          # a job may be waiting for the picture's side to answer, which only this thread does
		OS.delay_msec(2)

# ---- Pieces
const OURS := ["res://scripts/rooms/", "res://scripts/cinema/", "res://scripts/core/room_prep.gd"]

static func pieces(owner: Node) -> void: _look(owner, owner, 0, {})

static func _ours(script) -> bool: return script != null and OURS.any(func(p): return script.resource_path.begins_with(p))

static func _look(o: Object, owner: Node, depth: int, been: Dictionary) -> void:
	been[o.get_instance_id()] = true
	for p in o.get_property_list():
		if not p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: continue
		var v = o.get(p.name)
		if typeof(v) != TYPE_OBJECT or not is_instance_valid(v) or been.has(v.get_instance_id()): continue
		if v is Node:
			if v == owner or v.is_queued_for_deletion() or v.is_ancestor_of(owner): continue
			if owner.is_ancestor_of(v):          # goes with the room by itself, but not what it has not hung in yet
				if depth < 3 and _ours(v.get_script()): _look(v, owner, depth+1, been)
			elif v.get_parent() == null and not v.is_inside_tree():
				if _ours(v.get_script()):
					if depth < 3: _look(v, owner, depth+1, been)          # what it made for itself, first
				elif v.get_script() != null: continue
				if is_instance_valid(v): v.free()
		elif v is RefCounted and depth < 2 and _ours(v.get_script()) and v.get_reference_count() <= 2: _look(v, owner, depth+1, been)      # his and this one
