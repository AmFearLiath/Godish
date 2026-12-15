extends Control

const SCALE = 480./76.
const GOLD = Color("ffc071")
const RED = Color("ff7151")
const RULE = Color("eed9a43c")
const MID = Vector2(240,240)
var app
var atlas_index := -1
signal selected(index:int)
var paper := ColorRect.new()
var last_tick := -1

func setup(game):
	app = game
	custom_minimum_size = MID*2
	mouse_default_cursor_shape = CURSOR_CROSS
	paper.size = MID*2
	paper.mouse_filter = MOUSE_FILTER_IGNORE
	paper.show_behind_parent = true
	paper.material = ShaderMaterial.new()
	paper.material.shader = preload("res://chart.gdshader")
	paper.material.set_shader_parameter("field",app.sim.land.texture)
	add_child(paper)

func _process(_dt):
	var tick := int(app.sim.s.time*10.)
	if tick!=last_tick:
		last_tick = tick
		queue_redraw()

func to_map(p:Vector2)->Vector2:
	return MID+p*SCALE

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==(MOUSE_BUTTON_RIGHT if app.ui.prefs.swap else MOUSE_BUTTON_LEFT):
		accept_event()
		if atlas_index>=0:
			for i in app.sim.coast.SITES.size():
				if to_map(app.sim.coast.SITES[i]).distance_to(event.position)<55.:
					selected.emit(i)
					return
		elif app.sim.s.watch.mode=="active":
			app.plot((event.position-MID)/SCALE)

func mark(p:Vector2,color:Color):
	var centre := to_map(p)
	draw_circle(centre,11,Color("141918d0"),true,-1,true)
	draw_circle(centre,9,color,false,1.3,true)
	draw_colored_polygon(PackedVector2Array([centre+Vector2(0,-6),centre+Vector2(4,0),centre+Vector2(0,6),centre-Vector2(4,0)]),color)

func _draw():
	if not app:
		return
	var sim = app.sim
	var w = sim.s.watch
	draw_rect(Rect2(Vector2.ZERO,MID*2),RULE,false,2)
	for r in [80,160,222]:
		draw_arc(MID,r,0,TAU,160,RULE,1.,true)
	for i in 72:
		var dir := Vector2.RIGHT.rotated(i*TAU/72.)
		draw_line(MID+dir*222,MID+dir*(211 if i%3==0 else 218),RULE,1.,true)
		if i%9==0:
			draw_line(MID,MID+dir*211,RULE,1.,true)
	draw_string(ThemeDB.fallback_font,Vector2(226,15),app.book.t("watch.north"),HORIZONTAL_ALIGNMENT_CENTER,28,14,GOLD)
	for b in sim.s.houses:
		draw_rect(Rect2(to_map(b.p)-Vector2.ONE*3,Vector2.ONE*6),GOLD if b.plan==sim.watch.TOWER else Color("273231"))
	if atlas_index>=0:
		coast_marks(sim)
		return
	if w.mode=="idle":
		return
	var prev := to_map(w.ship)
	for point in w.course:
		draw_line(prev,to_map(point),GOLD,1.6,true)
		prev = to_map(point)
	for p in w.rafts:
		mark(p,RED)
	mark(w.port,GOLD)
	var at := to_map(w.ship)
	var heading := Vector2(sin(w.angle),cos(w.angle))
	var side := heading.orthogonal()
	var hull := PackedVector2Array([at+12*heading,at-8*heading+6*side,at-heading*5,at-8*heading-6*side,at+12*heading])
	draw_polyline(hull,Color("18282b"),3.,true)
	draw_colored_polygon(hull.slice(0,4),Color("fff9e6"))

func coast_marks(sim):
	var c = sim.s.coast
	for i in sim.coast.SITES.size():
		var at := to_map(sim.coast.SITES[i])
		var stroke := GOLD if i==atlas_index else (Color("92d6bc") if c.settled>i else Color("b4b1a3"))
		var d := (at-MID).normalized()
		draw_dashed_line(MID+d*45.,at-d*45.,stroke,.9,5.)
		var extent:float = sim.coast.RADIUS*SCALE
		draw_circle(at,extent,Color(stroke,.1))
		for j in 28:
			var start := j*TAU/28.
			draw_arc(at,extent,start,start+.15,6,stroke,2. if i==atlas_index else 1.,true)
		draw_circle(at,18.,Color("171910"),true,-1,true)
		draw_circle(at,17.,stroke,false,1.8,true)
		draw_string(app.ui.serif,at+Vector2(-16,7),["I","II","III"][i],HORIZONTAL_ALIGNMENT_CENTER,32,20,stroke)
		var below := at+Vector2(0,58 if at.y<240 else -58)
		draw_rect(Rect2(below-Vector2(86,13),Vector2(172,26)),Color("100e0cd9"))
		draw_string(app.ui.body,below+Vector2(-85,6),app.book.t("coast.name"+str(i)),HORIZONTAL_ALIGNMENT_CENTER,170,16,stroke)
