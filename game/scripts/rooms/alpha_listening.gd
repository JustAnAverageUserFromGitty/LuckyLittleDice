extends RefCounted
## A short queue of signal envelopes only. No samples, transcripts or files.
## Wait for recognition before reporting an ordinary loud utterance.
const WORD_LAG:=1.05
var events:Array[Dictionary]=[]
var last_frame:=-1.
var command_at:=-10.
var category:="background"

func reset():
	events.clear()
	command_at=-10.
	last_frame=-1.
	category="background"

func command(now:float):
	# A recognized word belongs to the most recent speech envelope.
	command_at=now
	category="command"
	if not events.is_empty() and now-events.back().last<=WORD_LAG:
		events.pop_back()

func step(mic,where:Vector2,report:Callable):
	var now:float=mic.clock
	if last_frame==now:return
	last_frame=now
	var kind:String=mic.voice
	if mic.deaf>0 or now-mic.last_loud>.12:
		category="background"
	elif now-command_at<.16:
		category="command"
	elif kind=="whisper":
		category="whisper"
	elif mic.loud and kind in ["speech","loud"]:
		category="audible"
		if events.is_empty() or now-events.back().last>.25:
			events.append({"start":now,"last":now,"where":where,"sent":false})
		events.back().last=now
	# Continuous noise gives one clue, not a stream of coordinates.
	while not events.is_empty():
		var first:=events[0]
		if now-first.last<WORD_LAG and now-first.start<2.5:break
		if not first.sent:
			report.call(first.where)
			first.sent=true
		if now-first.last<=.25:break
		events.pop_front()
