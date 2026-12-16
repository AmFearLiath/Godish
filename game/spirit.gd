extends Node3D
# Project the spirit through the live pointer, including during captured camera movement.
var active := false
var speed := 5.
var velocity := Vector3.ZERO
var position_goal := Vector3.ZERO
var heading := 0.
var tilt := .1
var next_call := 0.
var lamp := OmniLight3D.new()
var sparks := CPUParticles3D.new()
var material := StandardMaterial3D.new()

func setup(stage):
	hide()
	add_child(lamp)
	lamp.omni_range = 4.5
	lamp.light_energy = 2.
	lamp.position.z = -.5
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission_energy_multiplier = 3.1
	var gem := SphereMesh.new()
	gem.radius = .004
	gem.height = .009
	gem.radial_segments = 6
	gem.rings = 3
	gem.material = material
	add_child(sparks)
	sparks.mesh = gem
	sparks.amount = 43
	sparks.lifetime = .65
	sparks.initial_velocity_min = .035
	sparks.initial_velocity_max = .24
	sparks.gravity = Vector3.UP*.21
	sparks.spread = 180.
	sparks.emitting = false
	for i in 2:
		var arc := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = .039+i*.011
		torus.outer_radius = torus.inner_radius+.0018
		torus.rings = 40
		torus.ring_segments = 6
		torus.material = material
		arc.mesh = torus
		add_child(arc)
	var core = stage.model("eye",self)
	core.scale = Vector3.ONE*.083

func stop(stage):
	if active:
		stage.aim = Vector2(position_goal.x,position_goal.z)
		stage.pitch = .62
		stage.distance = maxf(10.,stage.distance)
	active = false
	sparks.emitting = false
	hide()

func enter(stage):
	active = true
	stage.focus_id = -1
	velocity = Vector3.ZERO
	heading = stage.yaw
	tilt = .1
	next_call = 0.
	var at:Vector2 = stage.aim+Vector2(sin(heading),cos(heading))*4.
	position_goal = Vector3(at.x,maxf(stage.land.height(at),0.)+1.94,at.y)
	sparks.emitting = true
	sparks.restart()
	show()

func move(app,motion:Vector2,lift:float,dt:float):
	var stage = app.stage
	var cam = stage.camera
	tilt = clampf(tilt,-1.47,1.47)
	var axes := Basis.from_euler(Vector3(-tilt,heading,0))
	var input := axes.x*motion.x+axes.z*motion.y+Vector3.UP*lift
	velocity = velocity.lerp(input.limit_length()*speed,1.-exp(-dt*8.))
	position_goal += velocity*minf(dt,.1)
	var flat := Vector2(position_goal.x,position_goal.z).limit_length(48.)
	for b in app.sim.s.houses:
		if position_goal.y<stage.land.height(b.p)+3.9*b.progress and flat.distance_to(b.p)<1.52:
			var dir:Vector2 = (flat-b.p).normalized()
			flat = b.p+(Vector2.DOWN if dir==Vector2.ZERO else dir)*1.52
	position_goal = Vector3(flat.x,clampf(position_goal.y,maxf(stage.land.height(flat),0.)+.65,32.),flat.y)
	var blend := 1.-exp(-dt*9.)
	cam.position = cam.position.lerp(position_goal,blend)
	var here := Vector2(cam.position.x,cam.position.z)
	var floor_y:float = maxf(0.,stage.land.height(here))
	cam.position.y = maxf(cam.position.y,floor_y+.55)
	cam.basis = cam.basis.slerp(axes,blend).orthonormalized()
	cam.fov = lerpf(cam.fov,66.,blend)
	cam.attributes.dof_blur_far_enabled = false
	stage.yaw = heading
	stage.aim = here
	for shader in stage.canopies:
		shader.set_shader_parameter("observer",cam.position)
		shader.set_shader_parameter("focus",cam.position-cam.basis.z*.65)
	var t:float = stage.time
	var pointer = app.cursor_position()
	position = cam.project_position(pointer,.72)
	scale = Vector3.ONE*.65
	basis = cam.basis
	get_child(2).rotation = Vector3(1.1,t*1.6,t*.52)
	get_child(3).rotation = Vector3(t*.92,-t,1.)
	lamp.light_color = stage.lamp.light_color
	material.emission = lamp.light_color
	material.albedo_color = lamp.light_color
	sparks.emitting = app.ui.prefs.motion
	visible = app.ui.overlay.visible and (app.captured or app.get_viewport().gui_get_hovered_control()==null)
	if t>=next_call and cam.position.y-floor_y<3.6 and here.length()<44:
		next_call = t+.55
		if app.net.guest:
			if app.sim.rights.get("hand",false):
				app.net.request("presence",here,-1)
		else:
			app.sim.act(app.actor,"presence",here)
