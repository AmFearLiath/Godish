extends Control

var hud
var ui
var app
var panel:PanelContainer
var key := ""
var radius := 2.
var strength := 1.
var height := 1.
var points := PackedVector2Array()
var line := PackedVector2Array()
var drag := -1
var editing := -1
var complete := false
var previous := []
var hint:Label
var cursor := Vector2.ZERO
var apply_button:Button
var extend_button:Button
var delete_button:Button
var controls := {}
var mode := ""
var samples_at := []
var relief := {}
var frontier := -1


func setup(parent):
	hud = parent
	ui = hud.ui
	app = ui.app
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func reset():
	points.clear()
	line.clear()
	previous.clear()
	samples_at.clear()
	relief.clear()
	drag = -1
	editing = -1
	complete = false
	queue_redraw()

func select():
	if key==app.tool:
		return
	reset()
	key = app.tool
	var a = app.book.actions[key]
	mode = a.type
	if panel:
		panel.hide()
		panel.queue_free()
		panel = null
	controls.clear()
	if not mode in ["land","road"]:
		return
	panel = ui.panel(self,9)
	panel.mouse_filter = MOUSE_FILTER_STOP
	panel.mouse_force_pass_scroll_events = false
	var row = ui.stack(panel,true,6)
	if mode=="land":
		radius = a.radius
		strength = 1.
		slider(row,"radius",.5,app.sim.brush_limit(),.1,radius)
		slider(row,"strength",.05,1.,.05,strength)
		if "grade" in a.effects:
			slider(row,"height",-2.,7.,.05,height)
			panel.tooltip_text = ui.t("road.sample")
		if not app.net.guest:
			for redo in [false,true]:
				var b = ui.tile(row,"next" if redo else "back","",undo.bind(redo),38,38,19)
				b.tooltip_text = ui.t("road.redo" if redo else "undo")
				b.focus_mode = FOCUS_NONE
	else:
		hint = ui.label(row,"",15)
		hint.custom_minimum_size.x = 354
		extend_button = ui.button(row,ui.t("road.extend"),extend,false,107,14)
		delete_button = ui.button(row,ui.t("road.remove"),commit.bind(true),false,102,14)
		apply_button = ui.button(row,ui.t("road.finish"),commit.bind(false),true,105,14)
		for b in [extend_button,delete_button,apply_button]:
			b.focus_mode = FOCUS_NONE
	refresh()

func slider(row,id:String,lo:float,hi:float,step:float,value:float):
	var group = ui.stack(row,false,2)
	var caption = ui.label(group,"",14,ui.HONEY)
	var input := HSlider.new()
	group.add_child(input)
	input.custom_minimum_size = Vector2(151,21)
	input.focus_mode = FOCUS_NONE
	input.min_value = lo
	input.max_value = hi
	input.step = step
	input.value = value
	input.value_changed.connect(func(v):
		set(id,v)
		caption.text = ui.t("road.power")+"  %d %%"%roundi(v*100) if id=="strength" else ui.t("road."+id)+"  %.2f m"%v)
	input.value_changed.emit(value)
	controls[id] = input

func undo(redo:bool):
	if not app.sim.restore_ground(app.actor,redo):
		ui.flash(ui.t("empty"))

func options()->Dictionary:
	return {radius=radius,strength=strength,height=height} if mode=="land" else {}

func extend():
	complete = false
	drag = -1

func commit(erase:=false):
	if mode!="road" or not complete or (not erase and line.is_empty()):
		return
	if app.action(points[0],editing,{points=points.duplicate(),erase=erase}):
		reset()

func refresh():
	if not panel:
		return
	if mode=="land" and controls.has("radius"):
		controls.radius.max_value = app.sim.brush_limit()
	panel.visible = hud.bar.current==""
	hud.active.position.y = size.y-140-(64 if panel.visible else 0)
	if mode=="road":
		var valid := not line.is_empty()
		hint.text = ui.t("road.begin" if points.is_empty() else ("road.blocked" if not valid and complete else ("road.edit" if complete else "road.end")))
		apply_button.visible = complete
		apply_button.disabled = not valid
		delete_button.visible = complete and editing>=0
		extend_button.visible = complete and points.size()<app.sim.roads.MAX_POINTS
	panel.reset_size()
	panel.position = Vector2(roundf((size.x-panel.size.x)*.5),size.y-104-panel.size.y)

func behind(p:Vector2)->bool:
	return app.stage.camera.is_position_behind(app.sim.land.world(p))

func project(p:Vector2)->Vector2:
	var pos:Vector3 = app.sim.land.world(p)
	pos.y = maxf(0,pos.y)+.08
	return get_global_transform().affine_inverse()*app.stage.camera.unproject_position(pos)

func snap()->Vector2:
	return app.sim.roads.snap(app.sim,app.stage.point,Input.is_key_pressed(KEY_SPACE))

