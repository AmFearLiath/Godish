extends Node

const PORT = 35462
const Archive = preload("res://archive.gd")
var sim
var peer:ENetMultiplayerPeer
var remote := 0
var seq := 0
var received := 0
var pigment := -1
var revision := -1
var sent_at := 0
var guest := false
var mouse := Vector2.ZERO
var other := Vector2.ZERO
signal arrived(world)
signal problem(key:String)
signal result(code:String)
signal updated(e:Dictionary)

func _ready():
	multiplayer.connected_to_server.connect(func(): hello.rpc_id(1,sim.book.profile()))
	multiplayer.connection_failed.connect(func():problem.emit("netfail"))
	multiplayer.server_disconnected.connect(func():problem.emit("netfail"))
	multiplayer.peer_disconnected.connect(func(id):
		if not guest and id==remote:
			sim.release("guest")
			sim.rights.clear()
			remote = 0)

func open(world,visiting:bool)->bool:
	close()
	sim = world
	guest = visiting
	peer = ENetMultiplayerPeer.new()
	peer.set_bind_ip("127.0.0.1")
	var err := peer.create_client("127.0.0.1",PORT) if visiting else peer.create_server(PORT,1)
	if err!=OK:
		close()
		return false
	multiplayer.multiplayer_peer = peer
	return true

func close():
	if peer:
		peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		peer = null
		if sim:
			sim.release("guest")
			sim.rights.clear()
	guest = false
	remote = 0
	seq = 0
	received = 0

@rpc("any_peer","call_remote","reliable")
func hello(profile:String):
	var id := multiplayer.get_remote_sender_id()
	if guest or remote!=0 or id<=1:
		return
	if profile!=sim.book.profile():
		peer.disconnect_peer(id)
		return
	remote = id
	received = 0
	sim.belief.join("guest")
	revision = sim.land.revision
	pigment = sim.ground.revision
	welcome.rpc_id(id,Archive.snapshot(sim),revision,sim.rights)

@rpc("authority","call_remote","reliable")
func welcome(data:Dictionary,rev:int,permissions:Dictionary):
	if not guest:
		return
	var world = Archive.restore(data,sim.book)
	if not world:
		problem.emit("failure")
		return
	sim = world
	sim.rights = permissions
	revision = rev
	remote = 1
	arrived.emit(sim)

func request(id:String,p:Vector2,target:int,options:Dictionary={}):
	if guest and remote:
		seq += 1
		command.rpc_id(1,seq,id,p,target,options)

@rpc("any_peer","call_remote","reliable")
func command(n:int,id:String,p:Vector2,target:int,options:Dictionary={}):
	if guest or not remote or multiplayer.get_remote_sender_id()!=remote or n<=received:
		return
	received = n
	var code:String
	if id=="cancel":
		sim.release("guest")
	else:
		code = sim.act("guest",id,p,target,options)
	answer.rpc_id(remote,code)

@rpc("authority","call_remote","reliable")
func answer(code:String):
	result.emit(code)

func _process(_dt):
	if not peer or not remote or Time.get_ticks_msec()-sent_at<100:
		return
	sent_at = Time.get_ticks_msec()
	if guest:
		pointer.rpc_id(1,mouse)
	else:
		var changes := PackedFloat32Array()
		if revision!=sim.land.revision:
			revision = sim.land.revision
			changes = sim.land.heights
		var paint := PackedByteArray()
		if pigment!=sim.ground.revision:
			pigment = sim.ground.revision
			paint = sim.ground.mask.get_data()
		frame.rpc_id(remote,sim.s,changes,mouse,sim.locks,sim.rights,paint)

@rpc("any_peer","call_remote","unreliable_ordered")
func pointer(p:Vector2):
	if multiplayer.get_remote_sender_id()==remote and p.is_finite() and p.length()<51:
		other = p

@rpc("authority","call_remote","reliable")
func frame(state:Dictionary,changes:PackedFloat32Array,p:Vector2,held:Dictionary,permissions:Dictionary,paint:PackedByteArray):
	if not guest or not remote:
		return
	if not paint.is_empty() and preload("res://ground.gd").valid(paint):
		sim.ground.load_mask(paint)
	var prev = sim.s.sequence
	var removed:bool = sim.s.houses.size()>state.houses.size()
	var plots_changed:bool = sim.s.orchard.values().map(func(tree):return tree.p)!=state.orchard.values().map(func(tree):return tree.p)
	var kitchens_changed:bool = sim.s.houses.filter(func(b):return b.has("kitchen")).size()!=state.houses.filter(func(b):return b.has("kitchen")).size()
	var routes:bool = kitchens_changed or plots_changed or removed or sim.s.houses.size()!=state.houses.size() or state.roads!=sim.s.roads or not changes.is_empty()
	other = p
	sim.s = state
	sim.locks = held
	sim.rights = permissions
	if not changes.is_empty():
		sim.land.heights = changes
		removed = true
	if removed:
		sim.land.refresh()
	sim.obstacles()
	if routes:
		sim.roads.rebuild(sim)
	for e in state.events:
		if e.id>prev:
			updated.emit(e)
