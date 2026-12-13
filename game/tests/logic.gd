extends SceneTree
const Sim=preload("res://sim.gd")
const Archive=preload("res://archive.gd")
var failures := 0
func check(ok,label:String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func _initialize():
	var catalog = preload("res://catalog.gd").new()
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(catalog.start(assets),"packages")
	var sim = Sim.new()
	sim.new_world(catalog,73)
	var path = "user://qa.world"
	if "restart" in OS.get_cmdline_user_args():
		var restored = Archive.read(path,catalog)
		check(restored and restored.s.built>=1 and restored.s.steps>0,"restart")
		quit(failures)
		return
	var before = sim.land.heights.duplicate()
	var actor = "host"
	var p = Vector2(6,4)
	check(sim.act(actor,"core:up",p)=="" and before!=sim.land.heights,"raise")
	check(sim.s.players.host.b==0,"unseen")
	check(sim.act(actor,"core:hand",Vector2(-2,1.3),1)=="","grab")
	check(sim.act(actor,"core:hand",Vector2.ZERO,1)=="","gift")
	for i in 12:
		sim.tick(.1)
	check(sim.s.players.host.r>0,"gratitude")
	check(sim.act(actor,"core:hut",Vector2(-4,-3))=="","place")
	for i in 300:
		sim.tick(.1)
	check(sim.s.built==1,"built")
	check(Archive.write(sim,path),"save")
	check(Archive.write(sim,path),"replace")
	var reloaded = Archive.read(path,catalog)
	check(reloaded and reloaded.s==sim.s and reloaded.land.heights==sim.land.heights,"restore")
	quit(failures)