func click(event)->bool:
	if mode=="land" and event.shift_pressed and controls.has("height"):
		controls.height.value = app.sim.land.height(app.stage.point)
		return true
	if mode!="road":
		return false
	var p := snap()
	if event.ctrl_pressed:
		var old = app.sim.roads.nearest(app.sim,app.stage.point)
		if old:
			points = old.points.duplicate()
			editing = old.id
			complete = true
		else:
			ui.flash(ui.t("empty"))
	elif not complete:
		if points.size()>0 and p==points[-1]:
			return true
		points.append(p)
		complete = points.size()>1 and (not event.shift_pressed or points.size()==app.sim.roads.MAX_POINTS)
	else:
		var mouse:Vector2 = get_global_transform().affine_inverse()*event.position
		for i in points.size():
			if not behind(points[i]) and mouse.distance_to(project(points[i]))<15:
				drag = i
				return true
		if points.size()<app.sim.roads.MAX_POINTS:
			var segment := 1
			var best := INF
			for i in range(1,points.size()):
				var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,points[i-1],points[i]))
				if d<best:
					best = d
					segment = i
			points.insert(segment,p)
			drag = segment
	preview()
	return true

func preview():
	if app.stage.valid:
		cursor = snap()
		if drag>=0:
			points[drag] = cursor
	var samples := points.duplicate()
	if not complete and not samples.is_empty() and cursor!=samples[-1]:
		samples.append(cursor)
	if previous!=[samples,complete,editing,app.sim.land.revision,app.sim.roads.revision]:
		previous = [samples,complete,editing,app.sim.land.revision,app.sim.roads.revision]
		line = app.sim.roads.curve(app.sim.roads.path(app.sim,samples))
		refresh()

func _process(_dt):
	if not is_visible_in_tree():
		return
	var c = app.sim.s.coast
	var target:int = c.settled if c.opened>c.settled and mode in ["hand","build","grove"] and hud.bar.current=="" else -1
	if not panel and target<0 and frontier<0:
		return
	frontier = target
	if mode=="road":
		preview()
	queue_redraw()

func draw_relief():
	var land = app.sim.land
	var p:Vector2 = app.stage.point
	var parameters := [p,key,radius,strength,height,land.revision,app.sim.s.houses.size()]
	if samples_at!=parameters:
		samples_at = parameters
		var a = app.book.actions[key]
		var power:float = a.power*strength*(-1. if "sink" in a.effects else 1.)
		relief = land.plan(p,radius,power,"level" in a.effects,app.sim.s.houses,height if "grade" in a.effects else INF,"terrace" in a.effects,"bank" in a.effects)
	var visible_points := {}
	var transform_back := get_global_transform().affine_inverse()
	var camera = app.stage.camera
	for c in relief:
		var q:Vector2 = land.point(c)
		var target := Vector3(q.x,relief[c],q.y)
		if camera.is_position_behind(target):
			continue
		var pixel:Vector2 = transform_back*camera.unproject_position(target)
		visible_points[c] = pixel
		var tone := Color("71e6c6") if relief[c]>land.sample(c.x,c.y) else Color("ffac73")
		draw_circle(pixel,1.55,tone,true,-1,true)
		tone.a = .5
		for d in [Vector2i.LEFT,Vector2i.UP]:
			if visible_points.has(c+d):
				draw_line(pixel,visible_points[c+d],tone,1.,true)

func draw_frontier():
	# Continue the ground marker across foliage without hiding the building ghost.
	var centre:Vector2 = app.sim.coast.SITES[frontier]
	for i in 64:
		var angle := i*TAU/64.
		var a:Vector2 = centre+Vector2.RIGHT.rotated(angle)*app.sim.coast.RADIUS
		var b:Vector2 = centre+Vector2.RIGHT.rotated(angle+.074)*app.sim.coast.RADIUS
		if behind(a) or behind(b):
			continue
		var start := project(a)
		var end := project(b)
		if end.y>size.y-146 or start.y>size.y-146 or (end.y<200 and end.x>size.x-440):
			continue
		draw_line(start,end,Color("2217128a"),3.2,true)
		draw_line(start,end,Color("ffd07ecc"),1.4,true)

func _draw():
	if frontier>=0:
		draw_frontier()
	if not panel or not panel.visible:
		return
	var tint:Color = ui.HONEY
	if mode=="land" and app.stage.valid:
		var rim := PackedVector2Array()
		for j in 65:
			var q:Vector2 = app.stage.point+Vector2.RIGHT.rotated(j*TAU/64)*radius
			if behind(q):
				if rim.size()>1:
					draw_polyline(rim,tint,1.3,true)
				rim.clear()
			else:
				rim.append(project(q))
		if rim.size()>1:
			draw_polyline(rim,Color("141009ab"),3.,true)
			draw_polyline(rim,tint,1.3,true)
		draw_relief()
	if mode!="road":
		return
	for road in app.sim.s.roads:
		if app.sim.roads.paths.get(road.id,[]).is_empty():
			for anchor in road.points:
				if not behind(anchor):
					draw_arc(project(anchor),12,0,TAU,32,ui.DANGER,3.,true)
	if app.stage.valid and not behind(cursor):
		draw_arc(project(cursor),11,0,TAU,32,tint,2.,true)
	var trail := PackedVector2Array()
	for p in points if line.is_empty() else line:
		if behind(p):
			if trail.size()>=2:
				draw_polyline(trail,ui.DANGER if line.is_empty() else Color("94eaca"),3.,true)
			trail.clear()
			continue
		trail.append(project(p))
	if trail.size()>=2:
		tint = ui.DANGER if line.is_empty() else Color("94eaca")
		draw_polyline(trail,Color("10150ac9"),8.,true)
		draw_polyline(trail,tint,3.,true)
	for p in points:
		if behind(p):
			continue
		draw_circle(project(p),8,ui.INK,true,-1,true)
		draw_circle(project(p),5,ui.HONEY,true,-1,true)
