extends RefCounted
## What a fear does to the dice. To give F015 a dice rule, add scripts/fears/f015.gd that extends
## this file and overrides only what it needs. Nothing in main.gd has to change.
##
## Hide a die with fears.hidden[i] = true. The picture, preview, tooltips and Pip's help all respect it.
## Never write to the save from here: the director records progress.

var m      # main.gd
var fears  # director.gd
var id := ""
var mild := false  # the player asked for a gentler version of something in this fear
var deep := false  # the player answered the long questions: hit harder
var data := {}  # whatever the 3D room reported (see director.room_result)


## The round the dice rule waits for if the player quit before playing it.
func resume_round() -> int:
	return 10


## Multiplies the round's goal. 1.0 leaves it alone.
func goal_scale() -> float:
	return 1.0


func start() -> void:
	pass


## The round ended, the run ended, or it was cancelled. Put back anything you changed.
func stop() -> void:
	pass


## A fresh hand, before its first roll.
func hand() -> void:
	pass


## A roll was accepted. The dice haven't changed yet.
func before_roll(_targets: Array) -> void:
	pass


## New faces are in m.cur, before the throw is drawn.
func rolled(_targets: Array) -> void:
	pass


## A hand is about to be scored.
func scoring() -> void:
	pass


## Extra points for this hand. Used by both the preview and the final score, so don't change state here.
func bonus(_result: Dictionary) -> int:
	return 0


## A die was clicked. Return true if the fear used the click, so it isn't kept or released.
func click(_i: int) -> bool:
	return false


## Every frame while the board is idle (never during a scene or a menu).
func tick(_dt: float) -> void:
	pass


## One short line under the score preview.
func status() -> String:
	return ""


## Extra F9 buttons: [["Label", Callable], ...]
func dev_actions() -> Array:
	return []
