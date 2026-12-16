extends Node3D

var batches := {}
var shown := {}
var growing := {}
var settling := {}
var revision := -1
var held := -1
var lifted
var started := 0.
var origin := Vector3.ZERO
var fauna = preload("res://fauna.gd").new()

func setup(stage):
	add_child(fauna)
	fauna.setup(stage)
	for key in preload("res://wild.gd").TABLE:
		var node := MultiMeshInstance3D.new()
		add_child(node)
		node.multimesh = MultiMesh.new()
		node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		node.multimesh.mesh = stage.meshes[key]
		batches[key] = node.multimesh

func pose(stage,f,k:float)->Transform3D:
	return Transform3D(Basis(Vector3.UP,f[3]).scaled(Vector3.ONE*f[2]*k),stage.land.world(f[1]))

func settle(stage,id:int):
	settling[id] = {start=stage.time,index=-1}
	revision = -1

func sync_world(stage,sim):
	shown.clear()
	growing.clear()
	revision = sim.s.wild.revision
	var by_type := {}
	for key in batches:
		by_type[key] = []
	var all = sim.wild.objects(sim)
	for id in all:
		var f = all[id]
		if id!=held and sim.wild.visible(sim,f):
			shown[id] = f
			by_type[f[0]].append(id)
	for key in batches:
		var batch = batches[key]
		var ids = by_type[key]
		batch.instance_count = ids.size()
		for j in ids.size():
			var f = shown[ids[j]]
			if settling.has(ids[j]):
				settling[ids[j]].index = j
			if f.size()>4 and f[4]+sim.wild.GROW>sim.s.time:
				growing[ids[j]] = j
			batch.set_instance_transform(j,pose(stage,f,1.))

func advance(stage,sim,dt:float,dirty:bool):
	if dirty or revision!=sim.s.wild.revision:
		sync_world(stage,sim)
	for id in growing.keys():
		var f = shown[id]
		var t = clampf((sim.s.time-f[4])/sim.wild.GROW,0.,1.)
		var k = .06+.94*smoothstep(0.,.86,t)+sin(t*PI)*.1
		batches[f[0]].set_instance_transform(growing[id],pose(stage,f,k))
		if t>=1.:
			growing.erase(id)
	for id in settling.keys():
		var drop = settling[id]
		if not shown.has(id) or drop.index<0:
			settling.erase(id)
			continue
		var t = clampf((stage.time-drop.start)/.41,0.,1.)
		var f = shown[id]
		var transform3d = pose(stage,f,1.)
		transform3d.origin.y += 1.1*(1.-smoothstep(0.,.78,t))+.095*sin(t*PI*4.)*(1.-t)
		batches[f[0]].set_instance_transform(drop.index,transform3d)
		if t>=1.:
			settling.erase(id)
	if held>=0 and lifted:
		var k := smoothstep(0.,.31,stage.time-started)
		var dest:Vector3 = stage.land.world(stage.point) if stage.valid else origin
		lifted.position = origin.lerp(dest+Vector3.UP*(1.12+.09*sin(stage.time*4)),k)
		lifted.rotation.z = .13*sin(stage.time*6)*k
	fauna.advance(stage,sim,dt)

func nearest(stage,mouse:Vector2)->int:
	var closest := INF
	var target := -1
	var ray = stage.camera.project_ray_normal(mouse)
	var cam = stage.camera.global_position
	for id in shown:
		var f = shown[id]
		var rock = f[0]=="stone"
		var pos = stage.land.world(f[1])
		var length = f[2]*(.63 if rock else 4.8)
		var top = pos+Vector3.UP*length
		var pair = Geometry3D.get_closest_points_between_segments(cam,cam+ray*160.,pos,top)
		var width:float = maxf(.21,f[2]*(.63 if rock else .83))
		var score = pair[0].distance_to(pair[1])/width
		if score<1. and score<closest:
			target = id
			closest = score
	return target

func lift(stage,id:int):
	held = id
	var f = shown[id]
	lifted = stage.model(f[0],self)
	lifted.transform = pose(stage,f,1.)
	origin = lifted.position
	started = stage.time
	revision = -1

func release():
	if lifted:
		lifted.queue_free()
	lifted = null
	held = -1
	revision = -1

func fall(stage,f,cut:bool):
	var prop = stage.model(f[0],self)
	prop.transform = pose(stage,f,1.)
	var anim = prop.create_tween()
	if cut and f[0]!="stone":
		anim.tween_property(prop,"rotation:z",1.48,.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	elif cut:
		anim.tween_property(prop,"scale:y",.14,.18)
	anim.tween_property(prop,"scale",Vector3.ONE*.01,.24)
	anim.tween_callback(prop.queue_free)
