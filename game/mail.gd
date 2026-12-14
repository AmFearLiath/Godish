extends RefCounted

# A courier and passenger need an actual path, even after the player changes the coast.
const PORTS = preload("res://land.gd").KEYS

func initial()->Dictionary:
	return {index=0,mode="asleep",p=PORTS[0],angle=0.,route=PackedVector2Array(),donor="",rest=0.}

func feed(sim,x:Dictionary,actor:String)->bool:
	var post = sim.s.post
	if post.mode!="hungry" or x.kind not in ["fruit","plum"] or x.p.distance_to(post.p)>2.:
		return false
	post.donor = actor
	post.mode = "bridge"
	sim.event("postmeal",post.p,actor)
	redirect(sim)
	return true

func redirect(sim):
	var post = sim.s.post
	if post.mode not in ["bridge","travel"]:
		return
	post.route.clear()
	post.p = sim.land.safe(post.p)
	var path = sim.land.grid.get_id_path(sim.land.cell(post.p),sim.land.cell(Vector2.ZERO))
	if path.is_empty():
		post.mode = "bridge"
		return
	if post.mode=="bridge":
		sim.event("postride",post.p,post.donor)
	post.mode = "travel"
	for i in range(1,path.size()):
		post.route.append(sim.land.point(path[i]))

func tick(sim,dt:float):
	var post = sim.s.post
	if sim.s.shards<3 or sim.s.built<3 or post.index>=PORTS.size():
		return
	if post.mode=="asleep":
		post.p = PORTS[post.index]
		post.angle = atan2(-post.p.x,-post.p.y)
		post.mode = "hungry"
		sim.event("postwake",post.p)
	elif post.mode=="travel":
		if post.route.is_empty():
			post.index += 1
			post.mode = "delivered"
			post.rest = 5.
			sim.s.wood += sim.cfg.timber
			for player in sim.s.players.values():
				player.e = minf(sim.cfg.cap,player.e+sim.cfg.essence)
			for m in sim.s.folk:
				if m.p.length()<5:
					sim.belief.notice(m,post.donor,"r","parade")
			for who in sim.s.players:
				sim.belief.review(who)
			sim.event("postdone" if post.index==PORTS.size() else "letter",post.p,post.donor)
			return
		var point:Vector2 = post.route[0]
		var v:Vector2 = point-post.p
		post.angle = atan2(v.x,v.y)
		post.p = post.p.move_toward(point,dt*sim.cfg.walk*.65*sim.roads.speed(sim.land,post.p))
		if post.p==point:
			post.route.remove_at(0)
	elif post.mode=="delivered":
		post.rest -= dt
		if post.rest<=0:
			post.mode = "asleep"
