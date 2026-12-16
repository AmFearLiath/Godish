extends Button

# A square of the cutaway. Only exposed seams betray what may be inside.
var exposed := false
var dug := false
var kind := ""
var index := 0
var alarm := false

func _draw():
	var r := RandomNumberGenerator.new()
	r.seed = index+73
	var c := size*.5
	var ink := Color("0d171a")
	var edge := Color("d9b677") if exposed else Color("506060")
	var base := Color("48545a") if exposed else Color("263338")
	if dug:
		base = Color("1c3938")
	if alarm:
		base = Color("682d20")
	if not disabled and (is_hovered() or has_focus()):
		base = base.lightened(.19)
		edge = Color("ffedac")
	draw_rect(Rect2(Vector2.ZERO,size),base)
	for j in 17:
		var p := Vector2(r.randf()*size.x,r.randf()*size.y)
		draw_line(p,p+Vector2(-1,1)*minf(4.,minf(p.x,size.y-p.y)),Color("fcdfb322"),1.)
	draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),edge,false,1.)
	if not exposed and not dug:
		for j in 3:
			var p := c+Vector2(r.randf_range(-18,10),r.randf_range(-9,9))
			draw_line(p,p+Vector2(7,-3),ink,1.5,true)
		return
	var tint := Color("9cd8be") if dug else Color("eed59c")
	if kind=="nest" and (not dug or alarm):
		for dir in [-1,1]:
			var a := c+Vector2(dir*5,1)
			draw_line(a,a+Vector2(dir*7,-4),Color("ff9767"),3.,true)
			draw_line(a+Vector2(0,6),a+Vector2(dir*4,11),Color("e88058"),1.5,true)
	elif kind=="bell":
		draw_arc(c+Vector2(0,1),9,PI,TAU,16,Color("ffd389"),2.5,true)
		draw_line(c+Vector2(0,-12),c+Vector2(0,-8),tint,3.)
		for dir in [-1,1]:
			draw_line(c+Vector2(9*dir,0),c+Vector2(12*dir,6),tint,2.,true)
		draw_line(c+Vector2(-13,6),c+Vector2(13,6),tint,2.)
		draw_circle(c+Vector2(0,10),2.4,tint)
	elif kind=="gate":
		draw_arc(c+Vector2(0,4),11,PI,TAU,16,tint,3.,true)
		for dir in [-1,1]:
			draw_line(c+Vector2(dir*11,4),c+Vector2(dir*11,11),tint,3.)
	elif kind=="cache":
		draw_rect(Rect2(c-Vector2(12,7),Vector2(24,15)),tint,false,2.)
		draw_line(c+Vector2(-10,-2),c+Vector2(10,-2),tint,2.)
		draw_circle(c,2,Color("ffbd60"))
	elif dug:
		draw_line(c-Vector2(5,-1),c+Vector2(0,5),tint,2.,true)
		draw_line(c+Vector2(0,5),c+Vector2(9,-5),tint,2.,true)
	else:
		var pts := PackedVector2Array([c+Vector2(-12,5),c+Vector2(-7,-6),c+Vector2(3,-10),c+Vector2(12,2),c+Vector2(9,8),c+Vector2(-12,5)])
		draw_colored_polygon(pts.slice(0,5),ink)
		draw_polyline(pts,tint,1.5,true)
		draw_line(pts[1],c+Vector2(3,0),tint,1.,true)
		draw_line(pts[4],c+Vector2(3,0),tint,1.,true)
