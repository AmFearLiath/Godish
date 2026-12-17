extends Control

var paint := -1
var swatches := {}
var keys:Label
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
var showing_throw := false
var showing_sites := false


func setup(parent):
	hud = parent
	ui = hud.ui
	app = ui.app
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	keys = ui.left(ui.label(self,"",15,ui.CREAM))
	keys.mouse_filter = MOUSE_FILTER_IGNORE
	keys.add_theme_constant_override("outline_size",6)
	keys.add_theme_color_override("font_outline_color",Color("09110ffc"))
	keys.add_theme_constant_override("line_spacing",4)

func explain():
	var lines := PackedStringArray()
	match mode:
		"hand":
			if app.stage.draft:
				lines.append(ui.t("mon.place"))
				lines.append(ui.t("site.turn"))
			elif not app.net.guest and not app.wood_guide:
				if app.assign_role!="":
					lines.append(ui.t("town.map."+app.assign_role,{name=app.book.names[ui.person]}))
				elif app.sim.settlers.held>=0:
					lines.append(ui.t("town.hold"))
				elif app.stage.resident>=0:
					lines.append(ui.t("town.drag"))
				elif "core:harvest" in app.sim.s.players.host.known:
					lines.append(ui.t("town.short"))
		"land":
			if paint>=0:
				lines.append(ui.t("ground.tip"))
			elif app.terrain_mode:
				lines.append(ui.t("site.terrain"))
				lines.append(ui.t("site.smooth"))
				if "core:grade" in app.sim.s.players[app.actor].known:
					lines.append(ui.t("site.alt"))
			else:
				lines.append(ui.t(key+".tip"))
			if not app.net.guest:
				lines.append(ui.t("site.undo"))
		"build":
			lines.append(ui.t("site.turn"))
			lines.append(ui.t("site.place"))
		"road":
			for id in ["site.road","site.edit","site.end"]:
				lines.append(ui.t(id))
		"wild":
			if key in app.sim.wild.BRUSH:
				lines.append(ui.t("site.paint"))
				lines.append(ui.t("site.size"))
			else:
				lines.append(ui.t({"core:liftwild":"site.drag","core:harvest":"site.harvest","core:erasewild":"site.remove"}[key]))
	if app.stage.spirit.active:
		lines.append(ui.t("site.flight"))
		if mode not in ["land","road"]:
			lines.append(ui.t("site.air"))
	keys.visible = lines.size()>0 and hud.bar.current==""
	var next := "\n".join(lines)
	if keys.text!=next:
		keys.text = next
		keys.reset_size()
	keys.position = Vector2(22,size.y-keys.size.y-172)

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

func toggle_paint():
	if app.net.guest:
		return
	var desired := -1 if paint>=0 else 1
	if app.tool!="core:up":
		app.choose("core:up")
	if app.tool!="core:up":
		return
	paint = desired
	key = ""
	select()
	app.ui.update()

func choose_surface(id:int):
	paint = id
	for i in swatches:
		swatches[i].set_pressed_no_signal(i==id)
		ui.highlight(swatches[i],i==id)
	app.ui.update()

func palette(row):
	var grid := GridContainer.new()
	grid.columns = 2
	row.add_child(grid)
	for id in app.sim.ground.COLORS.size():
		var tile = ui.button(grid,"   "+ui.t("ground."+str(id)),choose_surface.bind(id),id==paint,119,14)
		tile.custom_minimum_size.y = 34
		tile.focus_mode = FOCUS_NONE
		tile.toggle_mode = true
		tile.button_pressed = id==paint
		var chip := ColorRect.new()
		tile.add_child(chip)
		chip.position = Vector2(9,11)
		chip.size = Vector2(10,12)
		chip.color = Color(app.sim.ground.COLORS[id])
		chip.mouse_filter = MOUSE_FILTER_IGNORE
		swatches[id] = tile
	slider(row,"radius",.5,app.sim.brush_limit(),.1,radius)
	var line = ui.stack(row,true,4)
	ui.button(line,ui.t("ground.back")+"  T",toggle_paint,false,124,14).focus_mode = FOCUS_NONE
	for redo in [false,true]:
		ui.tile(line,"next" if redo else "back","",undo.bind(redo),40,36,19).focus_mode = FOCUS_NONE

