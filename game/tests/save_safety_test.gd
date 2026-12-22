extends SceneTree
## Saves survive a close on the warning screen, a damaged file and an interrupted write. Rolls are counted as rolled.
## Run in a disposable profile only: -- warning | damaged | broken | rolls
const SLOT := "user://slot1.json"
var m
var bad := 0

func check(ok: bool, what: String) -> void:
	print("ok   " if ok else "FAIL ", what)
	if not ok: bad += 1

func put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func text(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

func save(runs: int) -> String:
	return JSON.stringify({"runs": runs, "timeline": runs, "best": 9, "tut": -1, "seen_shop": true, "left_midrun": true, "horror": {"pname": "Tester", "answers": {"played": runs}}, "in_run": false, "ctx": {}})

func open_game(menu: bool) -> void:
	m = load("res://main.tscn").instantiate()
	m.skip_menu = not menu
	if not menu: m.save_path = "user://test_save.json"
	root.add_child(m)
	for i in 5: await process_frame

func end(name: String) -> void:
	if bad == 0: print("PASS save safety ", name)
	quit(1 if bad else 0)

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.wipe-check/core/"):
		print("FAIL needs a disposable profile")
		quit(2)
		return
	var part: String = OS.get_cmdline_user_args()[0]
	await call("t_" + part)
	end(part)

## Close the window on the content warning, before any file was opened.
func t_warning() -> void:
	var was := save(37)
	put(SLOT, was)
	await open_game(true)
	check(m.menus.warning.visible, "the warning is up")
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(text(SLOT) == was, "closing on the warning leaves File 1 alone")

## A file nobody can read, and no backup.
func t_damaged() -> void:
	var broken := save(37).left(120)
	put(SLOT, broken)
	await open_game(true)
	m.menus.show_title()
	var b: Button = m.menus.file_btns[0]
	check(not b.text.contains("New File"), "not offered as a new file: " + b.text)
	check(m.menus.erase_btns[0].visible, "it can still be erased")
	m.menus._pick_file(1)
	for i in 5: await process_frame
	check(m.menus.title.visible, "it does not open")
	check(text(SLOT) == broken, "and is left as it was")
	m.start_file(SLOT)   # even if something opens it anyway
	m._save()
	check(text(SLOT + ".damaged") == broken, "a copy is kept before anything is written over it")

## Backups, interrupted writes, erasing.
func t_broken() -> void:
	await open_game(true)
	m.menus.show_title()
	put(SLOT, save(37))
	m.start_file(SLOT)
	m._save()
	check(not FileAccess.file_exists(SLOT + ".tmp"), "no temporary file left behind")
	m.best = 21
	m._save()
	check(int(JSON.parse_string(text(SLOT)).best) == 21, "the newest save is in the file")
	check(text(SLOT + ".bak") != "", "the one before it is kept")
	put(SLOT, "")   # power cut: an empty file
	m.runs = 0
	m.best = 0
	m.menus.show_title()
	check(m.menus.file_btns[0].text.contains("Run 3"), "the title shows the backup: " + m.menus.file_btns[0].text)
	m.start_file(SLOT)
	check(m.best == 9 and m.hz.pname == "Tester", "the backup opens")
	m._save()
	check(JSON.parse_string(text(SLOT + ".bak")) is Dictionary, "the empty file never replaced the good backup")
	var now := text(SLOT)
	put(SLOT + ".tmp", now)   # stopped between the two renames
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	m.start_file(SLOT)
	check(m.hz.pname == "Tester", "an interrupted write is picked up again")
	m.save_path = ""
	put(SLOT, now)
	m.menus.show_title()
	m.menus._erase_file(1)
	m.menus._erase_file(1)
	check(m.menus.file_btns[0].text.contains("New File"), "erased stays erased: " + m.menus.file_btns[0].text)
	for e in ["", ".bak", ".tmp", ".damaged"]: check(not FileAccess.file_exists(SLOT + e), "nothing left at slot1.json" + e)
	m.meta.G["total_runs"] = 12
	m.meta.save_mem()
	m.meta.save_mem()
	put("user://pip_memory.json", "{\"tot")
	m.meta.load_mem()
	check(int(m.meta.G.total_runs) == 12, "Pip's memory comes back from its backup")

func hand(plan: Array) -> bool:
	m.dares.clear()
	m.new_run()
	m.tut = -1
	m.busy = false
	m.coins = 10
	m.round_n = 2
	m.target = 100000
	m.new_hand()
	m.dares.begin("once")
	m.dares.taken = true
	m.dares.need = 1
	for step in plan:
		m.busy = false
		m.held = [false, false, false, false, false]
		if step == "roll": m.do_roll()
		elif step == "bo":
			m.powers.charge = [9, 0, 0, 0, 0]
			m.powers.use(0)
		for i in 300:
			if not m.busy: break
			await process_frame
	m.busy = false
	var before: int = m.coins
	m.do_score()
	return m.coins - before >= 4   # what the slip pays

## "One roll, then score", with Bo's extra roll.
func t_rolls() -> void:
	await open_game(false)
	m.hz.fade = [0, 0, 0, 0, 0]
	check(await hand(["roll"]), "one roll pays")
	check(await hand(["roll", "bo"]), "one roll, then Bo's power unused, still pays")
	check(not await hand(["roll", "roll"]), "two rolls do not pay")
	check(not await hand(["roll", "bo", "roll"]), "two rolls with Bo's extra one do not pay")
