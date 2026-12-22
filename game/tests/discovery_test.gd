extends "res://tests/campaign_sprint.gd"
func last_page():
	for i in 3:await process_frame
	var bar=m.menus.tapes_text.get_v_scroll_bar()
	bar.value=bar.max_value
	for i in 3:await process_frame

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	var ui=m.menus
	var x=m.collapse
	if "restore" in OS.get_cmdline_user_args():
		assert(x.ready_for(m,7,[]) and m.hz.answers.presented_records.size()==4)
		print("PASS discovery restart")
	else:
		var st:=0
		for sr in range(1,130):
			var next:=preload("res://scripts/lore.gd").stage_of(sr,true)
			if st!=next:
				st=next
				m.tapes.unlock_for_stage(st)
		print("Unbroken stage transitions unlock ",m.tapes.found())
		assert(not m.tapes.found().has("m03"))
		m.hz.answers.tapes=["021","m01","m03"]
		m.hz.meta.append("devlog")
		m.hz.answers.read_log=true
		assert(not x.ready_for(m,6,[]))
		ui.open_tapes()
		ui.play_tape("021")
		await process_frame
		ui.tapes_panel.hide()
		await create_timer(1.6).timeout
		assert(not m.hz.answers.has("presented_records"))
		ui.open_tapes()
		ui.transcript_mode.button_pressed=true
		ui.play_tape("021")
		await last_page()
		assert("021" in m.hz.answers.get("presented_records",[]))
		ui.play_tape("m01")
		await last_page()
		assert(not x.ready_for(m,6,[]))
		ui._read_maker_log()
		for i in 5:await process_frame
		assert(not x.ready_for(m,6,[]))
		await last_page()
		assert(x.ready_for(m,6,[]) and not x.ready_for(m,7,[]))
		ui.tapes_panel.hide()
		m.tapes.presented("m03",m.Horror.new())
		assert(not x.ready_for(m,7,[]))
		var q=m.meta.command("play m03")
		assert(not x.ready_for(m,7,[]))
		m.meta.open_console("Records",q)
		m.meta.archive.tab=1
		m.meta._console_tick(2.)
		assert(m.meta.console_queue.size()==q.size())
		m.meta.archive.tab=0
		for i in q.size():m.meta._console_tick(2.)
		assert(x.ready_for(m,7,[]))
		m.meta._close_console()
		m.tapes.presented("m03",m.hz)
		assert(m.hz.answers.presented_records.size()==4)
		print("PASS interruptions, text-only, log, terminal, replay and slot guards")
		m.phase="shop"
		m.round_n=1
		m.coins=15
		m.builds.enabled=true
		m._gen_shop()
		await process_frame
		var second=m.shop[1]
		assert(second.has("intro") and m._item(second).partner==m._item(m.shop[0]).n)
		var price=m._item(second).c
		m.buy(1)
		assert(second.id in m.charms and m.coins==15-price)
		m.builds.enabled=false
		assert(m._item(second).c==price+1)
		m._gen_shop()
		assert(not m.shop[1].has("intro"))
		print("PASS first shop partner, actual debit and normal price")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
