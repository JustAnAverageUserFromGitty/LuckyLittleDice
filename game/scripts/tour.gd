extends CanvasLayer
## STORY TOUR (developer only): walks through every story moment in order, as if you'd played
## for weeks. Uses its own save and its own Pip memory, so real files are never touched.
## Start it from the title screen ("Story Tour" button, debug builds only) or with: -- --tour

const SAVE := "user://tour_save.json"
const MEM := "user://tour_pip_memory.json"

var m: Node
var bar: PanelContainer
var cap: Label
var next_btn: Button
var step := -1
var steps: Array = []
var active := false


func _ready() -> void:
	layer = 90
	bar = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.08, 0.14, 0.93)
	sb.border_color = Color("f7a8c4")
	sb.set_border_width_all(1)
	sb.set_content_margin_all(5)
	bar.add_theme_stylebox_override("panel", sb)
	bar.position = Vector2(4, 298)
	bar.size = Vector2(632, 58)
	bar.custom_minimum_size = Vector2(632, 58)
	add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	bar.add_child(row)
	cap = Label.new()
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.custom_minimum_size = Vector2(540, 0)
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap.add_theme_color_override("font_color", Color("fbeede"))
	var f: Font = load("res://assets/fonts/DotGothic16-Regular.ttf")
	cap.add_theme_font_override("font", f)
	cap.add_theme_font_size_override("font_size", 16)
	cap.add_theme_constant_override("line_spacing", -3)
	row.add_child(cap)
	next_btn = Button.new()
	next_btn.text = "Next >"
	next_btn.add_theme_font_override("font", f)
	next_btn.add_theme_font_size_override("font_size", 16)
	next_btn.custom_minimum_size = Vector2(76, 0)
	next_btn.focus_mode = Control.FOCUS_NONE
	next_btn.pressed.connect(next)
	row.add_child(next_btn)
	bar.visible = false
	_make_steps()


func _process(_d: float) -> void:
	if active:
		# Wait until Pip finishes whatever is happening (a question, the room, a speech).
		next_btn.disabled = m.meta.blocking() or m.menus.scare_layer.visible
		bar.visible = not m.memory.active and not m.endings.active  # these use the bottom of the screen


func start() -> void:
	for p in [SAVE, MEM]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	m.menus.warning.visible = false
	m.meta.tour = true
	m.meta.load_mem()
	active = true
	bar.visible = true
	step = -1
	next()


func stop() -> void:
	active = false
	bar.visible = false
	m.meta.reset_ui()
	m.meta.tour = false
	m.meta.load_mem()
	m.menus.show_title()


func next() -> void:
	step += 1
	if step >= steps.size():
		stop()
		return
	cap.text = steps[step][0]
	next_btn.text = "Finish" if step == steps.size() - 1 else "Next >"
	(steps[step][1] as Callable).call()


## Go to run n of the tour file (back from the title screen if needed).
func _run(n: int, force := "") -> void:
	m.menus.title.visible = false
	m.meta.reset_ui()
	m.left_midrun = false  # no quit speech by surprise: the tour shows it at its own step
	if n > 1:
		m.tut = -1  # as if you had played the first runs: no first-time greeting
	m.dev_force = force
	m.runs = n - 1
	m.new_run()
	m.dev_force = ""


func _fade_until_nib() -> void:
	var guard := 0
	while not m.hz.nib_gone() and guard < 20:
		m.menus._dev_fade()
		guard += 1


