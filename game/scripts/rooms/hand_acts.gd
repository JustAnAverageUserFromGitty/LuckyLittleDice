extends RefCounted
## What hands do to things: take, twist, shake, crush, strike. Only the timing and the shape of it, so that the player's own hands (worker.gd,
## loose.gd) and everybody else's (people.gd, siege.gd) do it the same way. All of it asks for seconds.
## Where the numbers come from: docs/core/Claude-walking-and-hands.md

## Take. How far each finger is shut on the way there: index, middle, ring, little, thumb. way 0..1 is the road, shut 0..1 the grip.
## The hand stands widest at two thirds of the way and closes on what is left of it. The thumb hardly waits.
static func open_for(to:Array,way:float)->Array:
	var wide:=smoothstep(.12,.62,way)*(1.-smoothstep(.70,.98,way))
	var out:=[]
	for i in 5:out.append(lerpf(to[i],[.10,.09,.12,.16,.04][i],wide))
	return out

## Twist. u seconds since he has it, `secs` for the turn. It sticks, gives all at once, goes a little too far and comes back.
static func twist(u:float,secs:=.34)->float:
	var k:=clampf(u/secs,0.,1.)
	return .07*smoothstep(0.,.30,k)+.93*pow(smoothstep(.24,.92,k),1.25)+.055*sin(PI*clampf((k-.80)/.20,0.,1.))
## What the forearm does for a turn of `all`: it is wound up the other way first, so that it ends where a wrist is comfortable.
## A forearm goes some 65 degrees one way and 75 the other, no further.
static func wound(all:float,k:float)->float:
	return clampf(all*(k-.45),-1.13,1.13)

## Shake. x the arm, y the trunk, z the head, -1..1. The trunk begins, the hands follow, the head comes last and whips.
## An elbow swings three to four times a second. No two shakes are alike.
static func shake(u:float,hz:=3.6)->Vector3:
	var p:=TAU*hz*(u+.018*sin(u*5.3))
	var hard:=1.+.18*sin(u*7.9+.6)
	return Vector3(sin(p)*hard+.16*sin(p*2.+.7),sin(p+.65)*hard,sin(p-.95)*hard)

## Crush. How far it has given way, u seconds since he began to press: nothing, then it buckles at once, holds, and buckles again.
static func crush(u:float)->float:
	return .05*smoothstep(0.,.26,u)+.53*smoothstep(.26,.33,u)+.07*smoothstep(.33,.60,u)+.35*smoothstep(.60,.69,u)
const GIVES:=[.27,.61]
const CRUSHED:=1.02
## How hard he presses meanwhile: it runs ahead of what gives way, and trembles at the end of it.
static func press(u:float)->float:
	return smoothstep(0.,.24,u)*(1.-.35*smoothstep(.27,.36,u)*(1.-smoothstep(.36,.52,u)))*(1.-smoothstep(CRUSHED-.16,CRUSHED+.10,u))
static func tremble(u:float)->Vector3:
	return Vector3(sin(u*57.),sin(u*71.+1.),sin(u*49.+2.))*.0011*press(u)
## Strike. u in seconds, the blow lands at 0. back: arm drawn back and up. trunk: the body is there first. cock: the wrist is laid back
## and stays so until the very end, when it is let go; that is what makes it fast. off: it springs back a little from what it hit.
const DRAWS:=.34
static func strike(u:float)->Dictionary:
	var draw:=smoothstep(-DRAWS,-.13,u)
	var go:=clampf((u+.115)/.115,0.,1.)
	var body_:=clampf((u+.175)/.13,0.,1.)
	var off:=sin(PI*clampf(u/.13,0.,1.))
	return {"back":draw*(1.-go*go),"trunk":draw*(1.-2.*smoothstep(0.,1.,body_))+smoothstep(.10,.34,u)*(1. if u>.10 else 0.),"cock":draw*(1.-smoothstep(-.045,.0,u)),"off":off}
