extends Control
## A sheet of paper held up in front of his eyes, to be read: big, sharp, and over the old camera picture, not in it. It stays until it is put down.
## Any room built on worker.gd:  hold_up([["GLASS BRIDGE",15,true],["Hit pane 7 with the hammer.",11,false], ...])
## A line that is "" is a gap. "board": true draws the clipboard behind it.
const WIDE:=276.
const PAD:=20.
var up:=0.                       # 0 below the picture, 1 before his eyes
var open:=true
var high:=0.
var board:=false
var sway:=0.
var lines:=[]
var picture:Texture2D                    # a drawing or a letter instead of lines
var fonts:=[preload("res://assets/fonts/DroidSerif-Regular.ttf"),preload("res://assets/fonts/DroidSerif-Bold.ttf")]
var grain:=NoiseTexture2D.new()

func _init(what,on_board:=false):
	if what is Image:picture=ImageTexture.create_from_image(what)
	else:lines=what
	board=on_board
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(640,360)
	high=PAD*2.+(12. if board else 0.)
	for l in lines:high+=_tall(l)
	high=maxf(high,236.)
	if picture!=null:high=WIDE*picture.get_height()/picture.get_width()
	var n:=FastNoiseLite.new()
	n.frequency=.09
	n.fractal_octaves=5
	grain.width=256
	grain.height=256
	grain.noise=n

func _tall(l:Array)->float:
	if l[0]=="":return l[1]
	var f:Font=fonts[1 if l[2] else 0]
	return f.get_multiline_string_size(l[0],HORIZONTAL_ALIGNMENT_LEFT,WIDE-PAD*2.,l[1]).y+5.

## Returns false once it is down again.
func frame(dt:float)->bool:
	up=move_toward(up,1. if open else 0.,dt/(.42 if open else .30))
	sway+=dt
	queue_redraw()
	return open or up>0.

func _draw():
	var k:=smoothstep(0.,1.,up)
	if k<=0.:return
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,.52*k))
	var at:=Vector2(320.+.6*sin(sway*1.1),lerpf(360.+high*.6,152.,k)+1.1*sin(sway*1.62))
	draw_set_transform(at,lerpf(.16,-.012,k)+.004*sin(sway*.8),Vector2.ONE)
	var o:=Vector2(-WIDE,-high)*.5
	for i in 5:draw_rect(Rect2(o+Vector2(-3-i,1-i),Vector2(WIDE,high)+Vector2(6,6)+Vector2(i,i)*2.),Color(0,0,0,.09))
	if board:
		draw_rect(Rect2(o-Vector2(9,17),Vector2(WIDE+18,high+27)),Color("4b3726"))
		draw_texture_rect(grain,Rect2(o-Vector2(9,17),Vector2(WIDE+18,high+27)),false,Color(.75,.5,.3,.20))
	draw_rect(Rect2(o,Vector2(WIDE,high)),Color("d9d5c8"))
	draw_texture_rect(grain,Rect2(o,Vector2(WIDE,high)),false,Color(.62,.55,.42,.09))
	draw_rect(Rect2(o,Vector2(WIDE,high)),Color(.35,.30,.22,.35),false,.6)
	draw_line(o+Vector2(0,high*.5),o+Vector2(WIDE,high*.5-1.),Color(.3,.25,.18,.13),.8)      # it was folded once
	if board:
		draw_rect(Rect2(Vector2(-38,o.y-22),Vector2(76,17)),Color("8b9092"))
		draw_rect(Rect2(Vector2(-38,o.y-22),Vector2(76,3)),Color("b9bdbd"))
		draw_rect(Rect2(Vector2(-54,o.y-7),Vector2(108,8)),Color("767b7d"))
		draw_circle(Vector2(0,o.y-14),3.4,Color("35322c"))
	if picture!=null:draw_texture_rect(picture,Rect2(o,Vector2(WIDE,high)),false,Color(1,1,1,.97))
	var y:=o.y+PAD+(6. if board else 0.)
	for l in lines:
		if l[0]!="":
			var f:Font=fonts[1 if l[2] else 0]
			draw_multiline_string(f,Vector2(o.x+PAD,y+f.get_ascent(l[1])),l[0],HORIZONTAL_ALIGNMENT_LEFT,WIDE-PAD*2.,l[1],-1,Color("1b1a20",.94))
		y+=_tall(l)
