extends SceneTree
const Archive = preload("res://archive.gd")
var failures := 0

func check(ok,label:String):
	if ok:
		print("PASS ",label)
	else:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	call_deferred("exercise")

func exercise():
	var app = preload("res://main.gd").new()
	root.add_child(app)
	app.testing = true
	app.ui.slot = 3
	var path = app.path()
	var book = app.book
	var sim = preload("res://sim.gd").new()
	sim.new_world(book,73)
	for m in sim.s.folk:
		for key in ["r","f","b"]:
			m.links.host[key] = 100.
	sim.belief.review("host")
	check(sim.s.players.host.r==100. and Archive.write(sim,path),"saturated scores round trip")
	var data = Archive.snapshot(sim)
	data.state.players.host.r = 100.00000000000001
	data.state.time = 100.
	var f = FileAccess.open(path+".tmp",FileAccess.WRITE)
	f.store_buffer(var_to_bytes(data))
	f.close()
	check(Archive.resume_path(path,book)==path+".tmp","legacy rounding recovery")
	app.load_slot(false)
	check(app.sim.s.time==100. and app.sim.s.players.host.r==100.,"load recovered island")
	check(app.save_slot(false) and Archive.resume_path(path,book)==path and Archive.read(path+".bak",book).s.time==0.,"adopt checkpoint and preserve previous island")
	data.state.players.host.r = 100.01
	check(not Archive.restore(data,book),"real overflow rejected")
	data.state.players.host.r = 100.
	data.state.players.host.e = 101.
	check(not Archive.restore(data,book),"energy validation remains strict")
	var real := "res://../.run/recovery-151226/isle1.world"
	if FileAccess.file_exists(real+".tmp"):
		var best = Archive.resume_path(real,book)
		var world = Archive.read(best,book)
		var raw = FileAccess.get_file_as_bytes(real+".tmp")
		var original = bytes_to_var(raw).state
		check(best==real+".tmp" and world and world.s.built==original.built and world.s.time==original.time and world.s.council==original.council,"actual interrupted island including council")
		if world:
			app.activate(world)
			for i in 650:
				world.tick(.1)
			check(app.save_slot(false) and Archive.read(path,book).s==world.s,"recovered world after another autosave interval")
	var old = FileAccess.get_sha256(path)
	app.sim.s.test = true
	app.exit_game()
	check(not app.closing and app.ui.page=="save.failed" and app.leave_application,"failed save offers quit")
	app.ui.back()
	check(app.playing and app.ui.page=="pause","cancel preserves running world")
	app.home()
	check(app.ui.page=="save.failed" and not app.leave_application,"failed save offers menu")
	app.leave(false,true)
	check(not app.playing and app.ui.page=="menu" and FileAccess.get_sha256(path)==old,"discard returns to menu without writes")
	app.load_slot(false)
	app.sim.s.test = true
	app.exit_game()
	app.leave(true,true)
	check(app.closing,"quit starts even if save is impossible")
	print("RESULT ",failures)
	if failures:
		quit(1)