func _make_steps() -> void:
	steps = [
		["STORY TOUR. A separate save: your real files are safe. Press Next when you're ready. You can roll dice any time.",
			func(): m.start_file(SAVE)],
		["ACT 1: COZY (runs 1-5). Just a cute dice game. The only clue is on the title screen: a save you never made. JUN, 4,812 runs.",
			func(): m.quit_to_menu()],
		["If you played before on another file, or erased one, Pip still knows you. Pip's memory survives erasing.",
			func():
				_run(1)
				m.meta.G["total_runs"] = 30
				m.meta.G["erased"] = 1
				m.say(m.meta.familiar_line(), "normal")],
		["ACT 2: OFF (runs 6-15). Small wrong things, never explained. Pip slips. Roll: a die can flash 7 pips.",
			func(): _run(6, "slip")],
		["Pip starts asking questions. First: your name. Pip uses it from now on.",
			func(): m.meta.run_event("name")],
		["Next: your favourite friend. Careful. That friend will fade first.",
			func(): m.meta.run_event("fav")],
		["Friends fade: first the voice, then the face, then the name. Look at the dice. Pip covers for it.",
			func():
				_run(9)
				m.menus._dev_fade()
				m.menus._dev_fade()
				m.say(m._horror_start_line([m.hz.latest_lost()]), "normal")],
		["\"Are you alone right now?\"",
			func(): m.meta.run_event("alone")],
		["The Maker's notes turn up in the shop. Everything lost goes in the Ledger. (Close it to go on.)",
			func():
				for k in 3:
					m.menus._dev_note()
				m.menus.open_ledger()],
		["Rare scares, one per run at most: a second where everything stops... and a sixth die nobody owns.",
			func():
				m.menus.ledger_panel.visible = false
				m.sixth_die.visible = true
				m._silence()],
		["ACT 3: CRACKS (runs 16-35). Pip invites you home. Say Okay, click everything (June's diary is on the bed). Door twice to leave.",
			func():
				_run(16)
				m.meta.run_event("home")],
		["A window opens OUTSIDE the game. It only types. It can't see you, and it can't touch anything.",
			func(): m.meta.run_event("see")],
		["Pip reads your Windows name.",
			func(): m.meta.run_event("realname")],
		["\"Will you stay with me? Forever?\"",
			func(): m.meta.run_event("stay")],
		["THE MAKER'S LOG (run 28). A console opens. YOU type in it: type maker_log.txt  (Enter), then: open june",
			func():
				_run(28)
				m.meta.run_event("devlog")],
		["June's folder opened on your PC: her diary, a voice memo, her drawing, her letter. You can write back in reply_to_june.txt.",
			func():
				if not m.hz.answers.get("opened_june", false):
					m.meta.command("open june")],
		["PLAY AS HIM. July 16, 2019. You are June's father. A / D to walk, E to look and choose.",
			func():
				m.meta._close_console()
				m.memory.play("2019-07-16")],
		["December 24, 2019. Christmas. (In the real game you unlock these by typing remember <date> in the console.)",
			func(): m.memory.play("2019-12-24")],
		["January 9, 2020: the day he never wrote down. Headphones on, one more build. (Heavy: June dies, offscreen. Nothing is shown.)",
			func(): m.memory.play("2020-01-09")],
		["February 14, 2020. The night he left.",
			func(): m.memory.play("2020-02-14")],
		["Pip notices what you did out there: a reply to June, or deleting his log file. (Try it, then press Next.)",
			func(): _run(29)],
		["Return: pay to bring a friend back. It works, and Pip is grateful.",
			func(): m._do_return()],
		["Pip's Glow (the bar under Pip) shrinks with every loss. When it runs out, the run ends.",
			func(): m.glow = 8.0],
		["Pip remembers how you lose. Every time.",
			func():
				_run(20)
				var deaths: Array = m.meta.G["deaths"]
				for k in 3:
					deaths.append({"round": 3, "cause": "score", "last": "Two pair for 74", "diff": 34, "target": 270})
				m.meta.G["deaths"] = deaths
				m.say(m.meta.death_line(), "normal")],
		["Quit in the middle of a run, and come back... (headphones on. Click to read each line.)",
			func(): m.meta.quit_speech({"round": 3, "score": 236, "target": 270, "hands": 2, "phase": "play", "last": "Two pair for 74"}, false)],
		["...and next time Pip acts like nothing happened. (If you try to close the game from now on, Pip asks once.)",
			func(): _run(30)],
		["ACT 4: HONEST. Nib, June's courage, always fades last. Now Pip stops pretending.",
			func():
				_fade_until_nib()
				_run(36)],
		["The one big scare: the next time the game opens, it loads the wrong save. (Loud.)",
			func():
				m.quit_to_menu()
				m.menus.play_scare()],
		["June's room again. The Maker's side now, and the rest of June's diary (on the bed). Door twice to leave.",
			func():
				_run(37)
				m.meta.run_event("room2")],
		["\"Can I come out?\" Say yes: Pip walks on your real desktop for a bit.",
			func(): m.meta.run_event("out")],
		["Pip leaves you a letter in a real text file. (Notepad opens. It's just a note.)",
			func(): m.meta.run_event("note")],
		["The last Maker note: \"Restoration mechanic = guilt loop. Kind players are the most loyal.\" Even kindness was the design.",
			func():
				m.hz.notes = [0, 1, 2, 3, 4, 5]
				m.menus.open_ledger()],
		["ACT 5: THE ENDINGS. There are 8. First the fake one (in the real game it comes at run 15): a happy ending with credits... that isn't. Click through.",
			func():
				m.menus.ledger_panel.visible = false
				m.endings.play("fake")],
		["RETAINED, the bad ending: you kept playing until every friend was gone and never brought them back. After it, the title says Lucky You Should DIE forever.",
			func(): m.endings.play("retained")],
		["BROUGHT BACK: every friend whole again, and you saw his memories. Pip finally tells you who the Five really were.",
			func(): m.endings.play("kind")],
		["THE LAST ENTRY: after the other memories, type  remember 2021  in the console. His last memory. (Heavy: suicide is implied, never shown. A help card follows.)",
			func(): m.memory.play("2021")],
		["ERASED: type  del pip  in the console late in the game. Pip erases everything else first, then asks you to do the last part.",
			func():
				_run(40)
				m.endings.play("erased")],
		["PUT THE DICE DOWN, the true ending: you took real breaks, so Pip asks you to stop. After it, that file just says 'Pip is asleep'.",
			func(): m.endings.play("away")],
		["FOR WHOEVER PLAYS NEXT, the secret one: after 3 other endings, June's save on the title screen finally opens. Finish goes back to the title.",
			func(): m.endings.play("june")],
		["SOMEBODY CAME, the end of the story: what Pip says after January 9 (Route 9). The title screen after it has nobody at the table, once, and JUN says 4,813.",
			func(): m.endings.play("ninth")],
	]
