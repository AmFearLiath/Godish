extends Control

var app
var ui

func setup(owner_ui):
	ui = owner_ui
	app = ui.app
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _process(_dt):
	if visible or app.wood_guide or app.held>=0:
		visible = app.tool=="core:hand" and (app.wood_guide or (app.held>=0 and app.sim.item(app.held).get("kind") in ["wood","relic"]))
		if visible:
			queue_redraw()

func point(p:Vector2,lift:=.12)->Vector2:
	return get_global_transform().affine_inverse()*app.stage.camera.unproject_position(app.sim.land.world(p)+Vector3.UP*lift)

func tag(at:Vector2,key:String):
	var font = ui.body
	var word = ui.t(key)
	var origin:Vector2 = at-Vector2(font.get_string_size(word,0,-1,16).x*.5,0)
	draw_string_outline(font,origin,word,0,-1,16,6,Color("11181c"))
	draw_string(font,origin,word,0,-1,16,Color("ffe2aa"))

func _draw():
	if not app.wood_guide and app.held<0:
		return
	var camera = app.stage.camera
	var land = app.sim.land
	if camera.is_position_behind(land.world(Vector2.ZERO)):
		return
	var gold := Color("ffcb73")
	var ring := PackedVector2Array()
	for i in 65:
		var p := Vector2.RIGHT.rotated(i*TAU/64)*1.97
		if camera.is_position_behind(land.world(p)):
			return
		ring.append(point(p))
	draw_polyline(ring,Color("140e08ba"),5.,true)
	draw_polyline(ring,gold,2.,true)
	var centre := point(Vector2.ZERO)
	tag(centre+Vector2(0,6),"wood.zone")
	if app.held>=0 and app.sim.item(app.held).get("kind")=="wood":
		for b in app.sim.s.houses:
			if b.plan!="core:yard" or b.progress<1. or camera.is_position_behind(land.world(b.p)):
				continue
			var yard := point(b.p,1.4)
			draw_arc(yard,21,0,TAU,40,Color("140e08ba"),5.,true)
			draw_arc(yard,21,0,TAU,40,Color("a7ffcf"),2.,true)
			tag(yard-Vector2(0,27),"core:yard")
	if app.held>=0 or not app.wood_guide:
		return
	var x = app.sim.bundle()
	if not x or camera.is_position_behind(land.world(x.p)):
		return
	var a := point(x.p,.4)
	draw_arc(a,24,0,TAU,40,Color("131714aa"),5.,true)
	draw_arc(a,24,0,TAU,40,Color("a7ffcf"),2.,true)
	tag(a-Vector2(0,34),"wood.grab")
	if a.distance_to(centre)>135:
		var v := a.direction_to(centre)
		var b := centre-v*79.
		draw_dashed_line(a+v*27,b,gold,2.,7.)
		for side in [-1,1]:
			draw_line(b,b-v.rotated(.57*side)*12.,gold,2.,true)
