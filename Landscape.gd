extends Node2D
const MAP = preload("res://delta.png")
const CANE = preload("res://cane.png")
const A = Vector2(495,-203)
const B = Vector2(410,198)
const O = Vector2(210,325)
var clock = 0.
var stage = 0
var progress = 0.
var road = Curve2D.new()
var base: Vector2
var forward: Vector2
var side: Vector2
var spin = 0.

func _ready():
	road.add_point(Vector2(400,647))
	road.add_point(Vector2(1090,355),Vector2(-160,67),Vector2(65,-27))
	road.add_point(Vector2(1175,300),Vector2(0,20),Vector2(0,-25))
	road.add_point(Vector2(1020,205),Vector2(70,34))

func _draw():
	draw_texture_rect(MAP,Rect2(0,0,1280,720),false)
	for i in 45:
		var pos = Vector2(60,256)+Vector2(750,364)*fmod(clock*.045+i*.069,1.)+Vector2(0,sin(i*12.)*13)
		draw_line(pos,pos+Vector2(11,2),Color("b1ead4aa"),1.4,true)
	var watered = progress if stage == 2 else float(stage>=3 and stage<=4)
	var cut = progress if stage == 4 else 0.
	if stage != 7:
		for i in 20:
			var start = O+B*((i+.5)/20.)
			var end = start+A*(progress if stage==0 else 1.)
			if start==end:
				continue
			draw_line(start,end,Color("713c28"),18,true)
			draw_line(start+Vector2(0,6),end+Vector2(0,6),Color("c68a50"),6,true)
			draw_line(start,end,Color("492c21"),4,true)
			if watered>0:
				draw_line(start,start+A*watered,Color("56332b"),17,true)
				draw_line(start,start+A*watered,Color("357e80" if stage==2 else "393338"),6,true)
				if stage==2:
					for k in 6:
						var point = start+A*fmod(k*.16+clock*.22,1.)*watered
						draw_line(point,point+Vector2(9,-4),Color("95e3db"),2,true)
			if stage in [1,2]:
				for j in 17:
					if stage==1 and j/17.>=progress:
						break
					var q = start+A*((j+.1)/17.)
					draw_line(q,q+Vector2(19,-8),Color("dec06c"),4,true)
					draw_circle(q+Vector2(9,-4),2,Color("76892c"))
	if stage in [3,4]:
		for i in 20:
			for j in range(24,-1,-1):
				if j/25.<cut:
					continue
				var pos = O+B*((i+.5)/20.)+A*((j+.5)/25.)
				var growth = 1. if stage==4 else .18+smoothstep(.0,.92,progress)*.82
				var h = growth*(58+7*sin(i*45+j*37))
				var w = 43*sqrt(growth)
				pos.x += sin(clock*2.+i*.5+j*.33)*1.4
				draw_texture_rect(CANE,Rect2(pos.x-w*.5,pos.y-h*.93,w,h),false,Color.from_hsv(.13,.21 if growth>.86 else .02,.86+.13*sin(i*12+j)))
	if stage==2:
		draw_line(O+B*.5+Vector2(-38,10),O+B*.5,Color("439594"),12)
		draw_line(O,O+B,Color("498e86"),7)
	var distance = 265.
	if stage==5:
		distance = lerpf(265.,road.get_baked_length()-28,smoothstep(0.,1.,progress))
	if stage in [6,7]:
		distance = road.get_baked_length()-28
	spin = distance*1.25
	var amount = cut if stage==4 else float(stage in [5,6])
	if stage==4:
		for k in 5:
			var t = fmod(clock*1.9+k*.2,1.)
			var q = (O+A*cut+B*.91).lerp(road.sample_baked(distance-82),t)-Vector2(0,78*sin(t*PI)+20)
			draw_line(q,q+Vector2(16,-7),Color("cfbc52"),4,true)
	if distance<680:
		trailer(distance-82,amount)
		tractor(distance)
	else:
		tractor(distance)
		trailer(distance-82,amount)
	var worker = Vector2(466,477)
	if stage in [0,1] and progress>0:
		worker = O+A*progress+B*.99
	elif stage==4:
		worker = O+A*cut+B*.97
	elif stage in [5,6,7]:
		worker = Vector2(969,210)
	person(worker)

