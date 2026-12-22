extends RefCounted
const WAKE := [
	[.4,"June","Dad?"],[2.25,"Dad","Hmm?"],[4.1,"Dad","June? What are you doing?"],
	[7.4,"Dad","It's four in the morning."],
	[10.4,"June","Well... I had a nightmare, and I got scared,"],
	[13.6,"June","so I went outside. But it was really cold,"],
	[16.6,"June","so I put my mittens on..."],[20.4,"June","And I dropped one."],
	[23.1,"Dad","Where?"],[24.8,"June","In the water."],[27.5,"Dad","Out there?"],
	[30.4,"Dad","June, it's four in the morning. It's fine."],
	[33.6,"Dad","I'll buy you another pair when we reach shore."],
	[37.4,"June","But Mom made them for me."],[41.1,"June","... It's the last thing I have from her."],
	[45.6,"Dad","[sighs]"],[47.4,"Dad","Jesus Christ... Okay, fine. Go get my diving gear."],
	[51.6,"Dad","But if you lose it again, I'm not going back for it."],
	[56.6,"June","Dad, are you mad at me?"],[59.3,"Dad","No, June. I'm tired."],
	[63.4,"Dad","It's fine. Dad will try to find your mitten, okay, June?"],
	[67.5,"June","Dad?"],[69.1,"Dad","Yes?"],[70.6,"June","What if there are sharks?"],
	[73.4,"Dad","I'll ask them to help me."],[76.1,"June","You can do that?"],
	[78.3,"Dad","Yeah. It comes naturally when you do your homework"],
	[81.8,"Dad","and behave. Now go do your homework."],
	[87.5,"Dad","Nothing to be afraid of. It's just a mitten."],
	[91.1,"Dad","What's the worst that could happen?"],
	[94.2,"Dad","A shark swims past me? That's all."],[97.6,"",""]]

static func duration(seconds: float) -> String:
	var minutes := floori(seconds/60.)
	if minutes<1: return "I wasn't even gone for a minute."
	if minutes<20: return "I was only gone for %d minute%s."%[minutes,"" if minutes==1 else "s"]
	if minutes<60: return "I wasn't even gone for an hour."
	return "I wasn't gone that long, June."

static func ending(seconds: float) -> Array:
	return [[.35,"Dad","Oh, God..."],[2.3,"","[quiet crying inside the cabin]"],
		[4.4,"June","DAD!"],[5.9,"June","I THOUGHT YOU DIED!"],
		[8.3,"Dad","What? June, what are you talking about?"],[11.3,"Dad",duration(seconds)],
		[14.5,"June","You've been gone all night!" if seconds>=3600 else "No! It's been hours!"],
		[17.5,"Dad","Hours? Come on, June. It wasn't that long."],
		[21.1,"Dad","Here. Look what I found."],[24.1,"",""],[26.7,"June","Dad?"],
		[28.6,"Dad","Yes?"],[30.6,"June","Where's the other one?"],[34.4,"",""]]
