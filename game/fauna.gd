extends Node3D

# Ambient wildlife uses a separate random stream. It consumes no gameplay RNG.
const SPECIES = {
	"hare":[.76,.29,.21,.33,1.52],
	"deer":[1.38,.75,.49,.48,1.31],
	"cow":[1.64,.59,.22,.48,.65],
	"sheep":[1.21,.46,.16,.47,.79],
	"pig":[1.15,.34,.11,.44,.98],
	"hen":[.84,.31,.32,.28,.96],
	"cock":[1.02,.34,.35,.28,.94]
}
var animals := []
var rng := RandomNumberGenerator.new()
var clock := 0.
var occupied := {}
var foliage := -1
var marker := -1

func setup(stage):
	rng.seed = 234+stage.land.scenery.size()
	for kind in ["hare","hare","deer","deer","cow","sheep","sheep","pig","hen","hen","cock"]:
		var a = rig(stage,self,kind)
		var home := Vector2.RIGHT.rotated(animals.size()*2.4)*rng.randf_range(4.,12.)
		var p = stage.land.safe(home)
		a.merge({home=p,p=p,route=PackedVector2Array(),step=0.,next=clock+rng.randf(),phase=rng.randf()*TAU})
		animals.append(a)

func advance(stage,sim,dt:float):
	clock += dt
	var view = stage.wilderness
	if foliage!=view.revision:
		foliage = view.revision
		occupied.clear()
		for f in view.shown.values():
			var center = sim.land.cell(f[1])
			var radius = clampi(ceili(f[2]*(1.5 if f[0]=="stone" else .45)),1,4)
			for i in range(-radius,radius+1):
				for j in range(-radius,radius+1):
					if i*i+j*j<=radius*radius:
						occupied[center+Vector2i(i,j)] = true
	var changed = marker!=sim.land.revision
	marker = sim.land.revision
	for a in animals:
		var tamed = a==animals[8] and sim.s.town.friend>=0
		if tamed:
			var town = sim.s.town
			var goal = sim.s.folk[town.friend].p
			var destination = sim.craft.house(sim.s,town.layer if town.due>0. else town.bed)
			if destination and town.due>sim.s.time+25.:
				goal = sim.craft.outside(destination,Vector2(0,1.9))
			elif town.due>sim.s.time and town.feeds>1:
				for house in sim.s.houses:
					if house.plan=="core:coop" and house.progress>=1.:
						goal = sim.craft.outside(house,Vector2(0,1.8))
						break
			if goal.distance_to(a.home)>2.:
				a.route.clear()
				a.next = clock
			a.home = goal
			a.root.scale = Vector3.ONE*1.03
		if changed or not sim.land.walk(a.p):
			a.route.clear()
			a.p = sim.land.safe(a.p)
		if occupied.has(sim.land.cell(a.p)):
			a.route.clear()
			for i in 12:
				var clear = a.p+Vector2.RIGHT.rotated(i*2.4)*(1.2+i*.21)
				if sim.land.walk(clear) and not occupied.has(sim.land.cell(clear)):
					a.p = clear
					break
		var pos = sim.land.world(a.p)
		a.root.visible = pos.distance_squared_to(stage.camera.position)<2500.
		if not a.root.visible:
			continue
		if clock>a.next and a.route.is_empty():
			var target = a.home+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(1.2,4.7)
			if tamed:
				target = sim.land.safe(a.home+Vector2.RIGHT.rotated(clock)*.84)
			if sim.land.walk(target):
				var cells = sim.land.grid.get_id_path(sim.land.cell(a.p),sim.land.cell(target))
				if tamed or cells.size()<25 and not cells.any(func(c):return occupied.has(c)):
					for c in cells:
						a.route.append(sim.land.point(c))
			a.next = clock+(.9 if tamed else rng.randf_range(4.,10.))
		var walking = not a.route.is_empty()
		var t = a.phase+clock
		var rabbit = a.kind=="hare"
		if walking:
			var dest = a.route[0]
			var delta = dest-a.p
			if not sim.land.walk(dest):
				a.route.clear()
			else:
				if delta.length_squared()>.0001:
					a.root.rotation.y = lerp_angle(a.root.rotation.y,atan2(delta.x,delta.y),minf(1,dt*11))
				a.p = a.p.move_toward(dest,dt*a.cfg[4])
				if a.p==dest:
					a.route.remove_at(0)
			a.step += dt*(10 if rabbit else 6.4*a.cfg[4])
		pose(a,sim,t,walking,rabbit)

static func rig(stage,parent,kind:String)->Dictionary:
	var cfg = SPECIES[kind]
	var bird = kind in ["hen","cock"]
	var root = Node3D.new()
	parent.add_child(root)
	var pivot = Node3D.new()
	root.add_child(pivot)
	stage.model(kind+"_body",pivot)
	var head = stage.model(kind+"_head",pivot)
	head.position = Vector3(0,cfg[2],cfg[3])
	var tail = stage.model(kind+"_tail",pivot)
	tail.position = Vector3(0,.08,-.43 if not bird else -.24)
	var ears := []
	var legs := []
	for side in [-1,1]:
		if not bird:
			var ear = stage.model(kind+"_ear",head)
			ear.position = Vector3(side*.108,.128,-.047)
			ears.append(ear)
		for end in ([0] if bird else [-1,1]):
			var leg = stage.model(kind+"_foot",pivot)
			leg.position = Vector3(side*(.091 if bird else .137),-.092,end*.265)
			legs.append(leg)
	root.scale = Vector3.ONE*cfg[0]
	return {kind=kind,cfg=cfg,root=root,pivot=pivot,ears=ears,head=head,tail=tail,legs=legs}

static func pose(a,sim,t:float,walking:bool,rabbit:bool):
	var gait = sin(a.step) if walking else 0.
	a.root.position = sim.land.world(a.p)
	a.pivot.position.y = a.cfg[1]+.13+.012*sin(3*t)+(.29*maxf(0.,gait) if rabbit else absf(gait)*.033)
	a.pivot.rotation.x = gait*(.18 if rabbit else .031)
	for j in a.legs.size():
		var sign_leg = (-1 if j in [0,2] else 1) if rabbit else (-1 if j in [0,3] else 1)
		var swing = sign_leg*gait
		a.legs[j].rotation.x = swing*.47
		a.legs[j].position.y = -.092+(.067*maxf(0.,sign_leg*cos(a.step)) if walking else 0.)
	a.head.rotation.x = .08*sin(t*3) if walking else .12+maxf(0.,sin(t*1.6))*.68
	a.head.rotation.y = sin(t*1.48)*.29
	a.tail.rotation.z = sin(4*t)*.37
	a.tail.rotation.y = sin(6*t)*.54
	a.tail.rotation.x = -.3+.16*sin(4*t)
	for j in a.ears.size():
		a.ears[j].rotation.z = (1 if j==0 else -1)*((.31 if rabbit else 1.06)+.16*sin(t*4+j))
		a.ears[j].rotation.x = -.23+.2*sin(t*2+j)-.28*absf(gait)
