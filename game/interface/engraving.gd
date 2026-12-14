extends Control

# A compass engraved behind portraits and building models.
func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	show_behind_parent = true
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _draw():
	var centre := size*.5
	var radius := size.y*.44
	var gold := Color("efc07d7c")
	for i in 25:
		draw_circle(centre,radius*1.1*(1.-i*.036),Color("e3984504"))
	for r in [radius,radius+4,radius-13]:
		draw_arc(centre,r,0.,TAU,100,Color("d9a96669"),.75,true)
	for j in 48:
		var d := Vector2.RIGHT.rotated(TAU*j/48.)
		draw_line(centre+d*(radius-1),centre+d*(radius-(11 if j%3==0 else 4)),gold,1,true)
	for side in [-1,1]:
		var a := centre+Vector2(side*(radius+5),0)
		var b := centre+Vector2(side*(size.x*.5-10),0)
		draw_line(a,b,Color("d9a96673"),1.,true)
		for index in 3:
			var point := a+Vector2(side*(14+index*11),0)
			draw_polyline(PackedVector2Array([point+Vector2(-6,0),point+Vector2(0,-4),point+Vector2(6,0),point+Vector2(0,4),point+Vector2(-6,0)]),gold,1.,true)
