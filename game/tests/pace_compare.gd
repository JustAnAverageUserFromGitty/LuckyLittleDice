extends SceneTree
## Offline counterfactual. One continuous session, no system time, no saves or scene playback.
## Both arms see identical doors, milestones and opportunities. A reservation starts
## at scene entry. No automatic eligibility for any unreviewed event in the game.
const Book=preload("res://scripts/events/catalogue.gd")
const Lore=preload("res://scripts/lore.gd")
const Clock=preload("res://scripts/core/story_clock.gd")

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	for profile in ["short","typical","long"]:
		for method in ["legacy","credit"]:
			var sums:=[0,0,0,0,0,0]
			for sample in 60:
				var timeline=history(profile,method,sample)
				var fixed=trial(timeline,false,sample)
				var variable=trial(timeline,true,sample)
				sums[0]+=fixed[0]
				sums[1]+=variable[0]
				sums[2]+=int(fixed[0]==4)
				sums[3]+=int(variable[0]==4)
				sums[4]+=fixed[1]
				sums[5]+=variable[1]
			print(profile," ",method," events/60 sessions ",sums.slice(0,2)," all four ",sums.slice(2,4)," seconds in scenes ",sums.slice(4,6))
		for scenario in ["delayed","missing","resume"]:
			var total:=[0,0]
			var full:=[0,0]
			for sample in 60:
				var line=history(profile,"legacy",sample)
				for k in 2:
					var hits:int=trial(line,k==1,sample,scenario)[0]
					total[k]+=hits
					if hits==4:full[k]+=1
					if scenario=="missing":assert(hits<=2)
			print(profile," ",scenario," opportunities ",total," all four ",full)
	quit()

func history(profile:String,method:String,sample:int)->Array:
	var rng:=RandomNumberGenerator.new()
	rng.seed=1301+sample
	var events:=[]
	var attempt:=1
	var seconds:=0
	var bonus:=0.
	var clock=Clock.new()
	var d=clock.data({},1)
	while seconds<10800:
		clock.start(d,attempt)
		var rounds:=rng.randi_range(1,3) if profile=="short" else rng.randi_range(4,8) if profile=="typical" else rng.randi_range(16,26)
		for rd in range(1,rounds+1):
			var hands:=4 if rd==rounds else rng.randi_range(2,4)
			for hand in hands:
				seconds+=rng.randi_range(12,25)
				clock.score(d,hand==hands-1 and rd!=rounds)
				# Optimistic progress ceiling. Assume required discoveries succeed promptly.
				var story:=Lore.story_of(attempt)+int(bonus) if method=="legacy" else floori(d.credit)
				var stage:=Lore.stage_of(story,story>=11)
				if seconds>=10800:break
				if rd==10 or (attempt%4==0 and rd<=12) or rng.randf()<.22:continue
				events.append([seconds,stage,hand!=hands-1])
			seconds+=rng.randi_range(10,32)
		clock.loss(d)
		bonus+=.75+maxf(0.,(rounds-4)/4.)
		attempt+=1
	return events

func trial(timeline:Array,variable:bool,sample:int,scenario:="baseline")->Array:
	var rng:=RandomNumberGenerator.new()
	rng.seed=7411+sample
	var due:=0
	var used:=[]
	var duration:=0
	var observed:={}
	var elapsed:=0
	for event in timeline:
		# Stress scenarios use illustrative delays from reaching a suggested stage.
		# A 30-minute absence after 90 minutes advances only the wall-clock policy.
		var now:int=event[0]+duration
		if scenario!="" and scenario!="baseline" and now>=10800:break
		if scenario=="resume" and now>=5400 and not variable:now+=1800
		if scenario=="baseline":now=event[0]
		for id in ["happier","count","closer","turns"]:
			var card:Dictionary=Book.info(id)
			if used.has(id) or event[1]<card.suggest:continue
			if not observed.has(id):observed[id]=event[0]
			if scenario=="missing" and id in ["happier","turns"]:continue
			if scenario!="baseline" and event[0]-observed[id]<{"happier":600,"count":120,"closer":0,"turns":900}[id]:continue
			if now<due:continue
			if card.moment=="after_score" and not event[2]:continue
			assert(now>=due and (used.is_empty() or now-elapsed>=(1200 if variable else 2700)))
			elapsed=now
			used.append(id)
			duration+=card.seconds
			due=now+(rng.randi_range(1200,1800) if variable else 2700)
			break
	return [used.size(),duration]