func select():
	if key==app.tool:
		return
	reset()
	if key!="":
		paint = -1
	swatches.clear()
	key = app.tool
	var a = app.book.actions[key]
	mode = a.type
	if panel:
		panel.hide()
		panel.queue_free()
		panel = null
	controls.clear()
	if mode not in ["land","road","build"] and key not in app.sim.wild.BRUSH:
		return
	panel = ui.panel(self,9)
	panel.mouse_filter = MOUSE_FILTER_STOP
	panel.mouse_force_pass_scroll_events = false
	var row = ui.stack(panel,mode!="road" and paint<0,7)
	if paint>=0:
		palette(row)
	elif mode=="wild":
		radius = a.radius
		slider(row,"radius",.4,6.,.1,radius)
	elif mode=="build":
		for side in [-1,1]:
			var b = ui.tile(row,"back" if side<0 else "next","Q" if side<0 else "E",app.rotate_site.bind(side),63,35,19,15)
			b.tooltip_text = ui.t("site.turn")
			b.focus_mode = FOCUS_NONE
		ui.tile(row,"book","B",ui.build_catalogue,65,35,21,15)
	elif mode=="land":
		radius = a.radius
		strength = 1.
		slider(row,"radius",.5,app.sim.brush_limit(),.1,radius)
		slider(row,"strength",.05,2.,.05,strength)
		if app.terrain_mode and not app.net.guest:
			controls.paint = ui.button(row,ui.t("ground")+"  T",toggle_paint,false,92,14)
			controls.paint.focus_mode = FOCUS_NONE
		if app.terrain_mode:
			for id in ["core:grade","core:terrace","core:bank"]:
				if id in app.sim.s.players[app.actor].known:
					var pick = ui.tile(row,id,"",ui.use.bind(id),38,38,23,14)
					pick.tooltip_text = ui.instructions(id)
					pick.focus_mode = FOCUS_NONE
		if "grade" in a.effects:
			slider(row,"height",-2.,7.,.05,height)
			panel.tooltip_text = ui.t("road.sample")
		if not app.net.guest:
			for redo in [false,true]:
				var b = ui.tile(row,"next" if redo else "back","",undo.bind(redo),38,38,19)
				b.tooltip_text = ui.t("road.redo" if redo else "undo")
				b.focus_mode = FOCUS_NONE
	else:
		for plan in ["core:trail","core:paved"]:
			var b = ui.tile(row,plan,ui.t(plan),ui.use.bind(plan),205,39,22,15)
			b.set_active(key==plan)
			b.set_locked(ui.unavailable(plan)!="")
			b.tooltip_text = ui.instructions(plan)
		ui.rule(row)
		hint = ui.paragraph(row,"",205,14,ui.HONEY)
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
	var ok = app.sim.ground.restore(redo) if paint>=0 else app.sim.restore_ground(app.actor,redo)
	if not ok:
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
	explain()
	if not panel:
		return
	if mode=="land" and controls.has("radius"):
		controls.radius.max_value = app.sim.brush_limit()
	panel.visible = hud.bar.current==""
	hud.active.position.y = size.y-108-(64 if panel.visible else 0)
	if mode=="road":
		var valid := not line.is_empty()
		hint.text = ui.t("road.begin" if points.is_empty() else ("road.blocked" if not valid and complete else ("road.edit" if complete else "road.end")))
		apply_button.visible = complete
		apply_button.disabled = not valid
		delete_button.visible = complete and editing>=0
		extend_button.visible = complete and points.size()<app.sim.roads.MAX_POINTS
	panel.reset_size()
	if paint>=0:
		for id in swatches:
			var b = swatches[id]
			b.disabled = not app.sim.ground.unlocked(app.sim,id)
			b.tooltip_text = ui.t("craft.first" if id<10 else "town.begin") if b.disabled else ui.t("ground."+str(id))
	if mode=="road" or paint>=0:
		panel.position = Vector2(16,maxf(125.,(size.y-panel.size.y)*.45))
		hud.active.position.y = size.y-108
	else:
		panel.position = Vector2(roundf((size.x-panel.size.x)*.5),size.y-80-panel.size.y)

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
	var carrying:bool = app.sim.settlers.held>=0
	if not panel and target<0 and frontier<0 and not carrying and not showing_throw and not showing_sites and app.assign_role=="":
		return
	showing_throw = carrying
	showing_sites = app.assign_role!=""
	frontier = target
	if mode=="road":
		preview()
	queue_redraw()

func draw_relief():
	var land = app.sim.land
	var p:Vector2 = app.stage.point
	var live = app.terrain_brush()
	var plane = (app.plane_height if app.painting else clampf(land.height(p),-2.,7.)) if app.terrain_mode else height
	var parameters := [p,live,radius,strength,plane,land.revision,app.sim.s.houses.size()]
	if samples_at!=parameters:
		samples_at = parameters
		var a = app.book.actions[live]
		var power:float = a.power*strength*(-1. if "sink" in a.effects else 1.)
		relief = land.plan(p,radius,power,"level" in a.effects,app.sim.sites(),plane if "grade" in a.effects else INF,"terrace" in a.effects,"bank" in a.effects)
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

func draw_throw():
	var start = app.stage.point
	var end = app.throw_target()
	if behind(end):
		return
	var tint:Color = Color("7de0fc") if app.sim.land.height(end)<.12 else ui.HONEY
	if end.distance_to(start)>.35:
		for i in range(1,10):
			var q:Vector2 = start.lerp(end,i*.1)
			if not behind(q):
				draw_circle(project(q),2.,tint,true,-1,true)
	draw_arc(project(end),13.,0.,TAU,32,tint,2.,true)

func _draw():
	if showing_sites and app.assign_role!="":
		var sim = app.sim
		for b in sim.s.houses:
			if not sim.settlers.opening(sim.s,b,app.assign_role,ui.person) or behind(b.p):
				continue
			var target = sim.land.world(b.p)+Vector3.UP*1.4
			var center = get_global_transform().affine_inverse()*app.stage.camera.unproject_position(target)
			draw_arc(center,22.,0.,TAU,36,Color("181006cc"),5.,true)
			draw_arc(center,22.,0.,TAU,36,ui.HONEY,2.,true)
			draw_circle(center,4.,ui.HONEY,true,-1,true)
		return
	if showing_throw and app.stage.valid:
		draw_throw()
		return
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
		if paint<0:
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