func person(q):
	draw_line(q,q+Vector2(19,3),Color("42291566"),7)
	for sign in [-1,1]:
		var foot = q+Vector2(sign*(4+sin(clock*12.)*int(progress>0)*3),0)
		draw_line(foot,q-Vector2(0,15),Color("243c49"),5,true)
		draw_circle(foot,3,Color("372820"))
	draw_line(q-Vector2(0,11),q-Vector2(0,26),Color("ed822f"),12,true)
	draw_line(q+Vector2(-6,-18),q+Vector2(6,-18),Color("ffe483"),3)
	draw_circle(q-Vector2(0,29),5,Color("91502c"))
	draw_line(q+Vector2(-9,-32),q+Vector2(9,-32),Color("f4c769"),4,true)
	draw_circle(q-Vector2(0,34),6,Color("ffe7a0"))
	draw_line(q+Vector2(5,-23),q+Vector2(11,-15+sin(clock*6)*3),Color("ac6036"),4,true)

func orient(distance):
	base = road.sample_baked(distance)
	var v = road.sample_baked(distance+3)-road.sample_baked(distance-3)
	var angle = Vector2(v.x,v.y*2).angle()
	forward = Vector2(cos(angle),sin(angle)*.5)
	side = Vector2(-sin(angle),cos(angle)*.5)
	draw_line(base-forward*38+Vector2(6,0),base+forward*38+Vector2(6,0),Color("48281a66"),24,true)

func pt(x,y,z):
	return base+forward*x+side*y-Vector2(0,z)

func block(x,y,z,w,b,h,c):
	var points = [pt(x,y,z),pt(x+w,y,z),pt(x+w,y+b,z),pt(x,y+b,z)]
	var roof = []
	for i in 4:
		roof.append(points[i]-Vector2(0,h))
	for i in 4:
		var j = (i+1)%4
		if points[j].x<points[i].x:
			draw_colored_polygon([points[i],points[j],roof[j],roof[i]],Color(c).darkened(.32 if i%2 else .13))
	draw_colored_polygon(roof,Color(c).lightened(.15))

func wheel(x,y,r):
	var center = pt(x,y,r)
	var outer = center+side*sign(y)*6
	for k in 7:
		var ring = []
		for i in 24:
			var t = TAU*i/24.
			ring.append(center.lerp(outer,k/6.)+forward*r*cos(t)+Vector2(0,r*sin(t)))
		draw_colored_polygon(ring,Color("262932" if k<6 else "151e24"))
	for i in 12:
		var t = spin/r+i*PI/6
		var offset = forward*r*cos(t)+Vector2(0,r*sin(t))
		if sin(t)<0:
			draw_line(center+offset,outer+offset,Color("53504a"),2,true)
		draw_line(outer+offset*.72,outer+offset*.96,Color("444447"),2,true)
		draw_line(outer,outer+offset*.46,Color("ffb33f"),4,true)
	draw_circle(outer,2.7,Color("57331a"))

func tractor(d):
	orient(d)
	var near = 15 if side.y>0 else -15
	wheel(-18,-near,16)
	wheel(23,-near,11)
	block(-33,-12,10,68,24,9,"303f42")
	block(0,-12,18,35,24,14,"df4425")
	block(-30,-15,21,32,30,6,"e85327")
	block(-27,-13,27,26,26,23,"37717c")
	for i in [-27,-3]:
		for j in [-13,11]:
			block(i,j,26,2,2,25,"283638")
	block(-31,-16,50,34,32,4,"fff1bd")
	block(12,5,31,3,3,19,"26353b")
	for i in 5:
		block(18+i*3,-12.5,22,1.5,25,7,"552b23")
	for j in [-10,6]:
		block(35,j,26,2,5,4,"fff4b6")
	wheel(-18,near,16)
	wheel(23,near,11)

func trailer(d,amount):
	orient(d)
	var near = 17 if side.y>0 else -17
	block(25,-2,10,30,4,4,"394742")
	for x in [-16,10]:
		wheel(x,-near,10)
	block(-36,-17,13,72,34,16,"1c8082")
	for i in 7:
		block(-36+i*11,-18,13,2,36,17,"59abaa")
	block(-37,-18,29,74,36,2,"e6b658")
	for i in int(amount*40):
		var y = (i%8)*4-14
		var z = 32+floor(i/8.)*3
		draw_line(pt(-34,y,z),pt(33,y,z+sin(i)*3),Color("e2be59" if i%2 else "a0a832"),3,true)
	for x in [-16,10]:
		wheel(x,near,10)
