extends SceneTree
## Checks the horror rules: erosion order (most-used first, Nib last), Return, the scare flag, distortion.
const H := preload("res://scripts/horror.gd")
const FR := [{"n": "Bo"}, {"n": "Tilly"}, {"n": "Mags"}, {"n": "Biscuit"}, {"n": "Nib"}]

func _init() -> void:
	var ok := true
	var h = H.new()
	h.use = [1, 9, 3, 0, 50]  # Nib used the most, but must still fade last
	print("run 7 lost: ", h.erode(7, FR))
	var first: Array = h.erode(8, FR)
	print("run 8 lost: ", first)
	ok = ok and first == ["Tilly's voice"]
	var all := []
	for r in range(9, 60):
		all += h.erode(r, FR)
	print("order: ", all)
	ok = ok and all[0] == "Tilly's face" and all[1] == "Tilly" and all[-1] == "Nib"
	ok = ok and h.nib_gone() and h.scare == 1
	print("glow max after all: ", h.glow_max())
	var back: String = h.return_one()
	print("returned: ", back, "  scare now ", h.scare, "  fade ", h.fade)
	ok = ok and back == "Nib" and not h.nib_gone() and h.scare == 0
	var d := H.new()
	d.add(2.5)
	ok = ok and d.level() == 2
	d.add(-5.0)
	ok = ok and d.level() == 0
	var copy = H.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(h.to_dict())))
	ok = ok and copy.fade == h.fade and copy.ledger.size() == h.ledger.size()
	print(h.ledger_bbcode().substr(0, 200))
	print("HORROR TEST ", "PASSED" if ok else "FAILED")
	quit()
