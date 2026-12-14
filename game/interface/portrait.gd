extends SubViewportContainer

var pivot := Node3D.new()
var clock := 0.
var actor := false
var animated := true

func setup(ui,asset:String,resident:=-1):
	add_child(preload("res://interface/engraving.gd").new())
	actor = resident>=0
	animated = ui.prefs.motion
	custom_minimum_size = Vector2(358,190 if actor else 172)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.handle_input_locally = false
	add_child(view)
	view.add_child(pivot)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color.TRANSPARENT
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("cedcdf")
	camera.environment.ambient_light_energy = .66
	camera.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	camera.position = Vector3(0,1.3 if actor else 4.8,14)
	camera.look_at(Vector3.ZERO)
	for side in [1,-1]:
		var key := DirectionalLight3D.new()
		view.add_child(key)
		key.rotation_degrees = Vector3(-30,34 if side==1 else -134,0)
		key.light_color = Color("ffdfaa") if side==1 else Color("acd9e4")
		key.light_energy = 2.25 if side==1 else 2.85
	if actor:
		var puppet = ui.app.stage.puppet(resident)
		puppet.reparent(pivot,false)
		puppet.position.y = -1.49
		camera.size = 1.53
	else:
		var model = ui.app.stage.model(asset,pivot)
		var bounds:AABB = model.get_aabb()
		model.position = -bounds.get_center()
		camera.size = maxf(bounds.size.y+.32*bounds.size.z,maxf(bounds.size.x,bounds.size.z)*.85)*1.14
	pivot.rotation.y = -.36 if actor else -.59
	set_process(animated)
	if not animated:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(dt):
	clock += dt
	pivot.rotation.y = -.36+.29*sin(clock*.65) if actor else -.59+clock*.29
