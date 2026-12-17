extends PanelContainer
const Rules = preload("res://monument.gd")
var ui
var app
var sim
var col
var controls := {}
var plan:Dictionary
var placed := false
var confirm := false
var view:SubViewport
var scene
var camera:Camera3D
var turn := 0
var stamp := ""
var drag := 0.

func setup(owner_ui):
	ui = owner_ui
	app = ui.app
	sim = app.sim
	add_theme_stylebox_override("panel",ui.wood("hall",16))
	position = Vector2(18,26)
	placed = not sim.s.monument.is_empty()
	plan = sim.s.monument.duplicate(true) if placed else ui.design
	turn = plan.get("turn",app.stage.turn)
	view = SubViewport.new()
	view.size = Vector2i(396,492)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	view.msaa_3d = Viewport.MSAA_2X
	add_child(view)
	scene = preload("res://idol.gd").new()
	scene.grain = app.stage.idol.grain
	view.add_child(scene)
	camera = Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("d4e5ff")
	camera.environment.ambient_light_energy = .66
	var sun := DirectionalLight3D.new()
	view.add_child(sun)
	sun.rotation_degrees = Vector3(-42,-32,0)
	sun.light_energy = 1.7
	sun.light_color = Color("fff3dc")
	refresh()

func t(key:String,params:={})->String:
	return ui.t("mon."+key,params)

func btn(parent,key:String,text:String,call:Callable,width:=0,active:=false):
	var node = ui.button(parent,text,call,active,width,14)
	node.custom_minimum_size.y = 31
	controls[key] = node
	return node

func refresh():
	if col:
		remove_child(col)
		col.queue_free()
	controls.clear()
	col = ui.stack(self,false,7)
	var row = ui.stack(col,true,6)
	ui.icon(row,"seal",26)
	ui.left(ui.heading(row,t("title"),22,ui.HONEY))
	ui.spacer(row)
	btn(row,"close","×",ui.back,34)
	ui.rule(col)
	row = ui.stack(col,true,9)
	var left = ui.stack(row,false,3)
	var picture := TextureRect.new()
	left.add_child(picture)
	picture.custom_minimum_size = Vector2(175,213)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture = view.get_texture()
	picture.mouse_default_cursor_shape = CURSOR_HSIZE
	picture.gui_input.connect(spin)
	var arrows = ui.stack(left,true,6)
	btn(arrows,"left","‹  Q",rotate_view.bind(-1),75)
	btn(arrows,"right","E  ›",rotate_view.bind(1),75)
	var right = ui.stack(row,false,4)
	ui.caps(right,t("parts"),12,ui.HONEY)
	for i in range(plan.parts.size()-1,-1,-1):
		var line = ui.stack(right,true,4)
		if placed:
			ui.label(line,("✓  " if i<plan.done else "·  ")+t(plan.parts[i]),15,ui.MINT if i<plan.done else ui.CREAM).custom_minimum_size = Vector2(209,28)
		else:
			btn(line,"prev"+str(i),"‹",cycle.bind(i,-1),33)
			ui.label(line,t(plan.parts[i]),15).custom_minimum_size.x = 134
			btn(line,"next"+str(i),"›",cycle.bind(i,1),33)
	if not placed:
		var tools = ui.stack(right,true,5)
		btn(tools,"less","−",alter.bind(-1),48).disabled = plan.parts.size()<=3
		ui.label(tools,t("level"),14,ui.HONEY)
		btn(tools,"more","+",alter.bind(1),48).disabled = plan.parts.size()>=Rules.MAX
	ui.rule(col)
	if not placed:
		row = ui.stack(col,true,6)
		for id in Rules.VOWS:
			btn(row,id,t(id+".title"),vow.bind(id),196,plan.vow==id)
	else:
		ui.heading(col,t(plan.vow+".title"),19,ui.HONEY)
	ui.paragraph(col,t(plan.vow+".tip"),398,15,ui.MINT if plan.vow=="haven" else ui.DANGER)
	if not placed:
		var price := Rules.cost(plan)
		ui.label(col,t("price",{n=price,v=int(sim.s.wood)}),15,ui.HONEY)
		var ready:bool = sim.s.life.meals>0
		if not ready or price>sim.s.wood:
			ui.paragraph(col,t("lock" if not ready else "short"),398,14)
		btn(col,"start",t("choose"),place,0,true).disabled = app.net.guest or not ready or price>sim.s.wood
	else:
		var progress = t("progress",{n=plan.done,v=plan.parts.size()})
		if plan.done==plan.parts.size():
			progress = t("daily",{n=maxi(0,ceili(plan.next-sim.s.time))})
		elif plan.builder>=0:
			progress += "    ·    "+app.book.names[plan.builder]
		ui.label(col,progress,15,ui.HONEY)
		if plan.done<plan.parts.size():
			ui.paragraph(col,t("workers"),398,14)
		row = ui.stack(col,true,6)
		btn(row,"visit",t("visit"),visit,150)
		btn(row,"remove",t("sure" if confirm else "remove",{n=Rules.cost(plan)/2}),demolish,242,confirm).disabled = app.net.guest
	scene.display(plan,plan.parts.size())
	camera.size = maxf(4.05,scene.height+1.25)
	camera.position = Vector3(3.2,scene.height*.5+3.,8.)
	camera.look_at(Vector3.UP*scene.height*.5)
	rotate_view(0)
	reset_size()
	scale = Vector2.ONE*minf(1.,(ui.overlay.size.y-50.)/maxf(1.,size.y))

func spin(event):
	if event is InputEventMouseButton and event.pressed:
		drag = 0.
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		drag += event.relative.x
		if absf(drag)>14.:
			rotate_view(signi(int(drag)))
			drag = 0.

func rotate_view(dir:int):
	turn = wrapi(turn+dir,0,16)
	scene.rotation.y = turn*TAU/16.
	view.render_target_update_mode = SubViewport.UPDATE_ONCE

func cycle(i:int,dir:int):
	var options = Rules.choices(i,plan.parts.size())
	plan.parts[i] = options[wrapi(options.find(plan.parts[i])+dir,0,options.size())]
	refresh()

func alter(delta:int):
	var parts = plan.parts
	if delta>0 and parts.size()<Rules.MAX:
		parts.insert(parts.size()-1,"drum")
	elif delta<0 and parts.size()>3:
		parts.remove_at(parts.size()-2)
	refresh()

func vow(id:String):
	plan.vow = id
	refresh()

func place():
	app.equip("core:hand")
	app.stage.turn = turn
	app.stage.draft = plan.duplicate(true)

func visit():
	app.stage.focus_id = -1
	app.tracking = false
	app.stage.aim = plan.p
	app.stage.distance = 19.
	app.stage.pitch = .89
	ui.back()

func demolish():
	if not confirm:
		confirm = true
		refresh()
		return
	var code = sim.act(app.actor,"mon.remove",Vector2.ZERO)
	if code=="":
		ui.design = {vow=plan.vow,parts=plan.parts.duplicate()}
		ui.show_page("monument")
	else:
		ui.flash(ui.t(code))

func _process(_delta):
	if not app.net.peer:
		return
	var next := str([sim.s.monument.get("done",-1),sim.s.monument.get("p"),int(sim.s.wood),sim.s.life.meals])
	if next!=stamp:
		stamp = next
		placed = not sim.s.monument.is_empty()
		plan = sim.s.monument.duplicate(true) if placed else ui.design
		refresh()
